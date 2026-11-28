#!/usr/bin/env bash
# ask.sh — asks the other council members the same question, in parallel and read-only.
#
#   ask.sh <prompt.md> <out-dir> [project-dir]   -> writes <out-dir>/<member>.md, prints a status line per member
#   ask.sh --check                               -> checks every member is installed and signed in
#
# Members: codex (OpenAI) and google (Antigravity CLI "agy", or Gemini CLI as fallback).
# Pick them with COUNCIL_MEMBERS="codex google". Timeout per member: COUNCIL_TIMEOUT (seconds, default 300).
#
# By default the members run inside <out-dir>, an isolated folder, so they can only see the prompt.
# Pass [project-dir] only when they need to read the code AND the user agreed to share that folder:
# read-only mode stops them from changing files, not from reading them (.env included).
#
# This script never reads, stores or prints API keys or login tokens.
# Each CLI keeps its own login in its own folder in your user profile (outside any repo).
set -u

MEMBERS="${COUNCIL_MEMBERS:-codex google}"
TIMEOUT="${COUNCIL_TIMEOUT:-300}"
INSTRUCTION="Answer the council question in the text above. You are in read-only mode: do not modify, create or delete files and do not run commands that change anything."
MAX_INLINE=24000   # Windows command lines are limited to ~32k characters.

# ---------- locate the CLIs ----------

find_codex() {
  command -v codex 2>/dev/null && return 0
  # Windows: the Codex desktop app ships the CLI inside its install folder.
  if command -v powershell.exe >/dev/null 2>&1; then
    local loc exe
    loc=$(powershell.exe -NoProfile -Command "(Get-AppxPackage OpenAI.Codex).InstallLocation" 2>/dev/null | tr -d '\r')
    if [ -n "$loc" ]; then
      exe="$(cygpath -u "$loc" 2>/dev/null || echo "$loc")/app/resources/codex.exe"
      [ -f "$exe" ] && { echo "$exe"; return 0; }
    fi
  fi
  # macOS: the desktop app.
  [ -x "/Applications/Codex.app/Contents/Resources/codex" ] && { echo "/Applications/Codex.app/Contents/Resources/codex"; return 0; }
  return 1
}

find_google() {
  command -v agy 2>/dev/null && return 0
  # Default install folders of the official Antigravity installer.
  if [ -n "${LOCALAPPDATA:-}" ]; then
    local win; win="$(cygpath -u "$LOCALAPPDATA" 2>/dev/null || echo "$LOCALAPPDATA")/agy/bin/agy.exe"
    [ -f "$win" ] && { echo "$win"; return 0; }
  fi
  [ -x "$HOME/.local/bin/agy" ] && { echo "$HOME/.local/bin/agy"; return 0; }
  # Gemini CLI only works with a paid API key since June 2026, but is supported if you have one.
  command -v gemini 2>/dev/null && return 0
  return 1
}

# Run with a deadline. macOS has no `timeout` by default, so fall back to perl's alarm.
with_timeout() {
  if command -v timeout >/dev/null 2>&1; then timeout "$TIMEOUT" "$@"
  elif command -v gtimeout >/dev/null 2>&1; then gtimeout "$TIMEOUT" "$@"
  elif command -v perl >/dev/null 2>&1; then perl -e 'alarm shift; exec @ARGV or exit 127' "$TIMEOUT" "$@"
  else "$@"; fi
}

# ---------- one function per member ----------
# Each one: $1 = prompt file, $2 = output .md, $3 = log file. Returns the CLI's exit code.

ask_codex() {
  local bin; bin=$(find_codex) || { echo "codex is not installed — see README, step 3" > "$3"; return 127; }
  with_timeout "$bin" exec --skip-git-repo-check --sandbox read-only -o "$2" - < "$1" > "$3" 2>&1
}

ask_google() {
  local bin; bin=$(find_google) || { echo "Antigravity CLI is not installed — see README, step 4" > "$3"; return 127; }
  case "$(basename "$bin")" in
    # Antigravity: the question goes inside -p (its docs don't promise stdin is read). Plan mode = no edits.
    # The fixed first line keeps a prompt that starts with "/" from being read as a slash command.
    agy*)
      if [ "$(wc -c < "$1")" -gt "$MAX_INLINE" ]; then
        echo "prompt is longer than $MAX_INLINE characters; shorten the pasted context" > "$3"; return 2
      fi
      with_timeout "$bin" --mode plan --output-format text -p "Council question:
$(cat "$1")

$INSTRUCTION" < /dev/null > "$2" 2> "$3" ;;
    gemini*) with_timeout "$bin" --approval-mode plan --output-format text -p "$INSTRUCTION" < "$1" > "$2" 2> "$3" ;;
  esac
}

# Runs one member and leaves an unambiguous result: a real answer, or a file starting with "[FAILED".
run_member() {  # $1 = member, $2 = prompt, $3 = out dir
  local out="$3/$1.md" log="$3/$1.log" code
  : > "$out"
  "ask_$1" "$2" "$out" "$log"; code=$?
  if [ "$code" -eq 0 ] && [ -n "$(tr -d '[:space:]' < "$out")" ]; then
    echo "OK" > "$3/$1.status"; return 0
  fi
  local why="exit code $code"
  [ "$code" -eq 124 ] || [ "$code" -eq 142 ] && why="took longer than ${TIMEOUT}s"
  [ "$code" -eq 0 ] && why="finished but returned an empty answer"
  [ "$code" -eq 127 ] && why="not installed"
  {
    echo "[FAILED: $1 — $why]"
    if [ -s "$out" ]; then echo; echo "Partial output (do not treat as a full answer):"; cat "$out"; fi
    echo; echo "Last lines of the log:"; tail -15 "$log" 2>/dev/null
  } > "$out.tmp"
  mv "$out.tmp" "$out"
  echo "FAILED ($why)" > "$3/$1.status"; return 1
}

# Refuses to send a prompt that looks like it contains a secret.
check_secrets() {
  local hits
  hits=$(grep -nIE 'sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{30,}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|xox[bpa]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY|eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.|[a-z]+://[^/[:space:]:@]+:[^/[:space:]@]+@' "$1" | cut -c1-12)
  if [ -n "$hits" ]; then
    echo "REFUSED: the prompt seems to contain a secret (lines: $(echo "$hits" | cut -d: -f1 | tr '\n' ' ')). Replace it with <REDACTED> and try again." >&2
    exit 3
  fi
}

# ---------- --check ----------

if [ "${1:-}" = "--check" ]; then
  tmp=$(mktemp -d)
  echo "Reply with exactly one word: OK" > "$tmp/prompt.md"
  echo "Checking the council (this can take a minute)..."
  ( cd "$tmp" && for m in $MEMBERS; do run_member "$m" "$tmp/prompt.md" "$tmp" & done; wait )
  status=0
  for m in $MEMBERS; do
    if [ "$(cat "$tmp/$m.status" 2>/dev/null)" = "OK" ] && grep -qi 'ok' "$tmp/$m.md"; then
      echo "  ✅ $m: ready"
    else
      echo "  ❌ $m: not working"; sed 's/^/       /' "$tmp/$m.md" | head -20; status=1
    fi
  done
  rm -rf "$tmp"
  exit $status
fi

# ---------- normal run ----------

[ $# -ge 2 ] || { echo "Usage: ask.sh <prompt.md> <out-dir> [project-dir]  |  ask.sh --check" >&2; exit 2; }
PROMPT=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
OUT="$2"; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
check_secrets "$PROMPT"
cd "${3:-$OUT}" || exit 1

for m in $MEMBERS; do
  run_member "$m" "$PROMPT" "$OUT" &
done
wait
answered=0
for m in $MEMBERS; do
  s=$(cat "$OUT/$m.status" 2>/dev/null || echo "FAILED (no status)")
  [ "$s" = "OK" ] && answered=$((answered + 1))
  echo "$m: $s -> $OUT/$m.md"
done
echo "answered: $answered of $(echo $MEMBERS | wc -w)"
