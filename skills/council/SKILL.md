---
name: council
description: "A council of three different AI models: Claude (chair), OpenAI Codex and Google (Antigravity/Gemini). Each analyzes a decision independently and Claude delivers the final verdict. ALWAYS use when the user says 'council', 'consejo', 'second opinion', 'segunda opinión', 'ask codex and gemini', 'what do the others think'. Also use for a real discussion or decision with tradeoffs (architecture, choosing between options, strategy, pricing, an uncertain bug diagnosis, whether something is worth doing). Do NOT use for factual questions, execution tasks (write, fix, summarize) or trivial questions."
---

# Council: Claude + Codex + Google

The point is that these are **different models**: they fail in different ways. Where they agree, the signal is strong. Where they disagree, something deserves a closer look. Claude chairs: it listens to the others, but decides on the strength of the reasoning, never by vote.

Always answer the user in their own language.

## 1. Frame the question

- Gather the context that matters: relevant project files, data, constraints, and what the user already said. Read what you need (a few minutes, not an audit).
- Create a working folder outside the project: `DIR=$(mktemp -d -t council-XXXX)`.
- Write the question to `$DIR/prompt.md` with:
  1. The decision or question, stated neutrally. Do not include your opinion.
  2. Concrete context: paste the relevant code or data excerpts. The other models can read the project folder, but do not count on them exploring it well.
  3. What is at stake.
  4. This instruction: "Give your analysis and a concrete recommendation. State your assumptions and the risks. If the question is badly framed, say so. 400 words max. Do not modify any files."
- If the question is too vague, ask the user ONE clarifying question first.

### Never send secrets to the other models

What goes in `prompt.md` is sent to OpenAI and Google. Before running:
- Never include API keys, tokens, passwords, `.env` contents, private keys, connection strings or customer personal data. Replace them with `<REDACTED>`.
- If the question can't be asked without confidential material (for example, the user's employer code they may not share with third parties), tell the user and ask before sending.

## 2. Your own analysis first (before reading the others)

Write your own answer to `$DIR/claude.md` **before** you run the others, so they don't anchor you. Same instruction, same length limit.

## 3. Ask the other members in parallel

```bash
bash ~/.claude/skills/council/ask.sh "$DIR/prompt.md" "$DIR"
```

By default the members run in the isolated `$DIR` and only see the prompt, so paste the excerpts they need. Add the project folder as a third argument only when they must read the code themselves **and** the user agreed: read-only mode stops them from changing files, not from reading them (`.env` included).

The script refuses to send a prompt that looks like it contains a secret (exit code 3). If that happens, redact and retry; never weaken the check.

Run it in the background when it may take more than 2 minutes (default timeout: 300 s per member, `COUNCIL_TIMEOUT` variable). It prints one status line per member and `answered: N of M`. Read `$DIR/codex.md` and `$DIR/google.md`.

A member's file that starts with `[FAILED` is not an answer, even if it contains partial text. Carry on with the members that answered. If every member fails, tell the user the council could not meet, suggest `bash ~/.claude/skills/council/ask.sh --check`, and give only your own analysis, clearly labelled as such.

## 4. Second round: debate

Run a rebuttal round whenever **any two members recommend different actions**. This is not your call to skip: you are a party to the disagreement. The user can also force it with "debate", "debate a fondo" or "full debate", even when everyone agrees.

Write `$DIR/r2/prompt.md` with the original question and the three first-round answers **anonymized** (Answer A/B/C, in random order), and ask: "Which answer is strongest and why? Which has the biggest blind spot? What did all of them miss? Would you change your own recommendation? 200 words max." Run `ask.sh "$DIR/r2/prompt.md" "$DIR/r2"`. Also write your own round-2 review to `$DIR/r2/claude.md` before reading theirs.

If all members recommend the same action and the user didn't ask for a debate, skip this round and say so in the verdict.

## 5. Verdict (you chair)

Before writing it, **verify** against the code or data any factual claim a position depends on (an API that "doesn't exist", a bug that "is in X"). A false claim disqualifies that argument, whoever made it, including you.

Use this format, in the user's language:

```
## Council: {topic}

**Verdict:** {a clear recommendation in 1–2 sentences. No "it depends".}
*Answered: Claude, Codex, Google · Debate: {yes / no — everyone agreed}*

### Where they agree
- {points all members share → strong signal, but shared training can make all three wrong together: say when agreement rests on general opinion rather than on evidence from the code or data}

### Where they disagree
- **{topic}:** Claude says…, Codex says…, Google says… → I side with … because …

### What the others added
- {ideas or risks from Codex/Google that your own analysis missed; if none, say so}

### First step
{one concrete action}
```

Chair's rules:
- Decide on the quality of the reasoning, not the majority. If the other two agree against you, seriously reconsider; if you still think you're right, mark it in the verdict as **"⚠️ Claude overruled Codex and Google"**, state their strongest argument in its best form, and explain why you still disagree.
- Before rejecting any position, state its strongest argument first.
- Never present a council that didn't fully meet as complete: the *Answered* line must list only members that really answered.
- Credit ideas honestly: if Codex or Google saw something you didn't, say so.
- Don't paste the full answers. If the user wants them, tell them which folder they are in.
