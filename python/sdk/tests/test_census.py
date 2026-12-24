"""What is written by hand here, and what is generated, each held to its rule.

Generated modules are marked as such on their first line, and ruff holds them as
it holds the rest, but for the one exemption each states on its third line.
Hand-written code states no type by force: it
has no `cast` and silences no checker. The one place a checker is silenced is
`tests/refusals`, where each silenced line is a program that must not
type-check, and a line that no longer needs silencing fails the checker.

Every state unit (a class of `src` that names `StateUnit` as its base) has a
test that runs the axioms against it, and nothing in `src` holds state outside
an instance (axiom X3): a module states constants marked `Final`, type
aliases, `__all__`, its imports and its definitions, and nothing else.

Nothing in `src` waits, measures or draws a jitter outside what its caller
controls: the running loop's clock, which a test moves, and the `random`
module's draws, which a test patches. It reads no monotonic clock and sleeps no
thread (`time`), starts no thread's timer, makes no generator of its own, and
builds no httpx client with a timeout of its own. A reading of the wall clock,
`time.time()`, is no wait, and is allowed.

Nothing in `src`, the testing kit included, builds a `ClientTiming` or a
`TransportTiming`: every request waits the record its caller resolved, and a
record the package built for itself would be the table's, whatever the caller
set.

Every JSON text the package reads, received or stored, is read by
`xynolog.model.json_value`, and a line of the stream by `line_value`, which
`json_value` reads with. A decoder of JSON text called anywhere else, in
`src`, the conformance drivers or the tests, is one `JSON_READERS` states,
with why; one a source no longer calls fails as one it newly calls does.

The oldest Python the package supports is stated once, as `requires-python`.
What cannot read it there restates it: mypy's `python_version`, pyright's
`pythonVersion`, the lowest Python classifier and the README's "Python X.Y or
later". Each is held to it.
"""

import ast
import re
import tomllib
from collections import Counter
from typing import Final

from checkout import PACKAGE

GENERATED = "# Generated from "
SOURCES = sorted(path for top in ("src", "tests", "conformance", "scripts") for path in (PACKAGE / top).rglob("*.py"))
REFUSALS = PACKAGE / "tests/refusals"

# What mypy refuses and pyright has no rule for.
MYPY_ALONE = ("explicit-any",)

FORCED = re.compile(r"\bcast\(|#\s*type:\s*ignore|#\s*pyright:\s*ignore|#\s*noqa\b")


def generated(source: str) -> bool:
    """Whether a module says, on its first line, that it is generated."""
    return source.startswith(GENERATED)


def test_the_walk_found_the_package() -> None:
    assert len(SOURCES) > 15


def test_the_generated_modules_are_held_by_ruff_but_for_one_stated_exemption() -> None:
    with (PACKAGE / "pyproject.toml").open("rb") as file:
        ruff = tomllib.load(file)["tool"]["ruff"]
    assert "exclude" not in ruff
    assert "extend-exclude" not in ruff
    exemptions = {
        str(path.relative_to(PACKAGE)): path.read_text(encoding="utf-8").splitlines()[2]
        for path in SOURCES
        if generated(path.read_text(encoding="utf-8"))
    }
    assert len(exemptions) > 10
    assert len(set(exemptions.values())) == 1, exemptions
    assert next(iter(exemptions.values())).startswith("# ruff: noqa: ")


def test_no_hand_written_line_forces_a_type_or_silences_a_checker() -> None:
    forced = [
        f"{path.relative_to(PACKAGE)}:{number}: {line.strip()}"
        for path in SOURCES
        if not path.is_relative_to(REFUSALS) and path.name != "test_census.py" and not generated(path.read_text(encoding="utf-8"))
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1)
        if FORCED.search(line)
    ]
    assert forced == []


def test_every_refusal_is_silenced_for_both_checkers_on_the_line_it_is_made() -> None:
    programs = sorted(REFUSALS.glob("*.py"))
    assert len(programs) >= 6
    for program in programs:
        lines = program.read_text(encoding="utf-8").splitlines()
        refused = [line for line in lines if "# type: ignore[" in line or "# pyright: ignore[" in line]
        assert refused, f"{program.name} refuses nothing"
        for line in refused:
            assert "# type: ignore[" in line, f"{program.name}: mypy is not held on: {line.strip()}"
            if not any(f"# type: ignore[{rule}]" in line for rule in MYPY_ALONE):
                assert "# pyright: ignore[" in line, f"{program.name}: pyright is not held on: {line.strip()}"


def test_only_the_http_layer_imports_an_http_library() -> None:
    # The seam the layers keep: what a client is built from above its transport
    # never names what carries it, so another transport can stand in.
    http = PACKAGE / "src/xynolog/http"
    names_it = re.compile(r"^\s*(import|from)\s+httpx\b", re.MULTILINE)
    importing = sorted(
        path for path in SOURCES if path.is_relative_to(PACKAGE / "src") and names_it.search(path.read_text(encoding="utf-8"))
    )
    assert importing, "nothing here imports httpx: this gate reads nothing"
    assert [str(path.relative_to(PACKAGE)) for path in importing if not path.is_relative_to(http)] == []


def test_only_the_telemetry_module_names_opentelemetry() -> None:
    # One module tells OpenTelemetry what the table lists. Nothing else here knows it is there.
    names_it = re.compile(r"^\s*(import|from)\s+opentelemetry\b", re.MULTILINE)
    importing = sorted(
        path for path in SOURCES if path.is_relative_to(PACKAGE / "src") and names_it.search(path.read_text(encoding="utf-8"))
    )
    assert [str(path.relative_to(PACKAGE)) for path in importing] == ["src/xynolog/telemetry.py"]


def _base_names(node: ast.ClassDef) -> list[str]:
    """The names a class's bases are written with: `StateUnit`, and `AxiomSubject` of `AxiomSubject[Cache[str, int]]`."""
    return [ast.unparse(base.value if isinstance(base, ast.Subscript) else base) for base in node.bases]


def state_units(source: str) -> list[str]:
    """The classes `source` makes state units: each that names `StateUnit` as a base."""
    return [node.name for node in ast.walk(ast.parse(source)) if isinstance(node, ast.ClassDef) and "StateUnit" in _base_names(node)]


def units_held_to_the_axioms(source: str) -> list[str]:
    """The units whose axioms `source` runs: for each subject it hands to `assert_state_unit_axioms`, the unit that subject is of."""
    tree = ast.parse(source)
    handed = {
        ast.unparse(node.args[0].func)
        for node in ast.walk(tree)
        if isinstance(node, ast.Call)
        and ast.unparse(node.func) == "assert_state_unit_axioms"
        and node.args
        and isinstance(node.args[0], ast.Call)
    }
    held: list[str] = []
    for node in ast.walk(tree):
        if isinstance(node, ast.ClassDef) and node.name in handed:
            for base in node.bases:
                if isinstance(base, ast.Subscript) and ast.unparse(base.value) == "AxiomSubject":
                    unit = base.slice.value if isinstance(base.slice, ast.Subscript) else base.slice
                    held.append(ast.unparse(unit))
    return held


def test_the_census_reads_what_it_is_shown() -> None:
    source = (
        "class Cache[K, V](StateUnit):\n    pass\n"
        "class Probe(StateUnit, Given):\n    pass\n"
        "class Other(Thing):\n    pass\n"
        "# a StateUnit for nothing\n"
    )
    assert state_units(source) == ["Cache", "Probe"]
    tests = (
        "class Caches(AxiomSubject[Cache[str, int]]):\n    pass\n"
        "class Idle(AxiomSubject[Probe]):\n    pass\n"
        "def test_it() -> None:\n    assert_state_unit_axioms(Caches())\n"
    )
    assert units_held_to_the_axioms(tests) == ["Cache"]


def test_every_state_unit_has_a_test_that_runs_the_axioms_against_it() -> None:
    testing = PACKAGE / "src/xynolog/testing"
    units = [
        (unit, path.relative_to(PACKAGE))
        for path in SOURCES
        if path.is_relative_to(PACKAGE / "src") and not path.is_relative_to(testing)
        for unit in state_units(path.read_text(encoding="utf-8"))
    ]
    assert any(unit == "Cache" for unit, _ in units), f"the census found no cache among the package's state units: {units}"
    # This file shows the census a subject of its own, which holds nothing.
    held = {
        unit
        for path in SOURCES
        if path.is_relative_to(PACKAGE / "tests") and path.name != "test_census.py"
        for unit in units_held_to_the_axioms(path.read_text(encoding="utf-8"))
    }
    unheld = [f"{unit} ({path})" for unit, path in units if unit not in held]
    assert unheld == [], f"state units with no test that runs assert_state_unit_axioms against them: {unheld}"


def statics(source: str) -> list[str]:
    """The statements of `source`, at its top and in a top-level `if`, that keep state.

    That is anything but a constant marked `Final`, a type alias, a `NewType` bound to its own name, `__all__`, an import or a definition.
    """

    def kept(body: list[ast.stmt]) -> list[str]:
        found: list[str] = []
        for node in body:
            match node:
                case ast.Import() | ast.ImportFrom() | ast.FunctionDef() | ast.AsyncFunctionDef() | ast.ClassDef() | ast.TypeAlias():
                    continue
                case ast.Expr(value=ast.Constant()):
                    continue
                case ast.AnnAssign(annotation=annotation) if ast.unparse(annotation).startswith(("Final", "TypeAlias")):
                    continue
                case ast.Assign(
                    targets=[ast.Name(id=name)], value=ast.Call(func=ast.Name(id="NewType"), args=[ast.Constant(value=declared), _])
                ) if name == declared:
                    continue
                case ast.Assign(targets=[ast.Name(id="__all__")]):
                    continue
                case ast.If(body=then, orelse=otherwise):
                    found.extend(kept(then) + kept(otherwise))
                case _:
                    found.append(ast.unparse(node).splitlines()[0])
        return found

    return kept(ast.parse(source).body)


def test_the_static_gate_reads_what_it_is_shown() -> None:
    source = (
        '"""A module."""\nimport sys\n__all__ = ["x"]\nLIMIT: Final = 3\ntype Name = str\n_seen: dict[str, int] = {}\n'
        'Token = NewType("Token", str)\nStray = NewType("Other", str)\n'
        "if sys.platform == 'win32':\n    import ctypes\n    _handles = []\ncount = 0\n"
    )
    assert statics(source) == ["_seen: dict[str, int] = {}", "Stray = NewType('Other', str)", "_handles = []", "count = 0"]


def test_nothing_in_the_package_holds_state_outside_an_instance() -> None:
    found = [
        f"{path.relative_to(PACKAGE)}: {line}"
        for path in SOURCES
        if path.is_relative_to(PACKAGE / "src")
        for line in statics(path.read_text(encoding="utf-8"))
    ]
    assert found == [], f"state outside any instance (X3): {found}"


CLOCK_ESCAPES = frozenset(
    {
        "time.monotonic",
        "time.monotonic_ns",
        "time.perf_counter",
        "time.perf_counter_ns",
        "time.sleep",
        "threading.Timer",
        "random.Random",
        "random.SystemRandom",
        "httpx.Timeout",
    }
)
HTTP_CLIENTS = frozenset({"httpx.AsyncClient", "httpx.Client"})


def clock_escapes(source: str) -> list[str]:
    """Each line of `source` that waits, measures or draws outside the running loop's clock and the `random` module's draws.

    That is a name in `CLOCK_ESCAPES`, however it was imported, and an httpx
    client built without `timeout=None`, which keeps httpx's own.
    """
    tree = ast.parse(source)
    modules = {alias.asname or alias.name: alias.name for node in ast.walk(tree) if isinstance(node, ast.Import) for alias in node.names}
    imported = {
        alias.asname or alias.name: f"{node.module}.{alias.name}"
        for node in ast.walk(tree)
        if isinstance(node, ast.ImportFrom) and node.module is not None
        for alias in node.names
    }

    def named(expression: ast.expr) -> str | None:
        """What `expression` names: `time.sleep` for `pause` after `from time import sleep as pause`."""
        if isinstance(expression, ast.Attribute) and isinstance(expression.value, ast.Name) and expression.value.id in modules:
            return f"{modules[expression.value.id]}.{expression.attr}"
        if isinstance(expression, ast.Name) and expression.id in imported:
            return imported[expression.id]
        return None

    def unbounded(call: ast.Call) -> bool:
        """Whether `call` passes `timeout=None`."""
        return any(given.arg == "timeout" and ast.unparse(given.value) == "None" for given in call.keywords)

    found: list[tuple[int, str]] = []
    for node in ast.walk(tree):
        if isinstance(node, ast.Attribute | ast.Name) and (name := named(node)) is not None and name in CLOCK_ESCAPES:
            found.append((node.lineno, name))
        if isinstance(node, ast.Call) and (client := named(node.func)) is not None and client in HTTP_CLIENTS and not unbounded(node):
            found.append((node.lineno, f"{client} without timeout=None"))
    return [f"{line}: {what}" for line, what in sorted(found)]


def test_the_clock_gate_reads_what_it_is_shown() -> None:
    sample = (
        "import time\nimport time as clock\nimport random\nimport httpx\n"
        "from threading import Timer\nfrom time import perf_counter as tick\n"
        "time.sleep(1)\nclock.monotonic()\ntick()\nTimer(1, print)\nrandom.Random(7)\n"
        "random.random()\ntime.time()\nasyncio.sleep(1)\n"
        "httpx.AsyncClient(timeout=None)\nhttpx.AsyncClient()\nhttpx.Client(timeout=5)\nhttpx.Timeout(5)\n"
    )
    assert clock_escapes(sample) == [
        "7: time.sleep",
        "8: time.monotonic",
        "9: time.perf_counter",
        "10: threading.Timer",
        "11: random.Random",
        "16: httpx.AsyncClient without timeout=None",
        "17: httpx.Client without timeout=None",
        "18: httpx.Timeout",
    ]


def test_nothing_in_the_package_waits_or_draws_outside_what_its_caller_controls() -> None:
    found = [
        f"{path.relative_to(PACKAGE)}:{escape}"
        for path in SOURCES
        if path.is_relative_to(PACKAGE / "src")
        for escape in clock_escapes(path.read_text(encoding="utf-8"))
    ]
    assert found == [], f"a wait, a measure or a draw the caller's clock and the random module do not reach: {found}"


def raw_states(source: str) -> list[str]:
    """The members `source` hands a state out of without a view.

    Each is typed `Watched[…]` and returns an attribute whose name begins with an underscore.

    A state is held in a `Variable` and handed out as a read-only view of it
    (`xynolog._reading.Reading`), or as another member's state; the `Variable`
    itself would let a reader write past what holds it.
    """
    return [
        node.name
        for node in ast.walk(ast.parse(source))
        if isinstance(node, ast.FunctionDef | ast.AsyncFunctionDef)
        and node.returns is not None
        and ast.unparse(node.returns).startswith("Watched[")
        for returned in ast.walk(node)
        if isinstance(returned, ast.Return) and isinstance(returned.value, ast.Attribute) and returned.value.attr.startswith("_")
    ]


def test_the_view_gate_reads_what_it_is_shown() -> None:
    sample = (
        "class A:\n"
        "    @property\n    def raw(self) -> Watched[int]:\n        return self._raw\n"
        "    @property\n    def seen(self) -> Watched[int]:\n        return Reading(self._raw)\n"
        "    @property\n    def passed_on(self) -> Watched[int]:\n        return self._stream.state\n"
        "    def count(self) -> int:\n        return self._count\n"
    )
    assert raw_states(sample) == ["raw"]


def test_every_state_the_package_hands_out_is_read_only() -> None:
    found = [
        f"{path.relative_to(PACKAGE)}: {name}"
        for path in SOURCES
        if path.is_relative_to(PACKAGE / "src") and not generated(path.read_text(encoding="utf-8"))
        for name in raw_states(path.read_text(encoding="utf-8"))
    ]
    assert found == [], f"a state handed out as the Variable that holds it, which a reader could write: {found}"


TIMING_RECORDS = frozenset({"ClientTiming", "TransportTiming"})


def timing_records_built(source: str) -> list[str]:
    """Each line of `source` that builds a `ClientTiming` or a `TransportTiming`, from whichever module it was imported."""
    tree = ast.parse(source)
    # `import a.b` binds `a`, and `import a.b as c` binds `c` to `a.b`.
    bound = {
        alias.asname or alias.name.split(".")[0]: alias.name if alias.asname else alias.name.split(".")[0]
        for node in ast.walk(tree)
        if isinstance(node, ast.Import)
        for alias in node.names
    }
    bound |= {
        alias.asname or alias.name: f"{node.module or ''}.{alias.name}".lstrip(".")
        for node in ast.walk(tree)
        if isinstance(node, ast.ImportFrom)
        for alias in node.names
    }

    def named(expression: ast.expr) -> str | None:
        """What `expression` names: `xynolog.timing.ClientTiming` for `timing.ClientTiming` after `from xynolog import timing`."""
        if isinstance(expression, ast.Name):
            return bound.get(expression.id)
        if isinstance(expression, ast.Attribute):
            owner = named(expression.value)
            return None if owner is None else f"{owner}.{expression.attr}"
        return None

    return [
        f"{node.lineno}: {name}"
        for node in ast.walk(tree)
        if isinstance(node, ast.Call) and (name := named(node.func)) is not None and name.rpartition(".")[2] in TIMING_RECORDS
    ]


def test_the_timing_gate_reads_what_it_is_shown() -> None:
    sample = (
        "import xynolog.timing\nfrom xynolog import timing\nfrom xynolog.timing import ClientTiming, TransportTiming as Wire\n"
        "ClientTiming()\nWire(reconnect_ms=1)\ntiming.TransportTiming()\nxynolog.timing.ClientTiming()\n"
        "replace(given, linger_ms=1)\nClientTiming\nother.ClientTiming()\n"
        "from xynolog.client import ClientTiming as Kept\nfrom xynolog import http\nfrom .timing import TransportTiming as Near\n"
        "Kept()\nhttp.TransportTiming()\nNear()\n"
    )
    assert timing_records_built(sample) == [
        "4: xynolog.timing.ClientTiming",
        "5: xynolog.timing.TransportTiming",
        "6: xynolog.timing.TransportTiming",
        "7: xynolog.timing.ClientTiming",
        "14: xynolog.client.ClientTiming",
        "15: xynolog.http.TransportTiming",
        "16: timing.TransportTiming",
    ]


def test_nothing_in_the_package_builds_a_timing_record() -> None:
    library = [path for path in SOURCES if path.is_relative_to(PACKAGE / "src")]
    assert any(path.name == "transport.py" for path in library), "the walk found no library source: this gate reads nothing"
    assert any(path.is_relative_to(PACKAGE / "src/xynolog/testing") for path in library), (
        "the walk found no testing kit: this gate reads too little"
    )
    found = [f"{path.relative_to(PACKAGE)}:{built}" for path in library for built in timing_records_built(path.read_text(encoding="utf-8"))]
    assert found == [], f"a timing record the library built for itself, where its caller's is to be waited: {found}"


JSON_DECODERS = frozenset({"json.load", "json.loads", "json.JSONDecoder", "pydantic_core.from_json"})
# A model's and an adapter's readers of JSON text, whatever the model or adapter is.
JSON_DECODING_METHODS = frozenset({"validate_json", "model_validate_json"})
# What writes JSON text: a decoder handed what one of these just wrote reads back text the package wrote.
JSON_ENCODERS = frozenset({"dump_json", "model_dump_json", "json_text", "dumps"})


def json_reads(source: str) -> list[str]:
    """Each line of `source` that reads JSON text other than through `xynolog.model.json_value`.

    That is a decoder of `JSON_DECODERS`, however it was imported, or a
    method of `JSON_DECODING_METHODS`, handed anything but a literal or what an
    encoder of `JSON_ENCODERS` just wrote: text the source itself holds.
    """
    tree = ast.parse(source)
    bound = {alias.asname or alias.name: alias.name for node in ast.walk(tree) if isinstance(node, ast.Import) for alias in node.names}
    bound |= {
        alias.asname or alias.name: f"{node.module}.{alias.name}"
        for node in ast.walk(tree)
        if isinstance(node, ast.ImportFrom) and node.module is not None
        for alias in node.names
    }

    def decoder(call: ast.Call) -> str | None:
        """What `call` reads JSON text with, if it reads any."""
        match call.func:
            case ast.Name(id=name) if bound.get(name) in JSON_DECODERS:
                return bound[name]
            case ast.Attribute(value=ast.Name(id=owner), attr=attribute) if f"{bound.get(owner)}.{attribute}" in JSON_DECODERS:
                return f"{bound[owner]}.{attribute}"
            case ast.Attribute(attr=attribute) if attribute in JSON_DECODING_METHODS:
                return attribute
            case _:
                return None

    def own(text: ast.expr) -> bool:
        """Whether `text` is text the source holds: a literal, or what an encoder just wrote."""
        match text:
            case ast.Constant(value=str() | bytes()):
                return True
            case ast.Call(func=ast.Name(id=name) | ast.Attribute(attr=name)):
                return name in JSON_ENCODERS
            case _:
                return False

    found = [
        (node.lineno, name)
        for node in ast.walk(tree)
        if isinstance(node, ast.Call) and (name := decoder(node)) is not None and not (node.args and own(node.args[0]))
    ]
    return [f"{line}: {name}" for line, name in sorted(found)]


def test_the_json_gate_reads_what_it_is_shown() -> None:
    sample = (
        "import json\nimport json as text\nfrom pydantic_core import from_json as parse\nfrom json import loads\n"
        "json.loads(body)\ntext.load(file)\nparse(line)\nloads(stored)\nModel.model_validate_json(body)\n"
        "TypeAdapter(int).validate_json(body)\nADAPTER.validate_json(body)\njson.JSONDecoder().raw_decode(body)\n"
        "Model.model_validate_json('{}')\nADAPTER.validate_json(OTHER.dump_json(value))\njson.loads(json.dumps(value))\n"
        "parse(json_text(value))\njson.dumps(value)\ntomllib.loads(body)\nother.loads(body)\njson_value(body)\n"
    )
    assert json_reads(sample) == [
        "5: json.loads",
        "6: json.load",
        "7: pydantic_core.from_json",
        "8: json.loads",
        "9: model_validate_json",
        "10: validate_json",
        "11: validate_json",
        "12: json.JSONDecoder",
    ]


# Why a test reads JSON text itself: it is no text the package receives, and the package's reading of it is not what the test holds.
_STORED = "what the package stored, which the test holds to what it wrote"
_SENT = "what the package sent the test's peer, which the test holds to what it wrote"
_LITERAL = "the test's own JSON text, read by the model it tests"

# Each source that reads JSON text other than through `json_value`, how many times, and why. Nothing else may.
JSON_READERS: Final[dict[str, tuple[int, str]]] = {
    "src/xynolog/_printed.py": (1, "Protocol's printed tree, which only a test reads, each file as the type protocol_data names"),
    "src/xynolog/model.py": (1, "line_value, the reader of the stream's lines, which json_value reads with"),
    "src/xynolog/required.py": (1, "the required-shape table the generator wrote into the package"),
    "tests/gateway_server.py": (1, _SENT),
    "tests/test_bus_log.py": (1, "a bus-log line the package wrote"),
    "tests/test_cache_cases.py": (1, _STORED),
    "tests/test_drivers.py": (1, "the lines a conformance driver wrote"),
    "tests/test_frame_cases.py": (1, "the lines a case table's rows hold, read by the channels they name"),
    "tests/test_http_content.py": (2, _SENT),
    "tests/test_key_credential.py": (2, "the header and claims of an assertion the package signed"),
    "tests/test_live_queries.py": (3, _STORED),
    "tests/test_persisted_cases.py": (2, _STORED),
    "tests/test_registry.py": (2, _STORED),
    "tests/test_registry_http.py": (3, _STORED),
    "tests/test_sign_in.py": (2, _STORED),
    "tests/test_storage.py": (4, _STORED),
    "tests/test_types.py": (3, _LITERAL),
    "tests/test_withheld.py": (1, "the required-shape table the generator wrote into the package"),
}


def test_every_json_text_is_read_by_the_one_reader_or_is_stated() -> None:
    assert any(path == PACKAGE / "src/xynolog/model.py" for path in SOURCES), "the walk found no reader: this gate reads nothing"
    found = Counter(str(path.relative_to(PACKAGE)) for path in SOURCES for _ in json_reads(path.read_text(encoding="utf-8")))
    stated = {path: count for path, (count, _) in JSON_READERS.items()}
    assert dict(found) == stated, f"JSON text read past json_value, against what JSON_READERS states: {dict(found)}"


def test_every_restatement_of_the_oldest_python_is_requires_python() -> None:
    with (PACKAGE / "pyproject.toml").open("rb") as file:
        manifest = tomllib.load(file)
    stated = re.fullmatch(r">=(\d+)\.(\d+)", manifest["project"]["requires-python"])
    assert stated is not None, f"requires-python is {manifest['project']['requires-python']!r}, not >=X.Y"
    oldest = f"{stated[1]}.{stated[2]}"
    classified = [
        (int(version[1]), int(version[2]))
        for classifier in manifest["project"]["classifiers"]
        if (version := re.fullmatch(r"Programming Language :: Python :: (\d+)\.(\d+)", classifier))
    ]
    assert classified, "no classifier names a Python version"
    lowest = min(classified)
    assert f"{lowest[0]}.{lowest[1]}" == oldest, f"the lowest Python classifier is {lowest[0]}.{lowest[1]}, not {oldest}"
    assert manifest["tool"]["mypy"]["python_version"] == oldest, f"mypy's python_version is not {oldest}"
    assert manifest["tool"]["pyright"]["pythonVersion"] == oldest, f"pyright's pythonVersion is not {oldest}"
    readme = (PACKAGE / "README.md").read_text(encoding="utf-8")
    assert f"It requires Python {oldest} or later" in readme, f"the README does not say it requires Python {oldest} or later"
