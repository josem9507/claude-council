#!/usr/bin/env bash
# ask.sh — asks the other council members the same question, in parallel and read-only.
#
#   ask.sh <prompt.md> <out-dir> [project-dir]   -> writes <out-dir>/<member>.md
#   ask.sh --check                               -> checks every member is installed and signed in
#
# Members: codex (OpenAI) and google (Antigravity CLI "agy", or Gemini CLI as fallback).
# Pick them with COUNCIL_MEMBERS="codex google". Timeout per member: COUNCIL_TIMEOUT (seconds, default 300).
#
# This script never reads, stores or prints API keys or login tokens.
# Each CLI keeps its own login in its own folder in your user profile (outside any repo).
set -u

MEMBERS="${COUNCIL_MEMBERS:-codex google}"
TIMEOUT="${COUNCIL_TIMEOUT:-300}"
INSTRUCTION="Answer the council question in the text above. You are in read-only mode: do not modify, create or delete files and do not run commands that change anything."

# ---------- locate the CLIs ----------

find_codex() {
  command -v codex 2>/dev/null && return 0
  # Windows: the Codex desktop app ships the CLI inside its install folder.
  if command -v powershell.exe >/dev/null 2>&1; then
    local loc
    loc=$(powershell.exe -NoProfile -Command "(Get-AppxPackage OpenAI.Codex).InstallLocation" 2>/dev/null | tr -d '\r')
    if [ -n "$loc" ]; then
      local exe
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
  local win="${LOCALAPPDATA:-}/agy/bin/agy.exe"
  [ -n "${LOCALAPPDATA:-}" ] && win="$(cygpath -u "$win" 2>/dev/null || echo "$win")" && [ -f "$win" ] && { echo "$win"; return 0; }
  [ -x "$HOME/.local/bin/agy" ] && { echo "$HOME/.local/bin/agy"; return 0; }
  # Gemini CLI only works with a paid API key since June 2026, but is supported if you have one.
  command -v gemini 2>/dev/null && return 0
  return 1
}

# Run with a timeout when the system has one (macOS has no `timeout` by default).
with_timeout() {
  if command -v timeout >/dev/null 2>&1; then timeout "$TIMEOUT" "$@"
  elif command -v gtimeout >/dev/null 2>&1; then gtimeout "$TIMEOUT" "$@"
  else "$@"; fi
}

# ---------- one function per member ----------
# Each one: $1 = prompt file, $2 = output .md, $3 = log file. Exit code 0 = OK.

ask_codex() {
  local bin; bin=$(find_codex) || { echo "[codex is not installed — see README, step 3]" > "$2"; return 1; }
  with_timeout "$bin" exec --skip-git-repo-check --sandbox read-only -o "$2" - < "$1" > "$3" 2>&1
}

ask_google() {
  local bin; bin=$(find_google) || { echo "[Antigravity/Gemini CLI is not installed — see README, step 4]" > "$2"; return 1; }
  case "$(basename "$bin")" in
    # Antigravity: the question goes inside -p (its docs don't promise stdin is read). Plan mode = no edits.
    agy*)    with_timeout "$bin" --mode plan --output-format text -p "$(cat "$1")

$INSTRUCTION" < /dev/null > "$2" 2> "$3" ;;
    gemini*) with_timeout "$bin" --approval-mode plan --output-format text -p "$INSTRUCTION" < "$1" > "$2" 2> "$3" ;;
  esac
}

run_member() {  # $1 = member, $2 = prompt, $3 = out dir
  local out="$3/$1.md" log="$3/$1.log"
  if ! "ask_$1" "$2" "$out" "$log"; then
    if [ ! -s "$out" ] || grep -q '^\[' "$out"; then
      { [ -s "$out" ] && cat "$out" || echo "[$1 failed or took longer than ${TIMEOUT}s]"; echo; echo "Last lines of the log:"; tail -15 "$log" 2>/dev/null; } > "$out.tmp"
      mv "$out.tmp" "$out"
    fi
  fi
}

# ---------- --check ----------

if [ "${1:-}" = "--check" ]; then
  tmp=$(mktemp -d)
  echo "Reply with exactly one word: OK" > "$tmp/prompt.md"
  echo "Checking the council (this can take a minute)..."
  for m in $MEMBERS; do
    run_member "$m" "$tmp/prompt.md" "$tmp" &
  done
  wait
  status=0
  for m in $MEMBERS; do
    if grep -qi 'ok' "$tmp/$m.md" 2>/dev/null && ! grep -q '^\[' "$tmp/$m.md"; then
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
cd "${3:-$PWD}" || exit 1

for m in $MEMBERS; do
  run_member "$m" "$PROMPT" "$OUT" &
done
wait
for m in $MEMBERS; do echo "$OUT/$m.md"; done
