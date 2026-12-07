"""The annotation builders, held to `protocol/specs/src/annotations/builder-cases.json`: the table every SDK's builders run.

`reconcile` has a table of its own (`test_reconcile.py`). Here are the two that
build: an annotation of a span (`cases`) and one of a resource as a whole
(`resources`), each compared as a commit carries it.
"""

import inspect
import re
from datetime import UTC, datetime, timedelta
from operator import methodcaller
from typing import Final

import pytest
from checkout import PROTOCOL
from json_values import JsonObject, objects
from pydantic import JsonValue, TypeAdapter, ValidationError

from xynolog import annotations, error_codes, errors, protocol_data
from xynolog.annotations import (
    SpanRefusal,
    SpanRefusedError,
    TextSpan,
    annotation_of_resource,
    annotation_of_span,
    reconcile,
    target_source,
)
from xynolog.identifiers import ResourceId
from xynolog.model import written
from xynolog.protocol_data import (
    AnnotationsBuilderCasesCasesItem,
    AnnotationsBuilderCasesGenerator,
    AnnotationsBuilderCasesPdfBuilt,
    AnnotationsBuilderCasesPdfRefused,
    AnnotationsBuilderCasesResourcesItem,
    AnnotationsBuilderCasesTextBuilt,
    AnnotationsBuilderCasesTextRefused,
)
from xynolog.types import AgentSoftware, AnchoredText, Annotation, AnnotationBodies, MarkCommitCommand, TextualBody

TABLE: Final = protocol_data.annotations_builder_cases(PROTOCOL)
BUILT: Final = [case for case in TABLE.cases if isinstance(case, AnnotationsBuilderCasesTextBuilt | AnnotationsBuilderCasesPdfBuilt)]
REFUSED: Final = [case for case in TABLE.cases if isinstance(case, AnnotationsBuilderCasesTextRefused | AnnotationsBuilderCasesPdfRefused)]
BODIES: TypeAdapter[AnnotationBodies] = TypeAdapter(AnnotationBodies)

BUILDERS: Final[dict[str, object]] = {
    "reconcile": reconcile,
    "annotationOfSpan": annotation_of_span,
    "annotationOfResource": annotation_of_resource,
}

INSTANT: Final = re.compile(r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z")


def as_python_spells(name: str) -> str:
    """`annotationOfSpan` → `annotation_of_span`."""
    return "".join(f"_{letter.lower()}" if letter.isupper() else letter for letter in name)


def span_of(stated: JsonObject) -> TextSpan | None:
    """The span a case states, made as untyped code makes one; nothing where `TextSpan` refuses to be made of it.

    One case states a fraction for an offset. Both type checkers refuse that
    (`tests/refusals`), and so does `TextSpan` when it is made: that refusal
    is the span type's, given before any builder is called, and it is the
    table's refusal of a span that is out of range.
    """
    try:
        made: TextSpan = methodcaller("__call__", **stated)(TextSpan)
    except ValidationError:
        return None
    return made


def stated_span(case: AnnotationsBuilderCasesCasesItem) -> JsonObject:
    """The span `case` states, as JSON."""
    match case:
        case AnnotationsBuilderCasesTextBuilt() | AnnotationsBuilderCasesPdfBuilt():
            span = case.span
            assert isinstance(span, dict), f"{case.why}: the span is no object"
            return span
        case AnnotationsBuilderCasesTextRefused() | AnnotationsBuilderCasesPdfRefused():
            return written(case.span)


def subject_of(case: AnnotationsBuilderCasesCasesItem) -> str | AnchoredText:
    """What `case` states a span of: a text, or a PDF's anchored text."""
    match case:
        case AnnotationsBuilderCasesTextBuilt() | AnnotationsBuilderCasesTextRefused():
            return case.text
        case AnnotationsBuilderCasesPdfBuilt() | AnnotationsBuilderCasesPdfRefused():
            return AnchoredText.model_validate(case.anchored)


def agent(generator: AnnotationsBuilderCasesGenerator) -> AgentSoftware:
    """The agent a case states as its generator."""
    return AgentSoftware.model_validate(written(generator))


def bodies(body: JsonValue | None) -> AnnotationBodies | None:
    """The body a case states, if it states one."""
    return None if body is None else BODIES.validate_python(body)


def build(case: AnnotationsBuilderCasesCasesItem) -> Annotation:
    span = span_of(stated_span(case))
    assert span is not None, case.why
    return annotation_of_span(
        subject_of(case),
        span,
        resource_id=ResourceId(case.resource_id),
        motivation=case.motivation,
        generator=agent(case.generator),
        body=bodies(case.body),
    )


def as_committed(annotation: Annotation) -> JsonObject:
    """An annotation as `job.commit` sends it: in a batch, which is written as its annotations were made."""
    batch = MarkCommitCommand(resource_id=target_source(annotation.target), annotations=[annotation])
    (sent,) = objects(written(batch)["annotations"], "the batch's annotations")
    return sent


def without_its_moment(sent: JsonObject) -> JsonObject:
    """What a case states of a built annotation: all but `created`, which is checked here to be the moment it was built."""
    created = sent["created"]
    assert isinstance(created, str)
    assert INSTANT.fullmatch(created), f"{created} is not an RFC 3339 date-time in UTC to the millisecond"
    assert abs(datetime.now(UTC) - datetime.fromisoformat(created)) < timedelta(minutes=1)
    return {name: value for name, value in sent.items() if name != "created"}


def test_the_table_has_its_cases_and_each_is_of_a_text_or_of_a_pdf_and_is_built_or_refused() -> None:
    assert len(TABLE.cases) >= 33
    assert len(TABLE.resources) >= 4
    # Each case is read as one of a text or of a PDF, built or refused: no other is read.
    assert len(BUILT) + len(REFUSED) == len(TABLE.cases)


def test_what_no_case_can_state_is_the_moment_an_annotation_was_built() -> None:
    assert (TABLE.unstated.cases, TABLE.unstated.resources) == (["created"], ["created"])


def test_there_is_a_builder_here_for_each_the_table_names_and_no_other() -> None:
    assert sorted(BUILDERS) == sorted(TABLE.builders)
    assert len(TABLE.builders) == 3
    for name, builder in BUILDERS.items():
        assert builder is getattr(annotations, as_python_spells(name))


def test_the_module_offers_its_readers_its_builders_and_the_types_the_builders_take_and_give() -> None:
    readers = protocol_data.annotations_reader_cases(PROTOCOL).readers
    functions = {name for name in annotations.__all__ if inspect.isfunction(getattr(annotations, name))}
    assert functions == {as_python_spells(name) for name in [*readers, *TABLE.builders]}
    assert set(annotations.__all__) - functions == {
        "AnchorMethod",
        "MatchQuality",
        "QuotedText",
        "ReconciledSpan",
        "SpanRefusal",
        "SpanRefusedError",
        "TextSpan",
    }


@pytest.mark.parametrize("case", BUILT, ids=lambda case: case.why)
def test_an_annotation_of_a_span_is_built_as_the_table_says(
    case: AnnotationsBuilderCasesTextBuilt | AnnotationsBuilderCasesPdfBuilt,
) -> None:
    assert without_its_moment(as_committed(build(case))) == case.annotation, case.why


@pytest.mark.parametrize("case", REFUSED, ids=lambda case: case.why)
def test_a_span_that_is_not_the_text_s_is_refused_by_the_name_the_table_gives(
    case: AnnotationsBuilderCasesTextRefused | AnnotationsBuilderCasesPdfRefused,
) -> None:
    refusal: SpanRefusal = "span-out-of-range"
    if span_of(written(case.span)) is not None:
        with pytest.raises(SpanRefusedError) as refused:
            build(case)
        refusal = refused.value.code
    assert refusal == case.refused, case.why


def test_the_refusals_the_table_states_are_the_vocabulary_of_the_error_codes_and_no_other() -> None:
    # `protocol/specs/src/errors/codes.json` names the refusals, and `xynolog.error_codes` is generated from it.
    assert sorted({case.refused for case in REFUSED}) == sorted(error_codes.SPAN_REFUSALS)
    # What the builders' module offers is that vocabulary and its failure, and no copy of either.
    assert annotations.SpanRefusal is error_codes.SpanRefusal
    assert annotations.SpanRefusedError is errors.SpanRefusedError


@pytest.mark.parametrize("case", TABLE.resources, ids=lambda case: case.why)
def test_an_annotation_of_a_resource_is_built_as_the_table_says(case: AnnotationsBuilderCasesResourcesItem) -> None:
    generator = None if case.generator is None else agent(case.generator)
    built = annotation_of_resource(ResourceId(case.resource_id), motivation=case.motivation, generator=generator, body=bodies(case.body))
    assert without_its_moment(as_committed(built)) == case.annotation, case.why


def test_an_option_given_as_none_is_an_option_not_given_in_what_is_written_and_in_the_id() -> None:
    def commented(body: TextualBody) -> JsonObject:
        built = annotation_of_span(
            "Ada Lovelace wrote the first algorithm.",
            TextSpan(start=0, end=12, exact="Ada Lovelace", prefix=None, suffix=None),
            resource_id=ResourceId("res-1"),
            motivation="commenting",
            generator=agent(TABLE.cases[0].generator),
            body=body,
        )
        return without_its_moment(as_committed(built))

    said: JsonValue = {"type": "TextualBody", "value": "an author"}
    with_nothing = commented(TextualBody(type="TextualBody", value="an author", purpose=None, format=None))
    assert with_nothing["body"] == said
    assert with_nothing == commented(TextualBody(type="TextualBody", value="an author"))
