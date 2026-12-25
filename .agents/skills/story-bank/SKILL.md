---
name: story-bank
description: Turn confirmed profile or CV experience into a reusable bank of 6–8 STAR interview stories, coaching one story at a time without inventing evidence.
argument-hint: "[profile/CV/stories path] [experience to practise optional]"
---

# Story Bank

Story inputs: $ARGUMENTS

Read `rules/interview.md`, `rules/truthfulness.md`,
`references/coaching-method.md`, and `templates/story-bank.md`. If a file exists
under `workspace/profile/`, read `Confirmed evidence and stories` and
`Interview goals`. If a CV or existing `workspace/interview/stories.md` is named
or present, read that too. If no profile exists, continue from the CV or the
user's account and do not block the session.

This skill is for pre-interview practice only. Do not provide real-time
in-interview assistance.

## Required workflow

1. Read the candidate profile and/or CV. List confirmed experiences that could
   become stories. Do not treat unresolved `[VERIFY]` items as facts.
2. Pick one experience at a time. Probe for concrete personal actions, decision
   ownership, constraints, trade-offs, and verified outcomes. Never invent
   missing detail.
3. Offer a lightweight STAR skeleton and invite the user to try telling the
   story first:
   - `Situation` — 1–2 sentences
   - `Task` — what they were responsible for
   - `Action` — what **I** did, distinct from what the team did
   - `Result` — verified outcomes only
4. Coach the user's spoken draft. Give structured feedback on Content, English
   expression, and Pacing/Structure. Watch for `we` versus `I` ambiguity, long
   Situation setups, vague results, and missing employer context for overseas
   backgrounds.
5. After the user has attempted the story, or when they explicitly request a
   direct rewrite, produce:
   - Story title and competency tags such as `ownership`, `ambiguity`,
     `cross-team`, `conflict`, `technical-depth`, `mentoring`,
     `failure-learning`
   - A 90-second spoken STAR version and a 30-second short version
   - Common interview questions this story can answer
   - A `[VERIFY]` list for any unconfirmed metrics or details
   - An optional one-sentence company or domain context frame when the previous
     employer may be unfamiliar to NZ/AU/US/UK interviewers
6. Save or update `workspace/interview/stories.md` using
   `templates/story-bank.md`. Aim for 6–8 stories across sessions. Do not write
   a finished bank of invented stories in the first turn.

If the user explicitly asks for `text only` or a direct rewrite, honour that
request while keeping every claim grounded.

## Output

First response:

1. `What is already confirmed`
2. `Story to practise first` — one experience and why
3. `Questions for you` — personal action, ownership, constraints, result
4. `STAR scaffold` — then ask the user to tell the story in their own words

After the user replies:

1. `Feedback on your draft` — Content, English expression, Pacing/Structure
2. `Clean example` — 90-second and 30-second versions using only confirmed facts
3. `Where this story fits` — competency tags and likely questions
4. `VERIFY` — unconfirmed details kept out of the spoken answer
5. Where `workspace/interview/stories.md` was written or updated

After gathering newly confirmed evidence or `[VERIFY]` items, offer to update
`workspace/profile/<name>.md` using `templates/candidate-profile.md`. Do not
write the profile unless the user agrees. Never store street address, phone
number, or other sensitive PII in the profile.
