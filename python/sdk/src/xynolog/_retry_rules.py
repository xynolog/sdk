# Generated from protocol/specs/src/retry/rules.json; do not edit.
# Regenerate: make generate (codegen/lib/client_tables/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""protocol/specs/src/retry/rules.json, read as `RetryRules`."""

from typing import Final

from xynolog.types import RetryRules

__all__ = ["RULES"]

RULES: Final[RetryRules] = RetryRules.model_validate_json(
    '{"$comment":"What each retry rule retries, as sets: definitions/tables/retry/cas'
    "es.ml's rows are examples of them, and its `$comment` says what each rule is for"
    ". `boot` and `job` are asked only about a status, and retry one of `statuses` or"
    ", for `job`, one at or above `statusFrom`. `transport` retries one of `statuses`"
    " when the request carries an `Idempotency-Key` or its method is one of `idempote"
    "ntMethods`, and nothing with no status: a request whose connection failed is the"
    " transport's to send again, not this rule's (contract/TRANSPORT-CONTRACT.md). A "
    "session's ask of who its token is, which `validate` makes, is no request this ru"
    "le is asked about: it is sent again only for want of an answer, and never after "
    "a status, 503 among them (contract/TRANSPORT-CONTRACT.md \\u00a7 Failures; defini"
    "tions/tables/session/cases.ml, `startup`). `refresh` retries one of `statuses`, "
    "one at or above `statusFrom`, and, as `noResponse` says, an exchange the issuer "
    "did not answer. `follow` is asked only about the code a request failed with, by "
    "whoever sends that request again itself. When the code is one of `codes`, a job'"
    "s follower asks for the job's status again, a jobs unit lists the jobs again, an"
    "d a worker says who works here, claims and ends a job again, each after `jobAskA"
    "gainMs`. A held job sends a batch of annotations again (contract/WORKER-CONTRACT"
    ".md A5, which also sends one again, once, after `error`). No rule retries 401: a"
    ' refused credential is renewed before any rule is asked.","boot":{"statuses":[42'
    '9,503,504]},"job":{"statuses":[408,409,429],"statusFrom":500},"transport":{"stat'
    'uses":[408,413,429,500,502,503,504],"idempotentMethods":["GET","HEAD","PUT","DEL'
    'ETE","OPTIONS","TRACE"]},"refresh":{"statuses":[408,429],"statusFrom":500,"noRes'
    'ponse":true},"follow":{"codes":["bus.timeout","bus.peer-unavailable","rate-limit'
    'ed","unavailable"]}}'
)
