# Generated from protocol/specs/src/retry/rules.json; do not edit.
# Regenerate: make generate (codegen/lib/retry_rules/python.ml)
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
    "end again, not this rule's (contract/TRANSPORT-CONTRACT.md). `refresh` retries o"
    "ne of `statuses`, one at or above `statusFrom`, and, as `noResponse` says, an ex"
    "change the issuer did not answer. `follow` is asked only about the code a job's "
    "follower's ask for the job's status failed with, and asks it again at its next p"
    "oll when the code is one of `codes`. No rule retries 401: a refused credential i"
    's renewed before any rule is asked.","boot":{"statuses":[429,503,504]},"job":{"s'
    'tatuses":[408,429],"statusFrom":500},"transport":{"statuses":[408,413,429,500,50'
    '2,503,504],"idempotentMethods":["GET","HEAD","PUT","DELETE","OPTIONS","TRACE"]},'
    '"refresh":{"statuses":[408,429],"statusFrom":500,"noResponse":true},"follow":{"c'
    'odes":["bus.timeout","bus.peer-unavailable","rate-limited","unavailable"]}}'
)
