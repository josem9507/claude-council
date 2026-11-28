---
name: council
description: "A council of three different AI models: Claude (chair), OpenAI Codex and Google (Antigravity/Gemini). Two modes. DECISION: each analyzes a decision independently, they debate when they disagree, Claude delivers the verdict. REVIEW: after Claude finishes significant work (a code change, a plan, a design), the others hunt for what is wrong with it and Claude verifies every finding. ALWAYS use when the user says 'council', 'consejo', 'second opinion', 'segunda opinión', 'ask codex and gemini', 'what do the others think', 'que lo revise el consejo', 'review this with the council'. Also use DECISION mode for a real discussion with tradeoffs (architecture, choosing between options, strategy, pricing, an uncertain bug diagnosis), and REVIEW mode before declaring a significant change done. Do NOT use for factual questions, trivial edits or small changes."
---

# Council: Claude + Codex + Google

The point is that these are **different models**: they fail in different ways. Where they agree, the signal is strong. Where they disagree, something deserves a closer look. Claude chairs: it listens to the others, but decides on the strength of the reasoning, never by vote.

Always answer the user in their own language.

**Two modes:**
- **Decision**: "what should we do?" Use for a real choice with tradeoffs.
- **Review**: "what is wrong with what we did?" Use after you finish a significant change, plan or design and before you tell the user it's done, or whenever the user asks for a council review. Skip it for small or trivial changes: it spends the others' quota.

## 1. Build the context bundle

The other members know nothing about this conversation. They only know what you give them, so give them what you know:

```bash
DIR=$(mktemp -d -t council-XXXX); mkdir -p "$DIR/context"
```

- `$DIR/context/brief.md` (always): in your own words, the user's goal, the constraints and preferences they stated, decisions already made and why, what was tried, what is still open. Say explicitly what is out of scope, so they don't re-argue settled points.
- `$DIR/context/` (as needed): copies of the relevant files or excerpts, data, error messages, test output. Text files only. In review mode, always include the full change and how it was tested. In a git repo, this captures staged, unstaged and new files without touching the index:
  ```bash
  { git diff HEAD; git ls-files -z --others --exclude-standard | xargs -0 -r -n1 git diff --no-index -- /dev/null; } > "$DIR/context/change.diff"
  ```
  If the work is already committed, diff against the commit before it. Outside git, copy the changed files and list what changed in `brief.md`. For a plan or design, put the plan itself in `context/`.
- `$DIR/prompt.md`: the question, short, pointing to the files: "Read every file in `context/` first." Keep the bulk in `context/`, not in the prompt.

By default the members start inside `$DIR` and are told to use only the bundle. This is **not a hard wall**: the CLIs' read-only modes block changes, not reads, so a member could still open other files on the computer. Treat everything readable by the user's account as potentially visible, and say so if the user asks. Pass the project folder (third argument of `ask.sh`) only when they must explore the code themselves **and** the user agreed; `ask.sh` then tells them where the bundle is.

If the question is too vague, ask the user ONE clarifying question first.

### Never send secrets to the other models

Everything in `prompt.md` and `context/` goes to OpenAI and Google.
- Never include API keys, tokens, passwords, `.env` contents, private keys, connection strings or customer personal data. Replace them with `<REDACTED>`. Check copied files and diffs too.
- If the question can't be asked without confidential material (for example, code from the user's employer that they may not share with third parties), tell the user and ask before sending.
- `ask.sh` refuses to send anything that looks like a secret, or anything it couldn't scan (exit code 3). Redact and retry; never weaken the check.

## 2. The question

**Decision mode:** state the decision neutrally, without your opinion, and what's at stake. End with: "Give your analysis and a concrete recommendation. State your assumptions and the risks. If the question is badly framed, say so. 400 words max. Do not modify any files."

**Review mode:** state what the work is supposed to achieve and ask: "Find what is wrong with this work: bugs, security problems, broken edge cases, wrong assumptions, missing pieces, anything that doesn't meet the goal in brief.md. For each finding give: where (file:line or plan section), severity (high/medium/low), why it's wrong, and how to reproduce or check it. Rank by severity. If you find nothing important, say so. Do not invent problems. 400 words max. Do not modify any files."

## 3. Your own answer first

Before you run the others, write your own answer to `$DIR/claude.md`, so they don't anchor you. In review mode, that's your own honest self-review: list what you suspect is weak.

## 4. Ask the other members in parallel

```bash
bash ~/.claude/skills/council/ask.sh "$DIR/prompt.md" "$DIR"
```

Run it in the background when it may take more than 2 minutes (default timeout: 300 s per member, `COUNCIL_TIMEOUT` variable). It prints one status line per member and `answered: N of M`. Read `$DIR/codex.md` and `$DIR/google.md`.

A member's file that starts with `[FAILED` is not an answer, even if it contains partial text. Carry on with the members that answered. If every member fails, tell the user the council could not meet, suggest `bash ~/.claude/skills/council/ask.sh --check`, and give only your own analysis, clearly labelled as such.

## 5. Debate (second round)

**Decision mode:** run it whenever **any two members recommend different actions**. That's not your call to skip: you're a party to the disagreement.
**Review mode:** first verify every finding (step 6). Then run the debate whenever you reject a finding a member rated high or medium, or two members contradict each other about the same thing.
**Either mode:** the user can force it with "debate", "debate a fondo" or "full debate".

```bash
mkdir -p "$DIR/r2" && cp -r "$DIR/context" "$DIR/r2/"
```

Write `$DIR/r2/prompt.md` with: "Read every file in `context/` first", the **original question** (the text of `$DIR/prompt.md`), and the first-round answers **anonymized** (Answer A/B/C, in random order). In review mode, add the evidence from checking each disputed finding as neutral facts ("Running X shows Y"), without saying who checked it. Ask: "Which answer is strongest and why? Which has the biggest blind spot? What did all of them miss? Would you change your own position? 200 words max." Run `ask.sh "$DIR/r2/prompt.md" "$DIR/r2"`. Write your own round-2 review to `$DIR/r2/claude.md` before reading theirs.

With no disagreement and no request from the user, skip this round and say so.

## 6. Verify

Before the verdict, **verify** against the code or data every factual claim a position depends on. In review mode, check **every finding**: reproduce it, run the test, read the line. A false claim disqualifies that argument, whoever made it, including you.

## 7. Verdict (you chair)

**Decision mode**, in the user's language:

```
## Council: {topic}

**Verdict:** {a clear recommendation in 1–2 sentences. No "it depends".}
*Answered: Claude, Codex, Google · Debate: {yes / no — everyone agreed}*

### Where they agree
- {shared points → strong signal, but shared training can make all three wrong together: say when agreement rests on general opinion rather than on evidence from the code or data}

### Where they disagree
- **{topic}:** Claude says…, Codex says…, Google says… → I side with … because …

### What the others added
- {ideas or risks from Codex/Google that your own analysis missed; if none, say so}

### First step
{one concrete action}
```

**Review mode**, in the user's language:

```
## Council review: {what was reviewed}

*Answered: Claude, Codex, Google · Debate: {yes / no}*

| # | Finding | Found by | Severity | Verified? | What I did |
|---|---|---|---|---|---|
| 1 | {short description, file:line} | Codex | high | ✅ reproduced | fixed |
| 2 | … | Google, Claude | medium | ❌ false: {evidence} | discarded |
| 3 | … | Codex | low | not checked: {why} | left for the user |

**Bottom line:** {is the work ready? what's left?}
```

Then fix the confirmed findings if they're within what the user asked for, re-run the tests, and say what changed. Anything outside the task goes to the user as a question, not a silent change.

Chair's rules:
- Decide on the quality of the reasoning, not the majority. If the other two agree against you, seriously reconsider; if you still think you're right, mark it in the verdict as **"⚠️ Claude overruled Codex and Google"**, state their strongest argument in its best form, and explain why you still disagree.
- Before rejecting any position or finding, state its strongest argument first.
- Credit ideas honestly: if Codex or Google saw something you didn't, say so.
- Never present a council that didn't fully meet as complete: the *Answered* line must list only members that really answered.
- Don't paste the full answers. If the user wants them, tell them which folder they're in.
