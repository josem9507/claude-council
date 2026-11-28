<p align="center">
  <img src="assets/banner.svg" alt="Claude Council: three different AIs analyze your decision; Claude chairs and decides" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Claude_Code-skill-D97757?style=flat-square" alt="Claude Code skill">
  <img src="https://img.shields.io/badge/Codex-OpenAI-10A37F?style=flat-square" alt="Codex">
  <img src="https://img.shields.io/badge/Gemini-Google-5B8CFF?style=flat-square" alt="Gemini">
  <img src="https://img.shields.io/badge/API_keys-none-3DDC97?style=flat-square" alt="No API keys">
  <img src="https://img.shields.io/github/license/josem9507/claude-council?style=flat-square&color=8E98B8" alt="MIT license">
</p>

<h1 align="center">Claude Council 🏛️</h1>

**Three different AIs analyze your decision. Claude chairs and gives the verdict.**

[Versión en español](README.md)

Ask one AI and you get one opinion, blind spots included. This [Claude Code](https://claude.com/claude-code) *skill* asks the same question to **Claude**, **Codex (OpenAI)** and **Gemini (Google, via Antigravity CLI)**. Each answers on its own, then Claude, as chair, tells you:

- where all three agree (strong signal),
- where they disagree, whose side it takes and why,
- what the others saw that Claude missed,
- and the one concrete first step.

**It can be 100% free:** it uses your free ChatGPT account and your Google account. No API keys needed.

---

## Why three different models?

The idea comes from [Andrej Karpathy's LLM Council](https://github.com/karpathy/llm-council): several models answer, review each other, and a "chair" synthesizes. Popular versions do this with **five copies of Claude** playing different personas. Five copies of the same model share the same blind spots.

Here it's **three models from three different companies**, trained differently, failing differently. When they agree, you can trust it more. When they don't, you know exactly where to look.

| | Copies of one model | Claude Council |
|---|---|---|
| Models | 5 × Claude | Claude + GPT + Gemini |
| Real diversity of errors | Low | High |
| Calls per question | 11 | 2 (4 on disagreement) |
| Who decides | Vote / synthesis | Claude, on strength of reasoning |
| Checks claims against your code | No | Yes |

---

## How it works

```
          Your question
              │
     Claude gathers context
     (and strips keys and secrets)
              │
   ┌──────────┼──────────┐
   ▼          ▼          ▼
 Claude     Codex      Gemini      ← answer separately,
 (first,    (OpenAI)   (Google)       in parallel,
 without                              read-only
 seeing the
 others)
   └──────────┼──────────┘
              ▼
   Different recommendations? ──yes──► debate: each one critiques
   (or you ask for "full debate")       the 3 anonymized answers
              │
              ▼
   Claude verifies the facts and gives the verdict
```

---

## Step-by-step install (no coding needed)

> 💡 **Easiest:** install Claude Code (step 1) and paste this:
> *"Install the skill from this repository: https://github.com/josem9507/claude-council — follow the README step by step and walk me through what I need to do."*
> Claude does almost everything. You only sign in to your accounts when it asks.

To do it by hand:

### Step 1 — Claude Code
Download it from [claude.com/claude-code](https://claude.com/claude-code) and sign in with your Claude account.

### Step 2 — Node.js
A program the other tools need.
- **Windows:** open *PowerShell* and paste:
  ```powershell
  winget install OpenJS.NodeJS.LTS
  ```
- **Mac:** download the "LTS" installer from [nodejs.org](https://nodejs.org) and open it.

Close the terminal and open a new one so it picks up Node.

### Step 3 — Codex (OpenAI) · free with your ChatGPT account
**Option A, easiest:** install the [Codex desktop app](https://chatgpt.com/codex) and sign in with ChatGPT. The skill finds it automatically.

**Option B, terminal:**
```bash
npm install -g @openai/codex
codex login
```
Your browser opens. Choose **"Sign in with ChatGPT"**.

### Step 4 — Google
Since June 2026 Google replaced the free Gemini CLI with **Antigravity CLI** (`agy`). It runs Gemini models and is free with a personal Google account (@gmail.com). Work or school accounts don't qualify.

1. Install it with Google's official installer:
   - **Windows** (PowerShell):
     ```powershell
     irm https://antigravity.google/cli/install.ps1 | iex
     ```
   - **Mac**:
     ```bash
     curl -fsSL https://antigravity.google/cli/install.sh | bash
     ```
2. Close the terminal and open a new one.
3. Type `agy` and press Enter. Pick any color scheme and display mode, and say yes when it asks whether you trust the folder.
4. Your browser opens: sign in with your personal Google account.
5. Type `/quit` to exit. The session stays saved.

### Step 5 — Install the skill
Download this repository (green **Code → Download ZIP** button), unzip it, and inside the folder run:
- **Windows:** `powershell -ExecutionPolicy Bypass -File .\install.ps1`
- **Mac / Linux:** `bash install.sh`

### Step 6 — Check everything works
```bash
bash ~/.claude/skills/council/ask.sh --check
```
You should see:
```
  ✅ codex: ready
  ✅ google: ready
```
If anything shows ❌, the message explains what's missing. See also [Troubleshooting](#troubleshooting).

---

## Usage

In Claude Code, ask your question and add **"council"**:

> *Council: should we migrate our API from REST to GraphQL or stay as we are? We're a team of 3.*

It also kicks in on its own for real decisions with tradeoffs ("A or B?", "is it worth…?"). It does not run for simple questions or tasks.

### Two modes

| Mode | Question | When |
|---|---|---|
| **Decision** | "What should we do?" | A real decision: choosing between options, architecture, strategy |
| **Review** | "What's wrong with what we did?" | When Claude finishes something significant (code, a plan, a design), before calling it done. Or when you say *"have the council review it"* |

In **review mode**, Codex and Gemini hunt for problems: bugs, security issues, broken edge cases, wrong assumptions. **Claude verifies every finding** (reproduces it, runs the test, reads the line). It fixes the real ones, discards the false ones with evidence, and gives you a table of each finding, who found it and what was done.

Say **"full debate"** if you want them to critique each other even when they agree.

### How do they know what we're talking about?

Codex and Gemini can't see your conversation with Claude. So Claude builds them a **context bundle** in a separate folder:
- **a brief**: your goal, your constraints, what was already decided and why, and what's out of scope;
- **the relevant files**, and in review mode the full change (the *diff*) and how it was tested;
- **the question.**

They work in that folder, not in your project, and the script scans the bundle for keys before sending.

---

## 🔐 Security and keys (read this)

**The free setup uses no API keys at all.** You sign in to each tool with your account, just like on its website. Each tool stores that session in a folder in your user profile, outside any project:

| Tool | Where your session lives | In this repo? |
|---|---|---|
| Codex | `~/.codex/auth.json` | ❌ Never |
| Google | `~/.gemini/` (Antigravity folder) | ❌ Never |

Golden rules:

1. **Never share those files**, upload them to GitHub or paste them in a chat. Whoever has them can use your account.
2. **If you think a session leaked**, sign out everywhere from the website (ChatGPT → *Settings → Security → Log out of all devices*; Google → [myaccount.google.com/security](https://myaccount.google.com/security)) and sign in again.
3. **The skill never reads or stores keys.** The script only calls the official tools.
4. **Claude strips secrets before asking.** The skill tells Claude never to send keys, passwords, `.env` files or personal data to the other models, and to replace them with `<REDACTED>`.
5. **Separate folder, read-only.** Codex and Gemini start in a separate folder holding only the context bundle, not your project. Claude puts them in your folder only if you agree. They run read-only, so they can't change anything. **Note:** that's not a wall. Read-only blocks writing, not reading, so in theory they could open other files on your computer. Don't keep loose secrets in text files.
6. **Automatic brake.** If the question or the context bundle looks like it contains a key (OpenAI, Google, GitHub, AWS, passwords in URLs…), or something couldn't be scanned, the script sends nothing. The warning never shows the key.

### ⚠️ Privacy: what you send leaves your computer
Your question and the context Claude adds go to OpenAI and Google. On free plans, **those companies may use your conversations to improve their models**. So:
- **Turn training off:**
  - **ChatGPT/Codex:** on [chatgpt.com](https://chatgpt.com) → *Settings → Data controls* → turn off **"Improve the model for everyone"**. It also applies to Codex.
  - **Antigravity:** in Antigravity's settings, turn off **Telemetry**. Google may still review free-tier conversations.
- **Don't use it with your employer's code or data** without permission. Use business plans for that.

### What if I want to use API keys? (optional, paid)
Only if you already pay for an API and prefer it:

1. Create the key on the official site: [platform.openai.com/api-keys](https://platform.openai.com/api-keys) (OpenAI, needs prepaid credit) or [aistudio.google.com/apikey](https://aistudio.google.com/apikey) (Google).
2. **Store it as an environment variable, never in a project file:**
   - Windows (PowerShell): `setx OPENAI_API_KEY "paste-your-key"`, then open a new terminal.
   - Mac: add `export OPENAI_API_KEY="paste-your-key"` to `~/.zshrc`.
   (For Google the variable is `GEMINI_API_KEY`.)
3. Set a **spending limit** on the provider's website.
4. If a key leaks, **delete it on the website** right away and create a new one. Deleting it from GitHub isn't enough: bots scan GitHub within seconds.

---

## Troubleshooting

**`codex: not working`**: open Codex (the app, or `codex` in a terminal) and check you're signed in. On the free plan you may have hit the usage limit: type `/status` inside Codex to see what's left.

**`google: not working`**: open a terminal, type `agy` and check you're signed in. The free plan has a **weekly** quota: if it runs out, the council keeps working with Claude and Codex until it renews. Google Workspace (work/school) accounts have no access.

**It's slow:** each model gets 5 minutes. To change it: `COUNCIL_TIMEOUT=600`.

**I only want one other member:** `COUNCIL_MEMBERS="codex"` (or `"google"`).

**Mac: `timeout: command not found`**: no problem, the script works without it. For the time limit: `brew install coreutils`.

---

## Credits

- Original idea: Andrej Karpathy's [LLM Council](https://github.com/karpathy/llm-council).
- Inspired by Ole Lehmann's [llm-council](https://github.com/aiwithremy/claude-skills-llm-council) skill, which uses several copies of Claude. This version uses genuinely different models.

## License

[MIT](LICENSE): use it, change it and share it freely.
