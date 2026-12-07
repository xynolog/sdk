"""The rules read from the media types a knowledge base admits, as every SDK reads them (`protocol/specs/src/media-types/cases.json`)."""

from typing import Final, get_args

import pytest
from checkout import PROTOCOL

from xynolog import protocol_data
from xynolog.media_types import (
    base_media_type,
    capabilities_of,
    clone_format,
    derives_text_of,
    storage_file_name,
    storage_uri,
    text_source_of,
    yields_geometry_of,
)
from xynolog.media_types_table import MEDIA_TYPES, TextSource
from xynolog.protocol_data import MediaTypesCasesCloneFormatItem, MediaTypesCasesStorageFileNameItem, MediaTypesCasesTextSourceItem

TABLE: Final = protocol_data.media_types_cases(PROTOCOL)


@pytest.mark.parametrize("row", TABLE.clone_format, ids=lambda row: row.why)
def test_a_clone_takes_the_format_the_table_says(row: MediaTypesCasesCloneFormatItem) -> None:
    assert clone_format(row.source).media_type == row.format


@pytest.mark.parametrize("row", TABLE.storage_file_name, ids=lambda row: row.why)
def test_content_is_stored_under_the_name_the_table_says(row: MediaTypesCasesStorageFileNameItem) -> None:
    kind = capabilities_of(row.format)
    assert kind is not None
    assert storage_file_name(row.name, kind) == row.file_name
    assert storage_uri(row.name, kind) == f"file://{row.file_name}"


@pytest.mark.parametrize("row", TABLE.text_source, ids=lambda row: row.why)
def test_where_a_types_text_comes_from_and_what_follows_from_it_are_what_the_table_says(row: MediaTypesCasesTextSourceItem) -> None:
    # A member this does not read would be a rule this SDK is not held to.
    assert row.model_fields_set == {"why", "format", "text_source", "yields_geometry", "derives_text"}
    assert text_source_of(row.format) == row.text_source
    assert yields_geometry_of(row.format) is row.yields_geometry
    assert derives_text_of(row.format) is row.derives_text


def test_the_table_was_read() -> None:
    assert len(TABLE.clone_format) >= 7
    assert len(TABLE.storage_file_name) >= 7
    # What the cases of where a text comes from must tell apart: each of the registry's words for it, each answer
    # for a type the registry lacks, and a format from its parameters and its case.
    sources = [(row.format, row.text_source) for row in TABLE.text_source]
    assert {source for _, source in sources} == set(get_args(TextSource.__value__))
    assert {source for media_type, source in sources if capabilities_of(media_type) is None} == {"decode", "none"}
    assert any(media_type != base_media_type(media_type) for media_type, _ in sources)


def test_a_type_the_registry_has_answers_where_its_text_comes_from_as_its_row_says() -> None:
    assert [text_source_of(row.media_type) for row in MEDIA_TYPES] == [row.text_source for row in MEDIA_TYPES]


def test_some_types_can_be_generated_and_some_cannot() -> None:
    # The rows above tell the column from one that is all one answer.
    assert {row.generatable for row in MEDIA_TYPES} == {True, False}


def test_a_format_is_read_without_its_parameters_and_in_lower_case() -> None:
    assert base_media_type("Text/HTML; charset=iso-8859-1") == "text/html"
    assert capabilities_of("application/x-unheard-of") is None
