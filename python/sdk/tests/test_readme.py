"""The README's programs: each Python block it shows is a file of `tests/readme`, word for word, and each is run here.

Both type checkers check those files with the rest of the package. What needs
a gateway runs against this package's scripted one, on this machine; what
takes a client runs over `xynolog.testing`'s doubles.
"""

import asyncio
import importlib
import re
from collections.abc import Callable, Mapping
from pathlib import Path
from urllib.parse import parse_qs

import pytest
import xynolog_protocol_data
from aio import hurried, run, soon, turns, until
from checkout import PACKAGE, PROTOCOL, ROOT
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from gateway_server import GatewayServer
from issuer import ALICE, ME, PENDING, SECRET, TOKEN, agent_named, issuer_of, minted, says, trusting
from json_values import JsonObject, objects
from kb import HOLDER, answer, asked_for, job_held, knowing_content, recorded, silent
from pydantic import JsonValue
from readme import (
    a_first_program,
    a_person,
    a_worker,
    an_agent,
    building_annotations,
    content,
    conversations,
    live_queries,
    several_knowledge_bases,
    state_units,
    testing,
    the_bus,
    the_client,
)
from tokens import token
from xynolog_protocol_data import AnnotationsIdCasesDerived

from xynolog.annotations import QuotedText, target_selector
from xynolog.bus import reply_channels_for
from xynolog.claims import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS
from xynolog.http import HttpTransport
from xynolog.identifiers import AnnotationId, ConversationId, KbDid, ResourceId, RunId, TurnId
from xynolog.identity import agent_did
from xynolog.operations import JOB_CLAIM
from xynolog.registry import save_knowledge_bases, store_session
from xynolog.sign_in_store import FILE_NAME, SignInStore, state_dir, this_system
from xynolog.state import BeckonStateUnit
from xynolog.storage import MemoryStorage
from xynolog.testing import InMemoryContent, PutBinary, PutGivenText, PutMessage, ScriptedSessions, create_test_client
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.transport import Frame
from xynolog.types import (
    AccessToken,
    AnchoredText,
    FragmentSelector,
    HttpEndpoint,
    Instrument,
    KnowledgeBase,
    PdfTextItem,
    ResourceRepresentation,
    StoredSession,
    UserResponse,
)
from xynolog.watched import Variable

README = (PACKAGE / "README.md").read_text(encoding="utf-8")
SKILL = (ROOT / "skills/xynolog-worker/SKILL.md").read_text(encoding="utf-8")
PROGRAMS = {
    path.stem: path.read_text(encoding="utf-8") for path in sorted((PACKAGE / "tests/readme").glob("*.py")) if path.stem != "__init__"
}
RESOURCE, ANNOTATION = ResourceId("res-1"), AnnotationId("ann-1")
DESCRIBED: JsonObject = {
    "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []},
    "lastSequence": 1,
}
STATUS: JsonObject = {
    "status": "ok",
    "version": "0.0.0",
    "features": {"semanticContent": "on", "collaboration": "on"},
    "message": "serving",
}


def announced(job_id: str, job: JsonObject) -> JsonObject:
    """The dispatcher's word that the job `job_id` stands as `job`."""
    return {"jobId": job_id, "job": job}


def python_blocks(markdown: str) -> list[str]:
    """The fenced Python blocks of a Markdown document, in order."""
    return re.findall(r"^```python\n(.*?)^```$", markdown, re.DOTALL | re.MULTILINE)


def printing(capsys: pytest.CaptureFixture[str]) -> Callable[[], list[str]]:
    """What has been printed, every line of it: each call takes in what was printed since the one before."""
    lines: list[str] = []

    def printed() -> list[str]:
        lines.extend(capsys.readouterr().out.splitlines())
        return lines

    return printed


def test_every_python_block_of_the_readme_is_a_program_here_word_for_word_and_every_program_is_shown() -> None:
    shown = python_blocks(README)
    assert len(PROGRAMS) >= 10
    for block in shown:
        assert block in PROGRAMS.values(), f"a Python block of the README is not a program that is checked and run:\n{block}"
    for name, program in PROGRAMS.items():
        assert shown.count(program) == 1, f"tests/readme/{name}.py is not shown in the README, once, as it is"


def test_every_python_block_of_the_worker_skill_is_a_program_here_word_for_word() -> None:
    # The skill shows a worker in Python. What it shows is a program that is checked and run here.
    shown = python_blocks(SKILL)
    assert shown, "the xynolog-worker skill shows no Python block"
    for block in shown:
        assert block in PROGRAMS.values(), f"a Python block of the xynolog-worker skill is not a program that is checked and run:\n{block}"


def test_every_program_is_run_by_a_test_named_for_it() -> None:
    tests = [name for name in globals() if name.startswith("test_")]
    for name in PROGRAMS:
        assert any(test.startswith(f"test_{name}_") for test in tests), f"nothing here runs tests/readme/{name}.py"


def test_the_kinds_of_id_says_what_its_comments_say(capsys: pytest.CaptureFixture[str]) -> None:
    # A script: importing it runs it. Run again, whatever first imported it.
    importlib.reload(importlib.import_module("readme.the_kinds_of_id"))
    refusal, written = capsys.readouterr().out.splitlines()[-2:]
    assert refusal == "'https://kb.example/resources/x' is not a ResourceId: it does not match ^[A-Za-z0-9_-]{1,128}$"
    assert written == "{'annotationId': 'a-1', 'resourceId': '5bcd259ab1464cf68a556bbad21f513f'}"
    # What it prints is what it says it prints.
    program = PROGRAMS["the_kinds_of_id"]
    assert f"print(refused)  # {refusal}\n" in program
    assert f"\n# {written}\n" in program


def test_the_bus_reads_a_resource_then_its_frames_and_says_the_code_of_a_request_that_fails(capsys: pytest.CaptureFixture[str]) -> None:
    printed = printing(capsys)

    async def scenario() -> None:
        async with GatewayServer() as gateway:

            def answering(emit: JsonObject) -> None:
                if emit["payload"] == {"resourceId": "res-1"}:
                    gateway.send(
                        None,
                        {"channel": "browse:resource-result", "payload": {"response": DESCRIBED}, "correlationId": emit["correlationId"]},
                    )
                else:
                    refused: JsonObject = {"code": "not-found", "message": "no such resource"}
                    gateway.send(None, {"channel": "browse:resource-failed", "payload": refused, "correlationId": emit["correlationId"]})

            gateway.on_emit = answering
            reading = asyncio.ensure_future(the_bus.read(gateway.origin, "a-token", RESOURCE))
            # Its scope is on the stream: a second subscription, the first with a scope.
            await soon(gateway.streams(2))
            assert gateway.of("POST", "/bus/subscribe")[0].headers["authorization"] == "Bearer a-token"
            gateway.send("p-res-1-1", {"channel": "mark:added", "payload": recorded("mark:added", "res-1"), "scope": "res-1"})
            await until(lambda: "res-1 mark:added" in printed())
            # It reads frames for as long as it is left to.
            assert not reading.done()
            reading.cancel()
            await asyncio.gather(reading, return_exceptions=True)

            await soon(the_bus.read(gateway.origin, "a-token", ResourceId("res-2")))

    run(scenario())
    assert printed() == ["A resource", "res-1 mark:added", "bus.not-found"]


def test_content_stores_a_page_reads_it_back_and_asks_the_gateway_who_it_is(capsys: pytest.CaptureFixture[str]) -> None:
    page = b"# A page\n\nWith a line of text.\n"

    async def scenario() -> ResourceId:
        async with (
            GatewayServer() as gateway,
            HttpTransport(gateway.origin, token=Variable[str | None]("a-token"), channels=(), timing=TransportTiming()) as transport,
        ):
            # The scripted gateway names an upload and keeps nothing of it: what a read of it gives is said here.
            gateway.stored["res-uploaded-1"] = ("text/markdown", page)
            gateway.answers[ME] = ALICE
            gateway.answers["/api/health"] = {
                "status": "ok",
                "message": "serving",
                "version": "0.0.0",
                "timestamp": "2026-10-06T00:00:00.000Z",
            }
            created = await soon(content.store(transport, page))
            (uploaded,) = gateway.of("POST", "/resources")
            assert uploaded.form()["file"][0] == page
            return created

    assert run(scenario()) == "res-uploaded-1"
    started, *progress, finished, piece, me = capsys.readouterr().out.splitlines()
    assert progress
    sent, _, total = progress[-1].partition(" of ")
    assert sent == total
    assert (started, finished) == (f"sending {total}", "made res-uploaded-1")
    assert (piece, me) == (str(len(page)), "did:web:example.org:users:alice ok")


def test_a_first_program_ingests_a_paper_has_it_annotated_gathers_its_context_and_generates_a_summary() -> None:
    paper = b"%PDF-1.7 the paper"
    gathered: JsonObject = {
        "focus": {
            "kind": "resource",
            "resource": {
                "@context": "https://schema.org",
                "@id": "test-content-1",
                "name": "Attention Is All You Need",
                "representations": [
                    {
                        "mediaType": "application/pdf",
                        "checksum": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08",
                        "rel": "display",
                    }
                ],
            },
        },
        "graph": {"nodes": [], "edges": []},
        "metadata": {},
    }

    async def scenario() -> None:
        # The test answers each request itself, so it says when each step is allowed to end.
        made = create_test_client(timing=ClientTiming(), transport=silent())

        async def asked(operation: str, count: int) -> Frame:
            await until(lambda: len(asked_for(made.transport, operation)) == count)
            return asked_for(made.transport, operation)[-1]

        async with made.client as client:
            summarizing = asyncio.ensure_future(a_first_program.summarize(client, paper))

            linking = await asked("job:create", 1)
            answer(made.transport, linking, job_held("pending", revision=1))
            # Nothing is gathered until the model has finished marking.
            await turns()
            assert asked_for(made.transport, "gather:resource-requested") == []
            linked = job_held("complete", result={"found": 3}, made={"annotations": 3})
            made.transport.deliver(Frame(channel="job:announce", payload=announced("job-1", linked)))

            gather = await asked("gather:resource-requested", 1)
            answer(made.transport, gather, gathered)

            generation = await asked("job:create", 2)
            answer(made.transport, generation, job_held("pending", "yield", job_id="job-2", revision=1))
            generated = job_held(
                "complete",
                "yield",
                job_id="job-2",
                result={"truncated": False, "citations": 0, "citationsDropped": 0},
                made={"resourceId": "res-summary", "resourceName": "A summary"},
            )
            made.transport.deliver(Frame(channel="job:announce", payload=announced("job-2", generated)))
            assert await soon(summarizing) == ResourceId("res-summary")

        # The paper was uploaded as it was given, under the name and the place the program states.
        [uploaded] = [call for call in made.content.calls if isinstance(call, PutBinary)]
        assert (uploaded.data, uploaded.request.format) == (paper, "application/pdf")
        assert uploaded.request.storage_uri == "file://papers/attention-is-all-you-need.pdf"
        # It asked for concepts to be linked in that paper, gathered around it, and asked for a summary of what it gathered.
        assert linking.payload["job"] == {
            "jobType": "mark",
            "resourceId": "test-content-1",
            "params": {"motivation": "linking", "entityTypes": ["Concept"]},
        }
        assert gather.payload["resourceId"] == "test-content-1"
        (asked_to_make,) = objects([generation.payload["job"]], "the job asked for")
        assert asked_to_make["jobType"] == "yield"
        (params,) = objects([asked_to_make["params"]], "its params")
        assert (params["title"], params["task"]) == ("Attention Is All You Need: a summary", "summary")
        assert params["storageUri"] == "file://generated/attention-summary.md"
        assert params["context"] == gathered
        await made.transport.close()

    run(scenario())


def test_the_client_annotates_over_the_doubles_and_over_http(capsys: pytest.CaptureFixture[str]) -> None:
    waiting = job_held("pending", revision=1)
    went = [
        announced("job-1", job_held("running")),
        announced("job-1", job_held("running", revision=3, progress={"percentage": 50})),
        announced("job-1", job_held("complete", revision=4, result={"found": 3}, made={"annotations": 2})),
    ]

    async def over_the_doubles() -> None:
        made = create_test_client(timing=ClientTiming())
        made.transport.queue_reply("browse:resource-requested", [DESCRIBED])
        made.transport.queue_reply("job:create", [waiting])
        made.content.seed(RESOURCE, ResourceRepresentation(data=b"some text", content_type="text/plain"))
        async with made.client as client:
            annotating = asyncio.ensure_future(the_client.annotate(client, RESOURCE, ANNOTATION))
            await until(lambda: any(asked.channel == "job:create" for asked in made.transport.request_log))
            for stands in went:
                made.transport.deliver(Frame(channel="job:announce", payload=stands))
            clicked = client.bus.frames_on("browse:click")
            await soon(annotating)
            assert (await soon(anext(clicked))).payload == {"annotationId": "ann-1"}
        assert [frame.channel for frame in made.transport.emitted] == ["browse:resource-requested", "job:create", "beckon:focus"]
        await made.transport.close()

    async def over_http() -> None:
        async with GatewayServer() as gateway:
            gateway.stored["res-1"] = ("text/plain", b"some text")

            def answering(emit: JsonObject) -> None:
                if emit["channel"] == "browse:resource-requested":
                    gateway.send(
                        None,
                        {"channel": "browse:resource-result", "payload": {"response": DESCRIBED}, "correlationId": emit["correlationId"]},
                    )
                elif emit["channel"] == "job:create":
                    gateway.send(
                        None,
                        {"channel": "job:created", "payload": {"response": waiting}, "correlationId": emit["correlationId"]},
                    )
                    for stands in went:
                        gateway.send(None, {"channel": "job:announce", "payload": stands})

            gateway.on_emit = answering
            await soon(the_client.over_http(gateway.origin, "a-token", RESOURCE, ANNOTATION))
            assert [emit["channel"] for emit in gateway.emits] == ["browse:resource-requested", "job:create", "beckon:focus"]

    run(over_the_doubles())
    doubled = capsys.readouterr().out.splitlines()
    run(over_http())
    # The same six things said, whichever transport the client is over.
    assert capsys.readouterr().out.splitlines() == doubled
    assert doubled == ["A resource 9", "waiting: job-1", f"taken by {HOLDER}", "under way: 50.0", "made: annotations=2", "1"]


def test_conversations_puts_a_question_and_records_what_the_model_is_given_before_its_answer_ends_the_run() -> None:
    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        made.transport.queue_reply("conversation:start-run", [None])
        here = ConversationId("c-1")
        async with made.client as client:
            asked = await soon(conversations.ask(client, here, b"Where does the river begin?"))
            assert asked == TurnId("t-1")
            await soon(conversations.answer(client, here, asked, b"In the hills."))
        first, given, answered = made.content.calls
        assert isinstance(first, PutMessage)
        assert (first.conversation_id, first.turn_id, first.data) == (here, asked, b"Where does the river begin?")
        assert (first.request.prior_turn_id, first.request.run_id, first.request.instrument) == (None, None, None)
        assert isinstance(given, PutGivenText)
        assert (given.request.made_as, given.data) == ("instructions", b"Answer in one sentence.")
        # The run says which turn it answers, from which turn on it was shown, and the text it was given.
        (started,) = asked_for(made.transport, "conversation:start-run")
        assert started.payload == {
            "conversationId": "c-1",
            "runId": "run-1",
            "answersTurnId": "t-1",
            "shownFromTurnId": "t-1",
            "givenResourceIds": ["test-content-2"],
            "instrument": [{"name": "gemma3:27b", "provider": "ollama"}],
        }
        assert isinstance(answered, PutMessage)
        assert (answered.conversation_id, answered.turn_id, answered.data) == (here, TurnId("t-2"), b"In the hills.")
        assert (answered.request.prior_turn_id, answered.request.run_id) == (asked, RunId("run-1"))
        assert answered.request.instrument == [Instrument(name="gemma3:27b", provider="ollama")]
        await made.transport.close()

    run(scenario())


def test_live_queries_shows_each_state_of_a_watched_query_until_its_client_closes(capsys: pytest.CaptureFixture[str]) -> None:
    async def watched(content: InMemoryContent) -> list[str]:
        printed = printing(capsys)
        made = create_test_client(timing=ClientTiming(), content=content)
        async with made.client as client:
            watching = asyncio.ensure_future(live_queries.watch(client, RESOURCE))
            # The query's read has been answered, and its answer shown.
            await until(lambda: len(content.calls) >= 1 and len(printed()) == 2)
            assert made.transport.holds(RESOURCE) == 1
            assert not watching.done()
        # Its client closed: the states ended, and so did the watching.
        await soon(watching)
        assert made.transport.scopes == []
        await made.transport.close()
        return printed()

    assert run(watched(knowing_content())) == ["asking", "1 annotations"]

    # Nothing is stored for the resource: its annotations are not found.
    # A failure is a state: the watcher lived through it, to the client's end.
    assert run(watched(InMemoryContent())) == ["asking", "failed: not-found"]


def test_state_units_shows_what_is_hovered_as_it_changes_until_the_unit_is_disposed(capsys: pytest.CaptureFixture[str]) -> None:
    printed = printing(capsys)

    async def watched() -> None:
        made = create_test_client(timing=ClientTiming())
        async with made.client as client:
            beckon = BeckonStateUnit(client, RESOURCE)
            watching = asyncio.ensure_future(state_units.show_hover(beckon))
            # Each change is shown before the next is made: a watcher is given the latest state, not each it missed.
            await until(lambda: printed() == ["nothing hovered"])
            client.beckon.hover(ANNOTATION)
            await until(lambda: printed()[-1] == "hovering ann-1")
            client.beckon.hover(None)
            await until(lambda: len(printed()) == 3)
            assert not watching.done()
            beckon.dispose()
            # Its states ended, and so did the watching.
            await soon(watching)
        await made.transport.close()

    run(watched())
    assert printed() == ["nothing hovered", "hovering ann-1", "nothing hovered"]


def test_an_agent_opens_its_stream_as_its_account_with_the_token_its_issuer_granted(capsys: pytest.CaptureFixture[str]) -> None:
    async def scenario() -> None:
        async with GatewayServer() as gateway:
            trusting(gateway)
            issued = token(3600, 1)
            gateway.answers[TOKEN] = {"access_token": issued}
            gateway.answers[ME] = agent_named("xynolog-smelter")
            await soon(an_agent.work(gateway.origin, issuer_of(gateway), SECRET))
            # The issuer's token is its bearer: the gateway is asked who it is with it, and its stream is opened with it.
            (named,) = gateway.of("GET", ME)
            (subscribed,) = gateway.of("POST", "/bus/subscribe")
            assert named.headers["authorization"] == subscribed.headers["authorization"] == f"Bearer {issued}"
            assert subscribed.json()["global"] == list(reply_channels_for(JOB_CLAIM))

    run(scenario())
    # It says who it works as, as the gateway named it, and then that its stream is open.
    assert capsys.readouterr().out.splitlines() == [f"working as {agent_did('example.org', 'xynolog-smelter')}", "open"]


def test_a_worker_claims_as_its_agent_commits_a_highlight_it_built_says_how_each_job_ended_and_claims_again(
    capsys: pytest.CaptureFixture[str],
) -> None:
    printed = printing(capsys)
    # The resource's first line is the span of the first case of the id table: the id it states is the highlight's.
    stated = xynolog_protocol_data.annotations_id_cases(PROTOCOL).cases[0]
    assert isinstance(stated, AnnotationsIdCasesDerived)
    assert (stated.resource_id, stated.motivation, stated.anchor) == ("res-1", "highlighting", "0:12:Ada Lovelace")
    assert "body" not in stated.model_fields_set
    page = "Ada Lovelace\nwrote the first algorithm.\n"
    did = agent_did("example.org", "my-worker")

    def handing_out(job_id: str, resource_id: str) -> tuple[str, JsonObject]:
        """The dispatcher's answer to a claim that is handed the job of highlighting a resource."""
        job = job_held("running", job_id=job_id, params={"resourceId": resource_id, "motivation": "highlighting"})
        return "job:claimed", {"response": {"job": job}}

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            trusting(gateway)
            issued = token(3600, 1)
            gateway.answers[TOKEN] = {"access_token": issued}
            # Who the gateway says the bearer of the issuer's token is: the worker's account.
            gateway.answers[ME] = agent_named("my-worker")
            gateway.stored["res-1"] = ("text/plain", page.encode())
            # The dispatcher: the client's list of its workers is answered, and each end is taken. The first claim is handed a job,
            # the second the job of a resource nobody stored, the third is refused, and no other is answered.
            answers: list[tuple[str, JsonObject]] = [
                handing_out("job-1", "res-1"),
                handing_out("job-2", "res-2"),
                ("job:claim-failed", {"code": "rejected", "message": "the queue is being moved"}),
            ]

            ends: list[JsonObject] = [
                {"accepted": True, "job": job_held("complete", revision=3)},
                {"accepted": True, "job": job_held("failed", job_id="job-2", revision=3)},
            ]

            def dispatching(emit: JsonObject) -> None:
                if emit["channel"] == "job:register-workers":
                    listed: JsonObject = {"response": {"held": []}}
                    gateway.send(None, {"channel": "job:register-workers-ok", "payload": listed, "correlationId": emit["correlationId"]})
                elif emit["channel"] == "job:claim" and answers:
                    channel, payload = answers.pop(0)
                    gateway.send(None, {"channel": channel, "payload": payload, "correlationId": emit["correlationId"]})
                elif emit["channel"] == "job:settle" and ends:
                    taken: JsonObject = {"response": ends.pop(0)}
                    gateway.send(None, {"channel": "job:settle-ok", "payload": taken, "correlationId": emit["correlationId"]})
                elif emit["channel"] == "mark:commit":
                    # The record: it has the batch, and says so.
                    batch = emit["payload"]
                    assert isinstance(batch, dict)
                    ids = [annotation["id"] for annotation in objects(batch["annotations"], "the batch's annotations")]
                    held: JsonObject = {"response": {"persisted": len(ids), "annotationIds": ids}}
                    gateway.send(None, {"channel": "mark:commit-ok", "payload": held, "correlationId": emit["correlationId"]})

            gateway.on_emit = dispatching
            key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
            pem = key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()).decode()
            working = asyncio.ensure_future(a_worker.work(gateway.origin, issuer_of(gateway), "my-worker", pem))

            def said() -> list[str]:
                return [str(emit["channel"]) for emit in gateway.emits]

            # A job that has ended is an idle moment, and so the next claim: the last is the one that is refused, and says so.
            await until(lambda: said().count("job:claim") == 3 and len(printed()) == 2)
            assert said() == [
                "job:register-workers",
                "job:claim",
                "job:report-progress",
                "mark:commit",
                "job:settle",
                "job:claim",
                "job:settle",
                "job:claim",
            ]
            listing, claim, progress, commit, complete, _, failed, _ = gateway.emits
            # The queue is told of the one worker, and that is who claims.
            (list_of_workers,) = objects([listing["payload"]], "the list")
            (listed_worker,) = objects(list_of_workers["workers"], "the workers it lists")
            assert listed_worker == {
                "id": listed_worker["id"],
                "accepts": [{"jobType": "mark", "params": {"motivation": "highlighting"}}],
                "engine": {"provider": "ollama", "model": "gemma3:4b"},
            }
            assert claim["payload"] == {"worker": listed_worker["id"]}
            # Every message of a job names it and the attempt, and each of the worker's acts says what it was done with.
            attempt: JsonObject = {"jobId": "job-1", "attempt": 1}
            used: JsonValue = [{"name": "gemma3:4b", "provider": "ollama"}]
            assert progress["payload"] == {**attempt, "progress": {"percentage": 50}}
            # It commits the one highlight, for the job: of the first line, as the text has it.
            batch = commit["payload"]
            assert isinstance(batch, dict)
            assert (batch["resourceId"], batch["jobId"], batch["attempt"], batch["instrument"]) == ("res-1", "job-1", 1, used)
            (highlight,) = objects(batch["annotations"], "the batch's annotations")
            assert (highlight["id"], highlight["motivation"]) == (stated.id, "highlighting")
            # Who made it, and with what, is not the annotation's to say.
            assert {"creator", "generator", "wasAttributedTo", "instrument"}.isdisjoint(highlight)
            target = highlight["target"]
            assert isinstance(target, dict)
            assert target["source"] == "res-1"
            assert target["selector"] == [
                {"type": "TextPositionSelector", "start": 0, "end": 12},
                {"type": "TextQuoteSelector", "exact": "Ada Lovelace", "suffix": "\nwrote the first algorithm.\n"},
            ]
            # And it says how many passages it found.
            assert complete["payload"] == {**attempt, "outcome": "completed", "result": {"found": 1}, "instrument": used}
            # The other job's resource cannot be read: its failure says what the work that failed was done with.
            assert failed["payload"] == {
                "jobId": "job-2",
                "attempt": 1,
                "outcome": "failed",
                "error": "The gateway has no such thing",
                "instrument": used,
            }
            # It signs in by its key: the grant carries the client assertion's fields, and no secret.
            (granted,) = gateway.of("POST", TOKEN)
            form = xynolog_protocol_data.session_client_assertion_cases(PROTOCOL).form
            assert sorted(parse_qs(granted.body.decode(), strict_parsing=True)) == sorted(form)
            # It works as its account, on a stream that names what claiming and committing read and nothing else.
            (named,) = gateway.of("GET", ME)
            (subscribed,) = gateway.of("POST", "/bus/subscribe")
            assert named.headers["authorization"] == subscribed.headers["authorization"] == f"Bearer {issued}"
            assert subscribed.json()["global"] == [*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS]

            # Stopped while it holds nothing, it ends no job.
            assert not working.done()
            working.cancel()
            await asyncio.gather(working, return_exceptions=True)
            assert said().count("job:settle") == 2

    run(scenario())
    assert printed() == [f"working as {did}", "refused: the queue is being moved"]


def test_a_person_signs_in_by_the_device_grant_once_and_is_that_person_from_then_on(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    async def scenario() -> None:
        async with GatewayServer() as gateway:
            trusting(gateway)
            gateway.answers["/api/status"] = STATUS
            issued = token(3600, 1, email="alice@example.org", iss=issuer_of(gateway))
            gateway.scripted[("POST", "/realms/xynolog/device")] = [minted(interval=1)]
            gateway.scripted[("POST", TOKEN)] = [PENDING, says({"access_token": issued, "refresh_token": "refresh-1"})]

            # Nothing is kept: the code is shown, and the sign-in it brings is kept where `xynolog login` keeps one.
            await hurried(a_person.as_me(gateway.target("local"), str(tmp_path)))
            directory = state_dir(this_system(), home=str(tmp_path), xdg_state_home=None, local_app_data=None)
            assert directory is not None
            assert "local" in SignInStore(Path(directory) / FILE_NAME).read()

            # Kept: nobody is shown a code again.
            await soon(a_person.as_me(gateway.target("local"), str(tmp_path)))
            assert len(gateway.of("POST", "/realms/xynolog/device")) == 1

    run(scenario())
    code, first, again = capsys.readouterr().out.splitlines()
    assert code == "Open https://issuer.example.org/device and enter WDJB-MJHT"
    assert first == again
    assert "alice@example.org" in first
    assert first.endswith(" 0.0.0")


def test_testing_runs_the_test_it_shows() -> None:
    run(testing.a_title_is_its_resources_name_in_title_case())


def test_several_knowledge_bases_lists_what_is_registered_brings_up_the_active_one_and_opens_a_resource_in_it(
    capsys: pytest.CaptureFixture[str],
) -> None:
    storage = MemoryStorage()
    kb = KnowledgeBase(
        id="kb-a",
        label="KB A",
        did=KbDid("did:web:kb-a.example"),
        endpoint=HttpEndpoint(kind="http", host="localhost", port=4000, protocol="http"),
    )
    save_knowledge_bases(storage, [kb])
    store_session(
        storage,
        kb.id,
        StoredSession(
            access=AccessToken(token(3600, 1)), refresh="r-1", client_id="xynolog-browser", token_endpoint="https://issuer.test/token"
        ),
    )

    def answering(kb_id: str, operation: str, payload: Mapping[str, JsonValue]) -> JsonValue | None:
        # The knowledge base says it is the one registered, and has the resource.
        assert kb_id == "kb-a"
        if operation == "browse:kb-requested":
            return {"name": "KB A", "domain": "kb-a.example"}
        assert operation == "browse:resource-requested"
        return {"resource": {"@context": "https://schema.org", "@id": "res-1", "name": "Notes", "representations": []}, "lastSequence": 1}

    sessions = ScriptedSessions(client_timing=ClientTiming(), transport_timing=TransportTiming(), answer=answering)
    sessions.says_who(UserResponse.model_validate(ALICE))
    run(several_knowledge_bases.pick_up_where_i_was(storage, sessions))
    assert capsys.readouterr().out.splitlines() == ["KB A did:web:kb-a.example authenticated", "['Notes']"]
    # What was opened is kept, for the next registry over the same storage.
    assert '"name":"Notes"' in (storage.get("xynolog.openResourcesByKb") or "")


def test_building_annotations_builds_a_highlight_of_a_text_and_of_a_pdf_and_a_link_and_reads_each() -> None:
    text = "Ada Lovelace\nwrote the first algorithm.\n"

    # The model wrote the name in small letters: the highlight quotes it as the text has it.
    highlight = building_annotations.highlight(text, QuotedText(exact="ada lovelace"), RESOURCE)
    assert highlight is not None
    assert building_annotations.describe(highlight) == f"{highlight.id}: a highlight of 'Ada Lovelace' in res-1"
    # Built again, it is the same annotation: its id is of what it is.
    again = building_annotations.highlight(text, QuotedText(exact="Ada Lovelace"), RESOURCE)
    assert again is not None
    assert again.id == highlight.id
    # Words the text does not have are no highlight.
    assert building_annotations.highlight(text, QuotedText(exact="Grace Hopper"), RESOURCE) is None

    anchored = AnchoredText(
        text=text,
        items=[
            PdfTextItem(start=0, end=3, page=1, x=72, y=720, width=18, height=12),
            PdfTextItem(start=4, end=12, page=1, x=94, y=720, width=48, height=12),
        ],
    )
    of_a_pdf = building_annotations.highlight_of_a_pdf(anchored, QuotedText(exact="Ada Lovelace"), RESOURCE)
    assert of_a_pdf is not None
    assert building_annotations.describe(of_a_pdf) == f"{of_a_pdf.id}: a highlight of 'Ada Lovelace' in res-1"
    # One line of the page, so one rectangle: from the first item's left edge to the second's right.
    selector = target_selector(of_a_pdf.target)
    assert isinstance(selector, list)
    assert [item.value for item in selector if isinstance(item, FragmentSelector)] == ["page=1&viewrect=72,720,70,12"]

    link = building_annotations.link_to_what_was_generated(RESOURCE, ResourceId("res-2"))
    assert building_annotations.describe(link) == f"{link.id}: linking, from res-1 to res-2"
    assert target_selector(link.target) is None
