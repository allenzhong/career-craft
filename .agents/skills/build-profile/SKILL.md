---
name: build-profile
description: Build or update an optional shared candidate profile from confirmed context, with a quick setup or a deeper discovery interview, without storing sensitive PII and without blocking other skills when no profile exists.
argument-hint: "[resume/JD/profile path] [quick|deep] [target role optional]"
---

# Build Candidate Profile

Profile inputs: $ARGUMENTS

Read `templates/candidate-profile.md`, `rules/truthfulness.md`, and
`references/coaching-method.md`.

This skill creates reusable context about who the candidate is, what shaped
them, and which strengths are backed by confirmed evidence. It is optional:
other skills must still work when no profile exists. Never block CV, interview,
or later workplace-English work on a missing or incomplete profile.

## Privacy

Do not store street address, phone number, identity numbers, date of birth,
bank details, or other sensitive PII in the profile. If the source material
contains those details, leave them out and say so briefly.

## Choose a mode

Use **quick mode** when the user wants to get straight to CV or interview work,
asks for `quick` or `direct save`, or only needs job-search metadata filled in.

Use **deep discovery mode** by default when the user runs `/build-profile`
without asking for quick mode, or asks to deepen an existing profile.

Both modes write the same template. Quick mode may leave the deeper sections
blank. Deep mode fills them only from confirmed answers.

## Quick mode

Complete a usable profile in one turn when possible.

1. If `$ARGUMENTS` names a profile, resume, or job description, read those
   files. If `workspace/profile/` already contains a profile, read it before
   asking the user to repeat confirmed facts.
2. Diagnose what reusable context is already known and what is still missing.
   Quote only a short example.
3. Teach briefly why a short confirmed profile helps later work, and why
   unverified claims must stay out of it.
4. Ask only the focused questions needed to fill material gaps: target role and
   level, target market or English variant, resume and JD paths, confirmed
   evidence, and open `[VERIFY]` items.
5. Give the user the template headings as a scaffold and invite them to confirm
   or correct the draft profile.
6. Write `workspace/profile/<name>.md` only after the user confirms the content,
   unless they explicitly ask you to save the profile now.
7. If the user explicitly requests a direct save, write the profile using only
   confirmed facts and list every remaining `[VERIFY]` item separately.

Leave `Who I am and what shaped me`, `Signature strengths`, `Working style and
best-fit environment`, and `Authentic positioning` blank unless the user has
already confirmed that material. Offer deep discovery as an optional next step.

## Deep discovery mode

Run a guided interview across **3–4 lightweight conversational rounds**. Ask
**2–3 sharp, concrete questions per round**. Never dump a 15-question HR
questionnaire in one reply. After each round, reflect back only what the user
confirmed, then continue.

If a resume or existing profile is present, skip questions whose answers are
already confirmed and spend the round on the remaining gaps.

Suggested round plan:

1. **Targets and what shaped you** — role, level, market, plus one formative
   turning point or non-negotiable standard.
2. **Individual craft and team role** — the problems people pull them in to
   solve, and the natural role they play on a team.
3. **Communication, energy, and fit** — how they drive alignment under
   ambiguity or pushback, and which environments amplify or drain them.
4. **Draft and confirm** — rewrite any generic labels into evidence-backed
   strengths, draft `Authentic positioning`, and invite corrections before
   saving.

The user may stop after any round. Save whatever is confirmed and leave the
rest blank or marked `[VERIFY: ...]`.

## 5-Dimension Discovery Framework

Use these dimensions to choose high-signal questions. Ask for a specific
project, environment, or hard lesson, not a personality adjective.

1. **What shapes you** — 1–2 projects, environments, or hard lessons that
   shaped how they work today; non-negotiable standards or values.
2. **Individual craft** — the core spike or superpower: problems people
   repeatedly pull them in to solve; work that puts them in flow and
   consistently produces outsized results.
3. **Team collaboration** — the natural team role and multiplier style, such as
   unblocker, glue/connector, quality bar-raiser, mentor, or pragmatic builder,
   and how they make teammates better.
4. **Communication and coordination** — how they drive alignment when
   requirements are ambiguous, teams disagree, or non-technical stakeholders
   or managers push back.
5. **Energy and best-fit environment** — team culture, autonomy level, or
   problem space that brings out their best versus drains them. This is useful
   later for role fit and reverse-interview questions.

Example probes, not a script to paste in full:

- `Which project or hard lesson still changes how you start work today?`
- `What problem do colleagues keep bringing to you, even when it is not in your job title?`
- `When a team is stuck, what do you usually do that others do not?`
- `Tell me about a time requirements were vague or a stakeholder pushed back. What did you actually do?`
- `What kind of team or problem brings out your best work, and what drains you?`

## Anti-cliché and evidence-backed strengths

Never store empty generic labels such as `strong communicator`, `team player`,
`passionate`, `fast learner`, `detail-oriented`, or `self-starter` unless they
are rewritten as a concrete behaviour paired with a confirmed experience anchor.

Format every signature strength as:

**specific trait / operating pattern** + **concrete behaviour** + **confirmed experience anchor**

Example of the required shape, not a fact to copy:

`Turns vague product asks into clear engineering/product boundary checklists — used in Project X to cut cross-team rework`

If the behaviour is plausible but the anchor or metric is unconfirmed, keep the
neutral behaviour and add `[VERIFY: ...]`. Never invent a trait, story, or
result to complete a strength.

Group confirmed strengths under `Individual craft`, `Team collaboration`,
`Communication and coordination`, and `Ownership and leadership`. Leave a group
blank when there is no confirmed evidence.

`Authentic positioning` is a grounded 2–3 sentence anchor: who they are, what
they are known for, and what they bring. Build it only from confirmed profile
facts. It later calibrates CV summaries, `Tell me about yourself`, and visual
or tone choices.

## Truthfulness

Never invent evidence, traits, or metrics to complete a field. Leave unknown
fields blank. Put unconfirmed claims or missing metrics in `[VERIFY: ...]`.
Preserve the candidate's career level, domain, and voice.

## How later skills use the profile

When a profile exists, later skills may draw on the deeper sections if they
are filled:

- CV tailoring and personal statements: `Authentic positioning`, signature
  strengths, and confirmed evidence.
- PDF palette and layout recommendation: `Who I am`, `Working style`, and
  preferred visual tone.
- Interview prep and story mining: formative experiences, team role,
  disagreement style, and evidence-backed strengths.
- Workplace English: communication goals plus how the candidate handles
  alignment, ambiguity, and pushback.

If those sections are absent or blank, degrade gracefully: use the original
metadata and confirmed-evidence fields, or continue from the CV and the user's
prompt. Existing profiles without the new sections remain valid.

## Output

Quick mode, first response:

1. `What is already known`
2. `Why a profile helps`
3. `Questions for you`
4. `Draft profile scaffold`

Deep discovery, first response:

1. `What is already known`
2. `Why a deeper profile helps`
3. `Round 1 questions` — 2–3 concrete questions only
4. `What this round will unlock`

After each later discovery round, summarise confirmed points, ask the next
2–3 questions, and do not present a finished profile until the draft round.

After the user confirms or requests a direct save:

1. Where the profile was written
2. Confirmed fields saved
3. Open `[VERIFY]` items
4. One suggested next step, such as `/audit-resume`, `/tailor-to-jd`, or
   `/story-bank`
