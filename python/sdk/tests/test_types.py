"""The protocol's shapes, as generated: typed by the kinds of id, named two ways, immutable."""

import inspect

import pytest
from json_values import JsonObject
from pydantic import ValidationError

import xynolog.types
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.model import json_text, written
from xynolog.types import AnchorRect, Annotation, MarkDeleteCommand, ResourceDescriptor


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
            {"mediaType": "text/plain", "created": "2026-10-06T05:04:06.111Z", "modified": "2026-10-06T05:04:06.123456789+02:00"}
        ],
        "license": "https://example.org",
        "isPartOf": ["HTTPS://Example.org/a b"],
        "dateCreated": "2026-10-06T05:04:06+00:00",
    }
    assert ResourceDescriptor.model_validate(described).model_dump(mode="json", exclude_unset=True) == described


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
