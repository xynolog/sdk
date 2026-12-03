# Generated from protocol/specs/src/retry/rules.json; do not edit.
# Regenerate: make generate (codegen/lib/client_tables/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""protocol/specs/src/retry/rules.json, read as `RetryRules`."""

from typing import Final

from xynolog.types import RetryRules

__all__ = ["RULES"]

RULES: Final[RetryRules] = RetryRules.model_validate_json(
    '{"$comment":"What each retry rule retries, as sets: retry/cases.json\'s rows are '
    "examples of them, and its `$comment` says what each rule is for. `boot` and `job"
    "` are asked only about a status, and retry one of `statuses` or, for `job`, one "
    "at or above `statusFrom`. `transport` retries one of `statuses` when the request"
    " carries an `Idempotency-Key` or its method is one of `idempotentMethods`, and n"
    "othing with no status: a request whose connection failed is the transport's to s"
    "end again, not this rule's (contract/TRANSPORT-CONTRACT.md). A session's ask of "
    "who its token is, which `validate` makes, is no request this rule is asked about"
    ": it is sent again only for want of an answer, and never after a status, 503 amo"
    "ng them (contract/TRANSPORT-CONTRACT.md \\u00a7 Failures; specs/src/session/cases"
    ".json, `startup`). `refresh` retries one of `statuses`, one at or above `statusF"
    "rom`, and, as `noResponse` says, an exchange the issuer did not answer. `follow`"
    " is asked only about the code a job's follower's ask for the job's status failed"
    " with, and asks it again at its next poll when the code is one of `codes`. No ru"
    'le retries 401: a refused credential is renewed before any rule is asked.","boot'
    '":{"statuses":[429,503,504]},"job":{"statuses":[408,429],"statusFrom":500},"tran'
    'sport":{"statuses":[408,413,429,500,502,503,504],"idempotentMethods":["GET","HEA'
    'D","PUT","DELETE","OPTIONS","TRACE"]},"refresh":{"statuses":[408,429],"statusFro'
    'm":500,"noResponse":true},"follow":{"codes":["bus.timeout","bus.peer-unavailable'
    '","rate-limited","unavailable"]}}'
)
