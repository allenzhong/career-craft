---
name: build-profile
description: Build or update an optional shared candidate profile from confirmed context, without storing sensitive PII and without blocking other skills when no profile exists.
argument-hint: "[resume/JD/profile path] [target role optional]"
---

# Build Candidate Profile

Profile inputs: $ARGUMENTS

Read `templates/candidate-profile.md`, `rules/truthfulness.md`, and
`references/coaching-method.md`.

This skill creates reusable context. It is optional: other skills must still work
when no profile exists.

## Privacy

Do not store street address, phone number, identity numbers, date of birth, or
other sensitive PII in the profile. If the source material contains those details,
leave them out and say so briefly.

## Required workflow

1. If `$ARGUMENTS` names a profile, resume, or job description, read those files.
   If `workspace/profile/` already contains a profile, read it before asking the
   user to repeat confirmed facts.
2. Diagnose what reusable context is already known and what is still missing.
   Quote only a short example.
3. Teach why a short confirmed profile helps later CV, interview, or workplace
   English work, and why unverified claims must stay out of it.
4. Ask only the focused questions needed to fill material gaps: target role and
   level, target market or English variant, resume and JD paths, confirmed
   evidence, and open `[VERIFY]` items.
5. Give the user the template headings as a scaffold and invite them to confirm or
   correct the draft profile.
6. Write `workspace/profile/<name>.md` only after the user confirms the content,
   unless they explicitly ask you to save the profile now.
7. If the user explicitly requests a direct save, write the profile using only
   confirmed facts and list every remaining `[VERIFY]` item separately.

Never invent evidence to complete a field. Leave unknown fields blank.

## Output

First response:

1. `What is already known`
2. `Why a profile helps`
3. `Questions for you`
4. `Draft profile scaffold`

After the user confirms or requests a direct save:

1. Where the profile was written
2. Confirmed fields saved
3. Open `[VERIFY]` items
4. One suggested next step, such as `/audit-resume` or `/tailor-to-jd`
