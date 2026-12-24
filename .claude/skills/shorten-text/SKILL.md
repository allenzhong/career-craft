---
name: shorten-text
description: Shorten CV text to a requested word, character, line, or page constraint while preserving identity, evidence, important keywords, and natural professional English.
argument-hint: "[text/file] [target length, e.g. minus 10 words or 80 words]"
---

# Shorten Text

Shorten: $ARGUMENTS

Read `rules/cv.md`, `rules/editorial-style.md`, `rules/truthfulness.md`, and
`rules/ats-and-layout.md`. If a file exists under `workspace/profile/`, read it for
reusable context; if none exists, continue.

## Priority order

Remove or compress:

1. Repetition
2. Filler and generic adjectives
3. Redundant technology lists
4. Weak qualifiers and throat-clearing
5. Low-value detail

Preserve:

1. Professional identity
2. Target-role relevance
3. Verified outcomes and differentiators
4. Meaning, grammar, and natural rhythm
5. Important supported ATS terminology

Return only the shortened text unless the user requests an explanation. State the
final word or character count when a numeric constraint is supplied.

