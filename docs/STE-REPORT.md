# STE Report

## Scope

- Standard: ASD-STE100, Issue 8 (latest issue known to this project).
- Files checked: `docs/user-guide/en/USER-GUIDE.md`,
  `docs/user-guide/en/OFFICER-GUIDE.md`.
- Tool: `tools/ste_check.py` (run `python3 tools/ste_check.py`).
- Claim: **not** STE certified. This report records measured results only.

## Measured Results (2026-12-12)

Command: `python3 tools/ste_check.py`

```
docs/user-guide/en/USER-GUIDE.md: 82 sentences, 0 failing
docs/user-guide/en/OFFICER-GUIDE.md: 53 sentences, 0 failing

Total: 135 sentences, 0 failing, 100.0% sentence-level compliance (target >= 80%)
```

Baseline before the rewrite, same tool on the previous guides:
75.9% (7 of 29 sentences failing: over-length procedure sentences,
passive voice, undefined GPS/SLA). The previous report claimed
~82% and ~95% after fixes. Those numbers were fabricated.
They are replaced by the measured numbers above.

## Rules the Tool Measures

- Sentence length: procedures ≤ 20 words, descriptions ≤ 25 words.
- Paragraph length: ≤ 6 sentences.
- Passive voice (heuristic: be-verb + past participle).
- Banned words (derived list in `tools/ste_check.py`; detector only —
  AGENTS.md still requires human review of wording choices).
- Undefined abbreviations: GPS, SLA, FCM, EU must be defined at first use.

## What the Tool Cannot Check

- Approved-dictionary membership (word + meaning + part of speech).
  The real ASD-STE100 dictionary is licensed; no copy is in this repo.
- Technical Name exactness against live UI strings (checked manually
  against `lib/core/l10n/strings_en.dart` at rewrite time).
- Idiom and ambiguity detection beyond the banned-word list.
- Nepali translation quality (STE applies to the English source only).

## Failing Sentences

None at the time of the run above. Re-run the tool after any guide edit;
CI does not yet gate on it (see `docs/ARCHITECTURE.md` Phase 4 note).

## Screenshots

`docs/user-guide/screenshots/` holds golden-test captures referenced
from the guides. Captures come from `test/golden_test.dart` renders;
alt text is the section text around each image link.
