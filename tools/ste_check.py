#!/usr/bin/env python3
"""STE checker for the English user guides.

Measures what is mechanically checkable against the simplified
ASD-STE100 rules in AGENTS.md (Issue 8 used as reference; this is a
local approximation, not an ASD dictionary):

- Sentence length: procedures <= 20 words, descriptions <= 25 words.
- Paragraph length: <= 6 sentences.
- Passive voice (heuristic: be-verb + past participle).
- Banned words (derived list: words STE does not approve or that
  create ambiguity in procedures).
- Undefined abbreviations: an ALL-CAPS token used before its first
  parenthetical definition, or never defined in the file.

Not checkable automatically (documented in STE-REPORT.md):
approved-dictionary membership per word/part of speech, technical-name
exactness, idiom detection.

Usage:
    python3 tools/ste_check.py [--limit N] [FILE ...]
Defaults to the two English guides. Exit code 0 when no failures,
1 otherwise. Prints the measured sentence-level compliance rate.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

MAX_PROCEDURE_WORDS = 20
MAX_DESCRIPTION_WORDS = 25
MAX_SENTENCES_PER_PARAGRAPH = 6

# Detector only. Procedures must use imperative active voice.
# "must" (obligation) and "can" (ability) are approved by AGENTS.md.
BANNED_WORDS = {
    "should",
    "may",
    "might",
    "shall",
    "will be able to",
    "need to",
    "needs to",
    "want to",
    "wants to",
    "please",
    "just",
    "simply",
    "easily",
    "quickly",
    "thing",
    "stuff",
    "get",
    "go to",
    # "go to" is banned only as a phrasal-verb ambiguity risk in
    # procedures; the checker flags it everywhere for manual review.
}

# Abbreviations the app uses; each must be defined at first use in a
# guide (parenthetical or "X (ABBR)" pattern) or the use is flagged.
KNOWN_ABBREVIATIONS = {"GPS", "SLA", "FCM", "EU"}

PASSIVE_RE = re.compile(
    r"\b(am|is|are|was|were|be|been|being)\s+"
    r"(\w+(?:ed|en)|written|taken|given|shown|sent|saved|created|deleted|assigned)\b",
    re.IGNORECASE,
)
ABBREV_RE = re.compile(r"\b[A-Z]{2,5}\b")
SENTENCE_SPLIT_RE = re.compile(r"(?<=[.!?])\s+")


def strip_markdown(text: str) -> str:
    """Remove markdown syntax so word counts measure prose only."""
    text = re.sub(r"```.*?```", " ", text, flags=re.DOTALL)
    text = re.sub(r"`([^`]*)`", r"\1", text)
    text = re.sub(r"!\[[^\]]*\]\([^)]*\)", " ", text)
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"^#{1,6}\s*", "", text, flags=re.MULTILINE)
    text = re.sub(r"^[\s]*[-*+]\s+", "", text, flags=re.MULTILINE)
    text = re.sub(r"^[\s]*\d+\.\s+", "", text, flags=re.MULTILINE)
    text = re.sub(r"[*_>]", "", text)
    text = re.sub(r"\|", " ", text)
    return text


def split_sentences(paragraph: str) -> list[str]:
    return [s.strip() for s in SENTENCE_SPLIT_RE.split(paragraph) if s.strip()]


def check_file(path: Path) -> dict:
    raw = path.read_text(encoding="utf-8")
    text = strip_markdown(raw)

    failures: list[str] = []
    total_sentences = 0
    failed_sentences = 0

    paragraphs = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip()]
    # Headings are single-line paragraphs; skip pure headings.
    defined: dict[str, bool] = {}

    for para in paragraphs:
        # A line that is only a short heading has no terminal punctuation.
        if not re.search(r"[.!?]", para) and "\n" not in para.strip():
            continue
        sentences = split_sentences(re.sub(r"\s+", " ", para))
        if len(sentences) > MAX_SENTENCES_PER_PARAGRAPH:
            failures.append(
                f"{path.name}: paragraph has {len(sentences)} sentences "
                f"(max {MAX_SENTENCES_PER_PARAGRAPH}): {sentences[0][:80]}..."
            )
        is_procedure = bool(
            re.search(r"(^|\n)\s*(Step\b|\d+\.)", para)
        ) or para.lstrip().startswith(("1.", "Step"))
        limit = (
            MAX_PROCEDURE_WORDS if is_procedure else MAX_DESCRIPTION_WORDS
        )
        for sentence in sentences:
            total_sentences += 1
            problems: list[str] = []
            words = sentence.split()
            if len(words) > limit:
                problems.append(
                    f"{len(words)} words > {limit} ({'procedure' if is_procedure else 'description'})"
                )
            low = sentence.lower()
            for banned in sorted(BANNED_WORDS):
                if re.search(rf"\b{re.escape(banned)}\b", low):
                    problems.append(f"banned word: {banned!r}")
            if PASSIVE_RE.search(sentence):
                problems.append("possible passive voice")
            for abbr in ABBREV_RE.findall(sentence):
                if abbr in KNOWN_ABBREVIATIONS and abbr not in defined:
                    # Defined if "(ABBR)" or "ABBR (...)" appears at/near use.
                    pattern = rf"\b{re.escape(abbr)}\b\s*\("
                    pattern2 = rf"\({re.escape(abbr)}\)"
                    if re.search(pattern, sentence) or re.search(pattern2, sentence):
                        defined[abbr] = True
                    else:
                        problems.append(f"undefined abbreviation: {abbr}")
                        defined[abbr] = True  # flag once per file
            if problems:
                failed_sentences += 1
                failures.append(
                    f"{path.name}: [{'; '.join(problems)}] "
                    f"{sentence[:120]}"
                )

    return {
        "file": str(path),
        "sentences": total_sentences,
        "failed": failed_sentences,
        "failures": failures,
    }


def main(argv: list[str]) -> int:
    limit = 0
    files: list[Path] = []
    i = 0
    while i < len(argv):
        arg = argv[i]
        if arg == "--limit" and i + 1 < len(argv):
            limit = int(argv[i + 1])
            i += 2
            continue
        files.append(Path(arg))
        i += 1
    if not files:
        files = [
            Path("docs/user-guide/en/USER-GUIDE.md"),
            Path("docs/user-guide/en/OFFICER-GUIDE.md"),
        ]

    total = failed = 0
    all_failures: list[str] = []
    for f in files:
        result = check_file(f)
        total += result["sentences"]
        failed += result["failed"]
        all_failures.extend(result["failures"])
        print(
            f"{result['file']}: {result['sentences']} sentences, "
            f"{result['failed']} failing"
        )

    passed = total - failed
    pct = (100.0 * passed / total) if total else 0.0
    print(
        f"\nTotal: {total} sentences, {failed} failing, "
        f"{pct:.1f}% sentence-level compliance (target >= 80%)"
    )
    shown = all_failures[:limit] if limit else all_failures
    for failure in shown:
        print(f"FAIL: {failure}")
    if limit and len(all_failures) > limit:
        print(f"... and {len(all_failures) - limit} more failures")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
