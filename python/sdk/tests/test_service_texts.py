"""A text of the services' tables, filled by its function: each placeholder is the keyword of its name, and a number is
written in the digits its table states."""

from xynolog.service_texts import (
    archivist_layout_event_file_name,
    archivist_layout_event_stream_path,
    archivist_messages_refusals_unassigned_job,
    gateway_messages_messages_not_found,
)


def test_a_refusal_is_its_text_with_each_placeholder_filled() -> None:
    assert (
        archivist_messages_refusals_unassigned_job(channel="mark:commit", job_id="job-1", resource_id="res-1")
        == "mark:commit refused: cites job job-1, but the log of res-1 holds no assignment of it, and the job did not make it"
    )


def test_a_text_with_no_placeholder_is_its_text() -> None:
    assert gateway_messages_messages_not_found() == "Not found"


def test_a_path_is_filled_and_an_event_files_number_is_written_in_its_digits() -> None:
    assert archivist_layout_event_stream_path(shard="2b/bb", resource_id="res-1") == ".xynolog/events/2b/bb/res-1"
    assert archivist_layout_event_file_name(number=7) == "events-000007.jsonl"
    assert archivist_layout_event_file_name(number=1234567) == "events-1234567.jsonl"
