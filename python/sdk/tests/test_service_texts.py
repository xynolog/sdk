"""A text of the services' tables, filled by its function: each placeholder is the keyword of its name, and a number is
written in the digits its table states. Every function, each placeholder given its own name, answers the text of its
table as the SDK reads it."""

from json_values import text
from pydantic import JsonValue, TypeAdapter
from service_text_rows import NUMBERED, ROWS

from xynolog.service_tables import SERVICE_TABLES
from xynolog.service_texts import (
    archivist_layout_event_file_name,
    archivist_layout_streams_resource_path,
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
    assert archivist_layout_streams_resource_path(shard="2b/bb", resource_id="res-1") == ".xynolog/events/2b/bb/res-1"
    assert archivist_layout_event_file_name(number=7) == "events-000007.jsonl"
    assert archivist_layout_event_file_name(number=1234567) == "events-1234567.jsonl"


_JSON = TypeAdapter[JsonValue](JsonValue)


def text_at(table: str, place: tuple[str, ...]) -> str:
    """The text at `place` in `table`, as the SDK reads the table."""
    value = _JSON.validate_python(SERVICE_TABLES[table].model_dump(mode="json", by_alias=True, exclude_unset=True))
    for step in place:
        if isinstance(value, list):
            value = value[int(step)]
        else:
            assert isinstance(value, dict), f"{table} holds no member {step} at {place}"
            value = value[step]
    return text(value, f"{table} at {place}")


def test_every_text_given_its_placeholders_names_is_its_tables_text() -> None:
    for row in ROWS:
        assert row.filled == text_at(row.table, row.place), row.function
    for numbered in NUMBERED:
        assert numbered.filled == text_at(numbered.table, numbered.place).replace("{number}", numbered.number), numbered.function
