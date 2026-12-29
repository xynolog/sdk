"""What a job was asked to do, by its type.

A job states its parameters as everybody is told them (`JobParams`): those of
its description, but for the `context` a resource is made from, and what the
dispatcher adds. Read by the job's type, without what the dispatcher adds,
they are what somebody asked for.
"""

from typing import Final, assert_never

from pydantic import JsonValue, TypeAdapter

from xynolog.model import written
from xynolog.required import decoded_as
from xynolog.types import Fault, Job, JobParams, MarkJobParams, YieldJobRequest

__all__ = ["job_description"]

_DISPATCHER_ADDS: Final = frozenset(field.alias or name for name, field in JobParams.model_fields.items())
"""The members of a job's params the dispatcher adds to what was asked: every one `JobParams` names."""
_MARK: Final = TypeAdapter[MarkJobParams](MarkJobParams)
_YIELD: Final = TypeAdapter[YieldJobRequest](YieldJobRequest)


def asked_for(params: JobParams) -> JsonValue:
    """`params` with what the dispatcher adds left out.

    The package's own, and no part of what this module offers: it is not in `__all__`.
    """
    return {name: member for name, member in written(params).items() if name not in _DISPATCHER_ADDS}


def job_description(job: Job) -> MarkJobParams | YieldJobRequest | Fault:
    """What `job` was asked to do: a `mark` job's `MarkJobParams`, or a `yield` job's `YieldJobRequest`, which has no `context`.

    It reads the job alone, whoever asked for it and however it stands. Of a
    job whose parameters are not its type's, it gives their first fault.
    """
    verb = job.metadata.type
    match verb:
        case "mark":
            return decoded_as(MarkJobParams, asked_for(job.params), _MARK.validate_python)
        case "yield":
            return decoded_as(YieldJobRequest, asked_for(job.params), _YIELD.validate_python)
        case _:
            assert_never(verb)
