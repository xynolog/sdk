#!/usr/bin/env python3
"""The conformance run's implementations file names every SDK the Makefile's
LANGUAGES does, and no other, in the same order (sdk-validation.md D3).

conformance/implementations.json restates the language list; make
conformance-<language> runs Protocol's suites against the drivers its entry
names. A language the file lacks is one whose drivers nothing runs."""

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def main() -> int:
    makefile = (ROOT / "Makefile").read_text()
    match = re.search(r"^LANGUAGES := (.+)$", makefile, re.MULTILINE)
    if match is None:
        print("Makefile states no LANGUAGES", file=sys.stderr)
        return 1
    languages = match.group(1).split()
    manifest = ROOT / "conformance" / "implementations.json"
    sdks = list(json.loads(manifest.read_text())["sdks"])
    if sdks != languages:
        print(
            f"{manifest.relative_to(ROOT)} names the SDKs {sdks}; "
            f"the Makefile's LANGUAGES are {languages}",
            file=sys.stderr,
        )
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
