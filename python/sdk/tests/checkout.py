"""Where this package is in the checkout, and the root of Protocol's printed tree.

`make test-python` lays the tree over the checkout's `protocol/` before the
tests run.
"""

from pathlib import Path
from typing import Final

PACKAGE: Final = Path(__file__).resolve().parents[1]
ROOT: Final = PACKAGE.parents[1]
PROTOCOL: Final = ROOT / "protocol"
"""The root every test hands `xynolog.protocol_data`, the one reader of the tree."""
