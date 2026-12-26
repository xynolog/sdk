# Generated from protocol/specs/src/identifiers/kinds.json and each kind's schema; do not edit.
# Regenerate: make generate (codegen/lib/identifiers/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The kinds of id.

A value of one of these types is text that passed its kind's rule, which is the
schema's pattern. It is made here and nowhere else: by the kind's constructor,
which raises `InvalidIdentifier` for text the rule refuses, by `parse`, which
answers `None` instead, and by decoding, which goes through the same rule. It
is a `str`, so it reads as the text it is. One kind is not another: a type
checker refuses a `ResourceId` where an `AnnotationId` is wanted.
"""

import re
from typing import ClassVar, final

from xynolog._identifier import Identifier, InvalidIdentifier

__all__ = [
    "AnnotationId",
    "CallId",
    "ConversationId",
    "InvalidIdentifier",
    "JobId",
    "KbDid",
    "PrincipalDid",
    "ResourceId",
    "RunId",
    "TurnId",
    "UserId",
]


@final
class ResourceId(Identifier):
    """A resource's id: a name, never the resource's URI or a path. 1 to 128 of the letters `A`–`Z`
    and `a`–`z`, the digits, `_` and `-`. It is one segment of a URL and one name in a file
    system, and it is held to that wherever it enters: a gateway refuses a payload that carries
    anything else. How one is made is no part of the rule.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = "^[A-Za-z0-9_-]{1,128}$"
    _RULE: ClassVar[re.Pattern[str]] = re.compile("[A-Za-z0-9_-]{1,128}")


@final
class AnnotationId(Identifier):
    """An annotation's id: a name, never the annotation's URI. 1 to 128 of the letters `A`–`Z` and
    `a`–`z`, the digits, `_` and `-`. It is one segment of a URL and one name in a file system,
    and it is held to that wherever it enters: a gateway refuses a payload that carries anything
    else. How one is made is no part of the rule.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = "^[A-Za-z0-9_-]{1,128}$"
    _RULE: ClassVar[re.Pattern[str]] = re.compile("[A-Za-z0-9_-]{1,128}")


@final
class JobId(Identifier):
    """A job's id. 1 to 128 of the letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. It is one
    segment of a URL and one name in a file system, and it is held to that wherever it enters: a
    gateway refuses a payload that carries anything else. How one is made is no part of the
    rule.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = "^[A-Za-z0-9_-]{1,128}$"
    _RULE: ClassVar[re.Pattern[str]] = re.compile("[A-Za-z0-9_-]{1,128}")


@final
class UserId(Identifier):
    """The identity of whoever did something, a person or a software agent alike: a DID
    (`did:web:<domain>:users:<subject>`, `did:web:<domain>:agents:<subject>`), with no
    whitespace in it. Never a name, an address, or a row in a table. What follows `did:` is not
    constrained further: a subject is the issuer's, percent-encoded, and that encoding leaves
    some punctuation as it is.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = "^did:\\S+$"
    _RULE: ClassVar[re.Pattern[str]] = re.compile(
        "did:[^\\u0009-\\u000d\\u0020\\u00a0\\u1680\\u2000-\\u200a\\u2028-\\u2029\\u202f\\u205f\\u3000\\ufeff]+"
    )


@final
class PrincipalDid(Identifier):
    """A principal's DID, a person's or an agent's: `did:web:`, the domain of the knowledge base
    that named them, `:users:` or `:agents:`, and their subject, percent-encoded. It is as the
    gateway writes it (definitions/tables/principals/cases.ml), so it has one spelling, and a
    link that ends in one has one too. A `UserId` is any DID that did something, and a knowledge
    base's own is one of those; this is the DID of somebody it has a log of.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = (
        "^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*$"
    )
    _RULE: ClassVar[re.Pattern[str]] = re.compile(
        "did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*"
    )


@final
class KbDid(Identifier):
    """A knowledge base's DID: `did:web:` and its domain, whose parts `:` separates. What a
    knowledge base reports of itself: the knowledge base a service's health names, and the one a
    client connected to. It has one spelling. A part is ASCII letters, digits, `.`, `-` and `_`,
    written as themselves, and any other code point percent-encoded in upper case, but for `~`,
    which no DID holds; and none is empty, `.` or `..`. So nothing that normalizes a URL changes
    one, and two are the same knowledge base's only when they are the same code points.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = (
        "^did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+$"
    )
    _RULE: ClassVar[re.Pattern[str]] = re.compile(
        "did:web(:(\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+"
    )


@final
class ConversationId(Identifier):
    """A conversation's id: a name, never a path. 1 to 128 of the letters `a`–`z`, the digits, `_`
    and `-`. It names the folder the conversation is kept in, and has no capital, since a file
    system may ignore case: two ids that differed in nothing else would name one folder. Nor is
    it `aux`, `con`, `nul`, `prn`, `com1` to `com9` or `lpt0` to `lpt9`: a knowledge base with a
    folder of such a name cannot be checked out on Windows. A longer id may begin with one.
    Whoever begins a conversation chooses its id, and another conversation of the knowledge base
    has another.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = (
        "^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$"
    )
    _RULE: ClassVar[re.Pattern[str]] = re.compile(
        "([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})"
    )


@final
class TurnId(Identifier):
    """A turn's id, which is its own within its conversation. 1 to 128 of the letters `A`–`Z` and
    `a`–`z`, the digits, `_` and `-`. Whoever adds the turn chooses it, and sends it again with
    every attempt at that turn.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = "^[A-Za-z0-9_-]{1,128}$"
    _RULE: ClassVar[re.Pattern[str]] = re.compile("[A-Za-z0-9_-]{1,128}")


@final
class RunId(Identifier):
    """The id of a run of a model, which is its own within its conversation. 1 to 128 of the
    letters `A`–`Z` and `a`–`z`, the digits, `_` and `-`. Whoever starts the run chooses it.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = "^[A-Za-z0-9_-]{1,128}$"
    _RULE: ClassVar[re.Pattern[str]] = re.compile("[A-Za-z0-9_-]{1,128}")


@final
class CallId(Identifier):
    """The id of a tool call, which is its own within its run. 1 to 128 of the letters `A`–`Z` and
    `a`–`z`, the digits, `_` and `-`. Whoever records the call chooses it. A model's own id for
    a call may be one, where it is of this form.
    """

    __slots__ = ()
    PATTERN: ClassVar[str] = "^[A-Za-z0-9_-]{1,128}$"
    _RULE: ClassVar[re.Pattern[str]] = re.compile("[A-Za-z0-9_-]{1,128}")
