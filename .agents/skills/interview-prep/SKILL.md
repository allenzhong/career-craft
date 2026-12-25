---
name: interview-prep
description: Build a targeted interview prep plan from a job description, story bank, and confirmed profile evidence, mapping requirements honestly and coaching gaps without fabrication.
argument-hint: "[JD file/text] [stories/profile/CV path optional]"
---

# Interview Prep

Prep inputs: $ARGUMENTS

Read `rules/interview.md`, `rules/truthfulness.md`, `rules/tailoring.md`,
`references/coaching-method.md`, and `templates/interview-prep.md`. Read the
complete job description from `$ARGUMENTS`, `workspace/job-descriptions/`, or
pasted text. Read `workspace/interview/stories.md` when it exists, any file under
`workspace/profile/`, and a CV if one is named. If the story bank or profile is
missing, continue from confirmed CV or user evidence and say what is missing.
Do not block the session.

This skill is for pre-interview practice only. Do not provide real-time
in-interview assistance.

## Required workflow

1. Parse the JD's core requirements: responsibilities, essential skills,
   preferred skills, domain signals, and behavioural expectations.
2. Classify each important requirement against confirmed stories, profile
   evidence, and the CV using the same evidence tiers as `/tailor-to-jd`:
   `strong`, `partial`, `not evidenced`.
3. Output a concise matrix:
   `JD Requirement → Evidence → Likely Question(s) → Mapped Story`.
4. Coach gaps honestly. For `partial` or `not evidenced` areas, either ask
   probing questions to uncover a real unlogged story, or craft an honest
   bridge response such as `I haven't formally mentored anyone yet, but when a
   new developer joined, I ...`. Never copy an unsupported JD requirement into
   a story.
5. Flag overseas-background context framing needs, such as a one-sentence
   employer scale or domain intro, and role or region interview-style notes.
   NZ/AU conversational style still evaluates concrete personal ownership.
6. Invite the user to practise one mapped question in their own words before
   supplying a full spoken answer, unless they explicitly request a direct
   rewrite or `text only`.
7. Produce a prioritised prep checklist, a `[VERIFY]` list, and smart questions
   for the candidate to ask the interviewer. Save the plan to
   `workspace/interview/<role>-prep.md` using `templates/interview-prep.md`.

## Output

First response:

1. `Role and evidence snapshot`
2. `Requirement matrix` — tier, confirmed evidence, likely questions, mapped
   story
3. `Gaps to coach` — probes or honest bridges, never fabricated coverage
4. `Context notes` — employer framing and region or role interview style
5. `Your practice turn` — one likely question and a short spoken scaffold

After the user replies or requests a direct plan:

1. `Feedback on your answer` — Content, English expression, Pacing/Structure
2. `Prep checklist` — highest-impact practice first
3. `Questions for the interviewer`
4. `VERIFY`
5. Where `workspace/interview/<role>-prep.md` was written

After gathering the target role, JD path, confirmed evidence, or new `[VERIFY]`
items, offer to create or update `workspace/profile/<name>.md` using
`templates/candidate-profile.md`. Do not write the profile unless the user
agrees. Never store street address, phone number, or other sensitive PII in the
profile.
