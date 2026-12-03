"""A text of the services' tables takes each of its placeholders by name, and no other."""

from xynolog.service_texts import archivist_messages_refusals_unassigned_job as unassigned_job


def a_placeholder_left_out() -> None:
    unassigned_job(channel="c", job_id="j")  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]


def a_placeholder_the_text_has_not() -> None:
    unassigned_job(channel="c", job_id="j", resource_id="r", holder="h")  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]


def a_placeholder_given_by_place() -> None:
    unassigned_job("c", "j", "r")  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]
