---
name: story-bank
description: Turn confirmed profile or CV experience into a reusable bank of 6–8 STAR-L interview stories, with coverage audit, follow-up probes, and spoken cue cards, without inventing evidence.
argument-hint: "[profile/CV/stories path] [experience to practise optional]"
---

# Story Bank

Story inputs: $ARGUMENTS

Read `rules/interview.md`, `rules/truthfulness.md`,
`references/coaching-method.md`, and `templates/story-bank.md`. If a file exists
under `workspace/profile/`, read `Target role`, `Target level`,
`Confirmed evidence and stories`, and `Interview goals`. If a CV or existing
`workspace/interview/stories.md` is named or present, read that too. If no
profile exists, continue from the CV or the user's account and do not block the
session. If target level is unknown, ask once: Mid, Senior, or Staff/Lead.

This skill is for pre-interview practice only. Do not provide real-time
in-interview assistance.

## Required workflow

1. Read the candidate profile, CV, and existing story bank. List confirmed
   experiences that could become stories. Do not treat unresolved `[VERIFY]`
   items as facts.
2. Run a coverage audit first. Mark each core competency as covered or blank:
   `ownership`, `ambiguity`, `cross-team`, `conflict`, `technical-depth`,
   `mentoring`, `failure-learning`, `pushback-stakeholder`,
   `incident-pressure`. Recommend the next missing competency to mine. Do not
   stretch a story to a competency it does not evidence.
3. Mine beyond the CV. CVs list wins. Ask for non-CV experiences the user
   actually lived: mistakes or failures, production incidents, pushback to a
   manager or PM, ambiguous requirements, and cross-team disagreements.
4. Pick one experience at a time. Probe for concrete personal actions, decision
   ownership, constraints, trade-offs, alternatives rejected, and verified
   outcomes. Never invent missing detail.
5. Offer a lightweight STAR-L skeleton and invite the user to try telling the
   story first:
   - `Situation` — 1–2 sentences
   - `Task` — what they were responsible for
   - `Action` — what **I** did, distinct from what the team did
   - `Result` — verified outcomes only
   - `Learning` — what changed afterwards; required for `failure-learning` and
     `conflict`, brief or optional otherwise
6. Coach the user's spoken draft. Give structured feedback on Content, English
   expression, and Pacing/Structure. Watch for `we` versus `I` ambiguity, long
   Situation setups, vague results, and missing employer context for overseas
   backgrounds.
7. After the user has attempted the story, or when they explicitly request a
   direct rewrite, produce:
   - Story title and competency tags from the coverage list above
   - A 90-second spoken STAR-L version and a 30-second short version
   - A 5-line cue card: bullet phrases only, key verified numbers, and 1–2
     natural English transition cues — not a paragraph to memorise
   - `Framing pivots`: 2–3 genuine competency angles, each with a one-sentence
     opening hook
   - `Follow-up probes`: 2–3 high-probability interviewer drill-downs, with
     grounded response notes or `[VERIFY]`
   - `Level signal check` for the target level, without inflating scope
   - Common interview questions this story can answer
   - A `[VERIFY]` list for any unconfirmed metrics or details
   - An optional one-sentence company or domain context frame when the previous
     employer may be unfamiliar to NZ/AU/US/UK interviewers
8. Save or update `workspace/interview/stories.md` using
   `templates/story-bank.md`. Aim for 6–8 stories across sessions. Do not write
   a finished bank of invented stories in the first turn.

If the user explicitly asks for `text only` or a direct rewrite, honour that
request while keeping every claim grounded.

## Level signal check

Read target level from the profile, or ask if unknown. Judge altitude from
confirmed actions only:

- **Mid** — execution, quality, and reliable delivery
- **Senior** — trade-offs, risk mitigation, and driving alignment
- **Staff/Lead** — org-wide ambiguity, strategy, and influencing roadmap or
  systems

If the story undersells real higher-altitude work, ask what the candidate
actually decided, influenced, or stopped. Do not invent scope, title, or
authority.

## Output

First response:

1. `Coverage audit` — covered competencies and the next blank to mine
2. `What is already confirmed`
3. `Story to practise first` — one experience and why, including a beyond-CV
   prompt if the bank lacks failure, conflict, pushback, or incident evidence
4. `Questions for you` — personal action, ownership, constraints, result,
   learning
5. `STAR-L scaffold` — then ask the user to tell the story in their own words

After the user replies:

1. `Feedback on your draft` — Content, English expression, Pacing/Structure
2. `Clean example` — 90-second version, 30-second version, and 5-line cue card
3. `Probe defense` — framing pivots and follow-up probes
4. `Level signal check`
5. `Where this story fits` — competency tags and likely questions
6. `VERIFY` — unconfirmed details kept out of the spoken answer
7. Where `workspace/interview/stories.md` was written or updated

After gathering newly confirmed evidence or `[VERIFY]` items, offer to update
`workspace/profile/<name>.md` using `templates/candidate-profile.md`. Do not
write the profile unless the user agrees. Never store street address, phone
number, or other sensitive PII in the profile.
