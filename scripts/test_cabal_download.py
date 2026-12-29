#!/usr/bin/env python3
"""haskell/scripts/cabal-download.sh runs a cabal download again while it fails, and fails when the last one does.

`cabal` and `sleep` are stand-ins: the one fails as often as a test says, with what cabal prints when Hackage refuses
it, and the other records the wait it is asked for and waits none of it.

    python3 scripts/test_cabal_download.py
"""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path
from typing import override

SCRIPT = Path(__file__).resolve().parents[1] / "haskell" / "scripts" / "cabal-download.sh"
REFUSAL = "Exception Unexpected response 503 for http://hackage.haskell.org/timestamp.json"


class CabalDownload(unittest.TestCase):
    @override
    def setUp(self) -> None:
        self.directory = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.stand_in("sleep", f'echo "$*" >> {self.directory}/slept')

    def stand_in(self, name: str, body: str) -> None:
        command = self.directory / name
        command.write_text(f"#!/bin/sh\n{body}\n")
        command.chmod(0o755)

    def recorded(self, name: str) -> list[str]:
        path = self.directory / name
        return path.read_text().splitlines() if path.exists() else []

    def download(self, *arguments: str, refusals: int) -> subprocess.CompletedProcess[str]:
        self.stand_in(
            "cabal",
            f'echo "$*" >> {self.directory}/asked\n'
            f'[ "$(wc -l < {self.directory}/asked)" -gt {refusals} ] || {{ echo "{REFUSAL}"; exit 1; }}',
        )
        return subprocess.run(
            ["bash", str(SCRIPT), *arguments],
            env={**os.environ, "PATH": f"{self.directory}:{os.environ['PATH']}"},
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            check=False,
        )

    def test_a_download_that_succeeds_is_the_only_one(self) -> None:
        result = self.download("update", refusals=0)
        assert result.returncode == 0, result.stdout
        assert self.recorded("asked") == ["update --verbose=verbose+nowrap"]
        assert self.recorded("slept") == []

    def test_a_server_that_refuses_once_is_asked_again(self) -> None:
        result = self.download("build", "--only-download", "exe:consumer", refusals=1)
        assert result.returncode == 0, result.stdout
        assert self.recorded("asked") == ["build --only-download exe:consumer --verbose=verbose+nowrap"] * 2
        assert self.recorded("slept") == ["5"]
        assert REFUSAL in result.stdout

    def test_a_server_that_goes_on_refusing_fails_with_its_address_and_status(self) -> None:
        result = self.download("update", refusals=99)
        assert result.returncode == 1
        assert len(self.recorded("asked")) == 5
        assert self.recorded("slept") == ["5", "10", "20", "40"]
        assert result.stdout.endswith(f"{REFUSAL}\n"), result.stdout


if __name__ == "__main__":
    unittest.main()
