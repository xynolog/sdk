"""A real HTTP/SSE peer; its routes, operations and channels come from the
OpenAPI document and bus registry the test gives it with its fixtures."""

import base64
import contextlib
import http.server
import json
import pathlib
import queue
import re
import socket
import sys
import threading
import urllib.parse
from collections.abc import Sequence
from typing import Literal, NamedTuple, TypedDict, override


class State(TypedDict):
    requests: list[dict[str, object]]
    subscriptions: list[object]
    uploads: list[dict[str, object]]
    disconnected: int
    bodyClosed: int
    headersClosed: int
    stalled: int


class Controls(TypedDict):
    """What a test sets through /test/config."""

    uploadStatuses: list[int]
    uploadsUnanswered: int
    uploadsCut: int
    uploadsStalled: int
    # The Content-Length an upload must exceed for uploadsCut or uploadsStalled to take it. An upload an earlier case
    # abandoned can reach its handler only after a later case sets those, so a case gives its own upload a length
    # none of the earlier ones has.
    faultedUploadsOver: int
    emitStatuses: list[int]
    subscribeFailures: list[int]
    subscribeRetryAfter: str
    refusedOperations: list[str]
    # What each read of an anchored text is answered with, in turn: a status, and an object or a text.
    textAnswers: list[tuple[int, object]]


class Upload(NamedTuple):
    """One of the gateway's uploads, as the OpenAPI document states it."""

    method: str
    path: re.Pattern[str]
    keyed: bool
    answer: str


def of_path(path: str) -> re.Pattern[str]:
    """What matches a path whatever its parameters are."""
    return re.compile("[^/]+".join(map(re.escape, re.split(r"{[^}]*}", path))))


given = json.loads(pathlib.Path(sys.argv[1]).read_text())
fixtures = given["fixtures"]
registry = given["registry"]
routes: dict[str, tuple[str, str]] = {}
for path, item in given["openapi"]["paths"].items():
    for method, operation in item.items():
        if isinstance(operation, dict) and "operationId" in operation:
            routes[operation["operationId"]] = (method.upper(), path)
uploads: list[Upload] = []
for method, path in routes.values():
    operation = given["openapi"]["paths"][path][method.lower()]
    if "multipart/form-data" in operation.get("requestBody", {}).get("content", {}):
        keyed = any(parameter.get("name") == "Idempotency-Key" for parameter in operation["parameters"])
        answer = operation["responses"]["202"]["content"]["application/json"]["schema"]["$ref"]
        uploads.append(Upload(method, of_path(path), keyed, answer.rsplit("/", 1)[-1]))
# What the read of an address that opens one file names in its query: the file, and the token that opens it.
[checksum_name] = [
    parameter["name"]
    for parameter in given["openapi"]["paths"][routes["getResourceRepresentationWithMediaToken"][1]]["get"]["parameters"]
    if parameter.get("in") == "query"
]
media_token_name = given["openapi"]["components"]["securitySchemes"]["mediaToken"]["name"]
# A form's part, as a client writes one: its name, its file's name and media type when it is a file's, and its bytes.
form_part = re.compile(
    rb'\r\nContent-Disposition: form-data; name="([^"]*)"(?:; filename="([^"]*)"\r\nContent-Type: ([^\r\n]*))?\r\n\r\n(.*)', re.DOTALL
)
operations = {row["request"]: row for row in registry["operations"]}
channels = {row["channel"]: row for row in registry["channels"]}
state: State = {"requests": [], "subscriptions": [], "uploads": [], "disconnected": 0, "bodyClosed": 0, "headersClosed": 0, "stalled": 0}
controls: Controls = {
    "uploadStatuses": [],
    "uploadsUnanswered": 0,
    "uploadsCut": 0,
    "uploadsStalled": 0,
    "faultedUploadsOver": 0,
    "emitStatuses": [],
    "subscribeFailures": [],
    "subscribeRetryAfter": "0",
    "refusedOperations": [],
    "textAnswers": [],
}
subscribe_ready = threading.Event()
subscribe_ready.set()
gate = threading.Lock()
listeners: list[tuple[dict[str, object], queue.Queue[tuple[object, str]]]] = []
# Each media token given, with the resource and the checksum it was asked for.
media_tokens: list[tuple[str, str, str]] = []


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    @override
    def log_message(self, format: str, *args: object) -> None:
        pass

    def read_body(self) -> bytes | None:
        """The request's body, or None when its connection ended before all of it came."""
        if self.headers.get("Transfer-Encoding") == "chunked":
            chunks: list[bytes] = []
            while True:
                line = self.rfile.readline()
                if not line.endswith(b"\r\n"):
                    return None
                size = int(line.strip(), 16)
                if not size:
                    self.rfile.readline()
                    return b"".join(chunks)
                chunk = self.rfile.read(size)
                if len(chunk) < size or self.rfile.read(2) != b"\r\n":
                    return None
                chunks.append(chunk)
        length = int(self.headers.get("Content-Length", 0))
        body = self.rfile.read(length)
        return body if len(body) == length else None

    def reply(self, body: object, status: int = 200, media: str = "application/json", headers: Sequence[tuple[str, str]] = ()) -> None:
        encoded = body if isinstance(body, bytes) else json.dumps(body).encode()
        self.send_response(status)
        self.send_header("Content-Type", media)
        self.send_header("Content-Length", str(len(encoded)))
        for name, value in headers:
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(encoded)
        self.wfile.flush()

    def upload(self) -> Upload | None:
        """The upload this request is, or None when it is none."""
        return next((upload for upload in uploads if upload.method == self.command and upload.path.fullmatch(self.path)), None)

    def form(self, raw: bytes) -> list[dict[str, str | None]]:
        """The parts of a multipart form, in the order they came, each its bytes in base64."""
        boundary = self.headers.get_boundary()
        assert boundary, "a form names no boundary"
        before, *parts, after = (b"\r\n" + raw).split(b"\r\n--" + boundary.encode())
        assert (before, after) == (b"", b"--\r\n"), "a form does not begin and end at its boundary"
        form: list[dict[str, str | None]] = []
        for part in parts:
            written = form_part.fullmatch(part)
            assert written, "a form's part is not written as one"
            name, filename, media, content = written.groups()
            form.append(
                {
                    "name": name.decode(),
                    "filename": None if filename is None else filename.decode(),
                    "type": None if media is None else media.decode(),
                    "bytes": base64.b64encode(content).decode(),
                }
            )
        return form

    def do_GET(self) -> None:
        if self.path == "/test/state":
            with gate:
                snapshot = json.loads(json.dumps(state))
            self.reply(snapshot)
            return
        self.handle_request(b"")

    def do_POST(self) -> None:
        self.receive()

    def do_PUT(self) -> None:
        self.receive()

    def receive(self) -> None:
        if self.upload():
            stated = int(self.headers.get("Content-Length", 0))
            with gate:
                faultable = stated > controls["faultedUploadsOver"]
                cut = faultable and controls["uploadsCut"] > 0
                if cut:
                    controls["uploadsCut"] -= 1
                stall = faultable and not cut and controls["uploadsStalled"] > 0
                if stall:
                    controls["uploadsStalled"] -= 1
            if cut:
                # Read the first byte of the body and close with the rest unread, so the client's sending fails.
                self.rfile.read(1)
                self.close_connection = True
                return
            if stall:
                # Read the first 64 KiB of the body, then nothing more and never answer, holding the connection
                # until the peer stops, so the client's sending blocks on its socket. The receive buffer is set
                # small, which stops the kernel growing it: grown, it can hold the whole body the test sends.
                self.connection.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 65536)
                self.rfile.read(65536)
                with gate:
                    state["stalled"] += 1
                threading.Event().wait()
                return
        body = self.read_body()
        if body is None:
            self.close_connection = True
            return
        self.handle_request(body)

    def handle_request(self, raw: bytes) -> None:
        if self.path == "/test/config":
            configuration = json.loads(raw)
            with gate:
                controls.update(configuration)
            if "gateSubscribe" in configuration:
                if configuration["gateSubscribe"]:
                    subscribe_ready.clear()
                else:
                    subscribe_ready.set()
            self.reply({})
            return
        if self.path == "/test/publish":
            publication = json.loads(raw)
            with gate:
                for _, listener in listeners:
                    listener.put((publication["frame"], publication["id"]))
            self.reply({})
            return
        if self.path == "/test/publish-oldest":
            # Only the oldest open stream, the one a handoff retired, carries it.
            publication = json.loads(raw)
            with gate:
                listeners[0][1].put((publication["frame"], publication["id"]))
            self.reply({})
            return
        record: dict[str, object] = {
            "path": self.path,
            "method": self.command,
            "token": self.headers.get("Authorization"),
            "key": self.headers.get("Idempotency-Key"),
            "headers": {key.lower(): value for key, value in self.headers.items()},
        }
        with gate:
            state["requests"].append(record)
        if self.path == routes["subscribeToBus"][1]:
            body = json.loads(raw)
            with gate:
                record["body"] = body
            assert subscribe_ready.wait(10), "subscribe gate was not released"
            with gate:
                failures = controls["subscribeFailures"]
                refusal = failures.pop(0) if failures else None
                retry_after = controls["subscribeRetryAfter"]
            if refusal:
                self.reply(
                    {"error": "stream credential refused" if refusal == 401 else "stream temporarily unavailable"},
                    refusal,
                    headers=[("Retry-After", retry_after)],
                )
                return
            received: queue.Queue[tuple[object, str]] = queue.Queue()
            with gate:
                state["subscriptions"].append(body)
                listeners.append((body, received))
            self.send_response(200)
            self.send_header("Content-Type", "text/event-stream")
            self.end_headers()
            self.wfile.write(b"event: ping\ndata:\n\n")
            self.wfile.flush()
            try:
                while True:
                    try:
                        frame, identity = received.get(timeout=0.02)
                    except queue.Empty:
                        self.connection.settimeout(0.001)
                        try:
                            if self.connection.recv(1, socket.MSG_PEEK) == b"":
                                break
                        except TimeoutError:
                            pass
                        continue
                    data = ("event: bus-event\nid: " + identity + "\ndata: " + json.dumps(frame, ensure_ascii=False) + "\n\n").encode()
                    for byte in data:
                        self.wfile.write(bytes([byte]))
                    self.wfile.flush()
            except (BrokenPipeError, ConnectionResetError):
                pass
            finally:
                with gate:
                    listeners.remove((body, received))
                    state["disconnected"] += 1
            return
        if self.path == routes["emitOnBus"][1]:
            body = json.loads(raw)
            with gate:
                record["body"] = body
                statuses = controls["emitStatuses"]
                refusal = statuses.pop(0) if statuses else None
            assert record["key"], "emit has no idempotency key"
            if refusal:
                self.reply({"error": "retry this emit"}, refusal, headers=[("Retry-After", "0")])
                return
            operation = operations.get(body["channel"])
            if operation:
                result = operation["failure"] if body["channel"] in controls["refusedOperations"] else operation["result"]
                channel = channels[result]
                payload: dict[str, object] = {} if channel["shape"] in ("empty", "void") else fixtures[channel["schema"]]
                frame = {"channel": result, "correlationId": body["correlationId"], "payload": payload}
                with gate:
                    for subscription, received in listeners:
                        if subscription["clientId"] == body["clientId"]:
                            received.put((frame, "e-" + result + ":" + body["correlationId"]))
            self.reply({"subscribers": 1}, 202)
            return
        upload = self.upload()
        if upload:
            assert (record["key"] is not None) == upload.keyed, "upload has no idempotency key its route takes, or one it does not"
            parts = self.form(raw)
            with gate:
                state["uploads"].append(
                    {
                        "method": self.command,
                        "path": self.path,
                        "parts": parts,
                        "key": record["key"],
                        "token": record["token"],
                        "sized": "Content-Length" in self.headers,
                    }
                )
                statuses = controls["uploadStatuses"]
                refusal = statuses.pop(0) if statuses else None
                unanswered = controls["uploadsUnanswered"] > 0
                if unanswered:
                    controls["uploadsUnanswered"] -= 1
            if unanswered:
                self.close_connection = True
            elif refusal:
                self.reply({"error": "retry this upload"}, refusal, headers=[("Retry-After", "0")])
            elif self.headers.get("Authorization", "").startswith("Bearer renew-"):
                self.reply({"error": "upload credential refused"}, 401)
            else:
                self.reply(fixtures[upload.answer], 202)
            return
        for operation, schema in [
            ("getHealth", "HealthResponse"),
            ("getCurrentUser", "UserResponse"),
            ("getStatus", "StatusResponse"),
            ("getProtectedResourceMetadata", "ProtectedResourceMetadata"),
        ]:
            if self.path == routes[operation][1]:
                self.reply(fixtures[schema])
                return
        if (self.command, self.path) == routes["createMediaToken"]:
            body = json.loads(raw)
            with gate:
                record["body"] = body
                # Another each time, and one no query carries as it is written.
                token = f"a&b=c+d{len(media_tokens) + 1}"
                media_tokens.append((token, body["resourceId"], body["checksum"]))
            self.reply({"token": token, "expiresInSeconds": 90})
            return
        method, path = routes["getResourceRepresentationWithMediaToken"]
        address = urllib.parse.urlsplit(self.path)
        if self.command == method and of_path(path).fullmatch(address.path):
            named = dict(urllib.parse.parse_qsl(address.query))
            with gate:
                opens = (named.get(media_token_name), address.path.rsplit("/", 1)[-1], named.get(checksum_name)) in media_tokens
            if opens:
                self.reply(b"the one file", media="text/plain")
            else:
                self.reply({"error": "media token refused"}, 401)
            return
        for operation, schema in [("getConversation", "Conversation"), ("getConversationRun", "ConversationRunDetail")]:
            method, path = routes[operation]
            if self.command == method and of_path(path).fullmatch(self.path):
                if self.path.endswith("/unheld"):
                    self.reply({"error": "the knowledge base holds none of that id"}, 404)
                else:
                    self.reply(fixtures[schema])
                return
        content_prefix = routes["getResourceRepresentation"][1].split("{id}")[0]
        if self.path.startswith(content_prefix):
            suffix = self.path.rsplit("/", 1)[-1]
            accept = self.headers.get("Accept")
            if accept == "application/vnd.xynolog.anchored-text+json":
                with gate:
                    status, answer = controls["textAnswers"].pop(0)
                self.reply(
                    answer.encode() if isinstance(answer, str) else answer, status, media=accept if status == 200 else "application/json"
                )
            elif accept == "application/ld+json":
                if suffix == "malformed":
                    self.reply(b"invalid", media=accept)
                else:
                    self.reply(fixtures["GetResourceResponse"], media=accept)
            elif suffix == "annotations":
                self.reply(fixtures["GetAnnotationsResponse"])
            elif suffix == "refused":
                self.reply({"error": "gateway words preserved"}, 403)
            elif suffix in ("headers", "body"):
                if suffix == "body":
                    self.send_response(200)
                    self.send_header("Content-Type", "text/plain")
                    self.send_header("Content-Length", "100")
                    self.end_headers()
                    self.wfile.write(b"a")
                    self.wfile.flush()
                self.connection.settimeout(10)
                # A client that closes with response bytes still unread resets the connection instead of ending it.
                with contextlib.suppress(ConnectionResetError):
                    assert self.connection.recv(1) == b"", "an abandoned response socket was reused"
                closed: Literal["bodyClosed", "headersClosed"] = "bodyClosed" if suffix == "body" else "headersClosed"
                with gate:
                    state[closed] += 1
            else:
                self.reply("hello λ".encode(), media="text/plain; charset=utf-8")
            return
        self.reply({"error": "unknown route"}, 404)


server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
# Stopping never waits on a handler: one the client left hanging would keep the peer alive.
server.block_on_close = False
thread = threading.Thread(target=server.serve_forever, daemon=True)
thread.start()
print(server.server_port, flush=True)
try:
    sys.stdin.readline()
finally:
    server.shutdown()
    server.server_close()
