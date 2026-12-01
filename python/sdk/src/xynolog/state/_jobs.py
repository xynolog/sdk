"""What the units that follow a job say of how it ended."""

from xynolog.errors import BusRequestError, JobError, TransportError

__all__ = ["cancelled"]


def cancelled(error: JobError | BusRequestError | TransportError) -> bool:
    """Whether a job ended because it was cancelled: its commits stand, and its display stays to say so."""
    return isinstance(error, JobError) and error.code == "job.cancelled"
