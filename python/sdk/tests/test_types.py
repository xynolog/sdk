"""The protocol's shapes, as generated: typed by the kinds of id, named two ways, immutable."""

import inspect

import pytest
from json_values import JsonObject
from kb import RESOURCE, job_held
from pydantic import TypeAdapter, ValidationError

import xynolog.types
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.job_description import job_description
from xynolog.model import json_text, written
from xynolog.types import (
    AnchoredTextJobDone,
    AnchoredTextJobParams,
    AnchorRect,
    Annotation,
    Fault,
    GenerationJobRequest,
    HighlightingJobParams,
    Job,
    JobDeclined,
    JobResult,
    JobType,
    MarkDeleteCommand,
    MarkJobDone,
    ResourceDescriptor,
    YieldJobDone,
)


def test_a_model_is_built_by_python_names_and_written_by_the_wires() -> None:
    command = MarkDeleteCommand(annotation_id=AnnotationId("a-1"), resource_id=ResourceId("res-1"))
    assert command.model_dump(mode="json", exclude_unset=True) == {"annotationId": "a-1", "resourceId": "res-1"}
    assert MarkDeleteCommand.model_validate_json(b'{"annotationId":"a-1","resourceId":"res-1"}') == command
    assert type(command.annotation_id) is AnnotationId


def test_a_model_is_immutable() -> None:
    command = MarkDeleteCommand(annotation_id=AnnotationId("a-1"))
    with pytest.raises(ValidationError):
        # The plain assignment is refused by both checkers before it can run.
        command.__setattr__("annotation_id", AnnotationId("a-2"))


def test_decoding_refuses_an_id_its_kind_refuses() -> None:
    with pytest.raises(ValidationError):
        MarkDeleteCommand.model_validate_json(b'{"annotationId":"a b"}')


def test_an_annotation_survives_the_round_trip() -> None:
    wire = (
        b'{"@context":"http://www.w3.org/ns/anno.jsonld","type":"Annotation","id":"ann-1","motivation":"linking",'
        b'"target":{"source":"res-1","selector":[{"type":"TextQuoteSelector","exact":"Achilles"}]},'
        b'"body":[{"type":"TextualBody","value":"Person","purpose":"tagging"},{"type":"SpecificResource","source":"res-2","purpose":"linking"}],'
        b'"created":"2026-01-01T00:00:00Z"}'
    )
    annotation = Annotation.model_validate_json(wire)
    assert type(annotation.id) is AnnotationId
    assert Annotation.model_validate_json(annotation.model_dump_json(exclude_unset=True)) == annotation


def test_what_a_model_reads_it_writes_back_as_it_came() -> None:
    # A client hands on what it was sent. Text the spec gives a format (a
    # time, a URI) stays the text it was: a parsed time or URL is written back
    # in another spelling than it was read in.
    described: JsonObject = {
        "@context": "https://schema.org/",
        "@id": "res-1",
        "name": "Described",
        "representations": [
            {
                "mediaType": "text/plain",
                "checksum": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08",
                "created": "2026-10-06T05:04:06.111Z",
                "modified": "2026-10-06T05:04:06.123456789+02:00",
            }
        ],
        "license": "https://example.org",
        "isPartOf": ["HTTPS://Example.org/a b"],
        "dateCreated": "2026-10-06T05:04:06+00:00",
    }
    assert ResourceDescriptor.model_validate(described).model_dump(mode="json", exclude_unset=True) == described


def test_a_job_s_result_is_one_of_four_told_apart_by_what_each_alone_carries() -> None:
    result = TypeAdapter[JobResult](JobResult)
    counts = result.validate_python({"found": 7, "byCategory": {"Issue": 3, "Rule": 4}, "underReportedPieces": 1})
    assert counts == MarkJobDone(found=7, by_category={"Issue": 3, "Rule": 4}, under_reported_pieces=1)
    assert type(result.validate_python({"truncated": False, "citations": 2, "citationsDropped": 1})) is YieldJobDone
    assert type(result.validate_python({"anchoredText": "added"})) is AnchoredTextJobDone
    assert type(result.validate_python({"declined": True, "reason": "empty"})) is JobDeclined
    # Two of them at once, one with a member of none, one that lacks what it must carry, and nothing at all are no result.
    refused: list[JsonObject] = [
        {"found": 2, "truncated": False, "citations": 0, "citationsDropped": 0},
        {"found": 2, "declined": True, "reason": "empty"},
        {"found": 2, "of": "highlights"},
        {"truncated": False},
        {},
    ]
    for one in refused:
        with pytest.raises(ValidationError):
            result.validate_python(one)


@pytest.mark.parametrize("status", ["pending", "running", "complete", "failed", "cancelled"])
def test_what_a_job_was_asked_to_do_is_read_from_it_by_its_type_however_it_stands(status: str) -> None:
    def asked_of(of: JobType, params: JsonObject) -> object:
        # The resource, and the annotation a resource is generated for, are what the dispatcher says beside what was asked.
        told: JsonObject = {"resourceId": RESOURCE, "annotationId": "ann-7", **params}
        return job_description(TypeAdapter[Job](Job).validate_python(job_held(status, of, params=told)))

    assert asked_of("mark", {"motivation": "highlighting", "density": 5}) == HighlightingJobParams(motivation="highlighting", density=5)
    made_from: JsonObject = {"yields": "resource", "title": "A summary", "storageUri": "file://summary.md"}
    assert asked_of("yield", made_from) == GenerationJobRequest(yields="resource", title="A summary", storage_uri="file://summary.md")
    read_from: JsonObject = {"yields": "anchored-text", "mediaType": "application/pdf"}
    assert asked_of("yield", read_from) == AnchoredTextJobParams(yields="anchored-text", media_type="application/pdf")
    # Params that are not its type's are described by their first fault.
    assert asked_of("mark", {"motivation": "highlighting", "density": "many"}) == Fault(member="density", reason="malformed")
    assert asked_of("yield", {"yields": "resource", "title": "A summary"}) == Fault(member="storageUri", reason="lacks")


def test_a_whole_number_is_written_as_its_digits_whatever_python_type_holds_it() -> None:
    # pydantic reads a `number` member's `0` into a float: it is written back `0`, never `0.0`, and a fraction stays one.
    text = '{"x":0,"y":700.25,"width":72,"height":12,"top":-3,"right":72.5,"bottom":12,"left":0}'
    assert json_text(written(AnchorRect.model_validate_json(text))) == text
    assert json_text(written(AnchorRect.model_validate_json(text.replace(":72,", ":72.0,")))) == text


def test_no_shape_is_typed_by_something_that_rewrites_what_it_reads() -> None:
    source = inspect.getsource(xynolog.types)
    imported = {
        name.strip()
        for line in source.splitlines()
        if line.startswith("from pydantic import ")
        for name in line.split("import ")[1].split(",")
    }
    assert imported == {"JsonValue", "Field"}
