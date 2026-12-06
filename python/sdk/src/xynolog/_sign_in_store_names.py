# Generated from protocol/specs/src/sign-in-store/names.json; do not edit.
# Regenerate: make generate (codegen/lib/sign_in/store_names.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The names of the sign-in store's files, and the byte a Windows writer
locks."""

from typing import Final

__all__ = ["FILE_NAME", "LOCK_NAME", "LOCK_OFFSET_HIGH"]

# The store's file in the launcher's state home, beside its lock.
FILE_NAME: Final = "tokens.json"

# The file every writer of the store locks, beside the store, from before its read until after
# its rename.
LOCK_NAME: Final = "tokens.lock"

# The high 32 bits of the offset of the first byte of the lock a Windows writer locks, whose low
# 32 bits are 0: far past anything a lock file holds, so a writer that locks the whole file
# holds it too.
LOCK_OFFSET_HIGH: Final = 0x40000000
