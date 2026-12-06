"""Hold the sources' JSON reads to the one reader, then compile real external consumers, including invalid programs, with the pinned GHC.

Every JSON text the SDK reads, received or stored, is read by
Xynolog.Internal.ReadJson. A reader of JSON text aeson exports, called
anywhere else in the library, the conformance drivers or the tests, is one
JSON_READERS states, with why; one a source no longer calls fails as one it
newly calls does.
"""

import re
import subprocess
import tempfile
from collections import Counter
from pathlib import Path

_DECODES = {
    *(f"{kind}{form}" for kind in ("decode", "eitherDecode", "throwDecode") for form in ("", "'", "Strict", "Strict'", "StrictText")),
    *(f"{kind}FileStrict{prime}" for kind in ("decode", "eitherDecode") for prime in ("", "'")),
}
# aeson's readers of JSON text, by the module that exports them.
JSON_DECODERS: dict[str, set[str]] = {
    "Data.Aeson": _DECODES,
    "Data.Aeson.Decoding": _DECODES | {"toEitherValue"},
    "Data.Aeson.Decoding.ByteString": {"bsToTokens"},
    "Data.Aeson.Decoding.ByteString.Lazy": {"lbsToTokens"},
    "Data.Aeson.Decoding.Text": {"textToTokens"},
    "Data.Aeson.Parser": {"json", "json'", "value", "value'", "jsonEOF", "jsonEOF'", "decodeWith", "decodeStrictWith", "eitherDecodeWith"},
}
COMMENT = re.compile(r"(?s:\{-.*?-\})|(?<![!#$%&*+./<=>?@\\^|~:-])--+(?![!#$%&*+./<=>?@\\^|~:])[^\n]*")
IMPORT = re.compile(
    r"^import\s+(?P<qualified>qualified\s+)?(?P<module>[A-Z][\w.]*)(?P<postqualified>\s+qualified)?(?:\s+as\s+(?P<alias>[A-Z][\w.]*))?"
    r"(?P<hiding>\s+hiding)?\s*(?P<listed>\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\))?",
    re.MULTILINE,
)


def json_reads(source: str) -> list[str]:
    """Each call in `source` of a reader of JSON text aeson exports, as the name it is called by.

    A reader is called by the name its import brings into scope: unqualified
    as its list or hiding says, and qualified by its module's alias. One
    handed a string literal reads text the source itself holds, and is none.
    """
    code = COMMENT.sub("", source)
    body = IMPORT.sub("", code)
    called: list[str] = []
    for found in IMPORT.finditer(code):
        module: str = found.group("module")
        listed: str = found.group("listed") or ""
        decoders = JSON_DECODERS.get(module, set())
        named = set(re.findall(r"(?<![\w'])[a-z_][\w']*", listed))
        if found.group("qualified") or found.group("postqualified"):
            unqualified: set[str] = set()
        elif found.group("hiding"):
            unqualified = decoders - named
        elif listed:
            unqualified = decoders & named
        else:
            unqualified = decoders
        alias: str = found.group("alias") or module
        for name in [*unqualified, *(f"{alias}.{name}" for name in decoders)]:
            calls = re.findall(rf"(?<![\w'.]){re.escape(name)}(?![\w'])(?!\s*\")", body)
            called += [name] * len(calls)
    return called


SAMPLE = """import Data.Aeson (Value, eitherDecodeStrict')
import Data.Aeson hiding (decode)
import Data.Aeson qualified as A
import qualified Data.Aeson.Decoding.ByteString as Tokens
import Data.ByteString.Base64 qualified as Base64
x = eitherDecodeStrict' line -- decode line
y = A.eitherDecode body <> Base64.decode body <> decode body <> Tokens.bsToTokens line
z = eitherDecodeStrict' "{}" <> A.encode value
{- eitherDecodeStrict' body -}
"""
if sorted(json_reads(SAMPLE)) != sorted(["eitherDecodeStrict'", "eitherDecodeStrict'", "A.eitherDecode", "Tokens.bsToTokens"]):
    raise AssertionError(f"the JSON census misreads its sample: {json_reads(SAMPLE)}")
# Why a test reads JSON text itself: it is no text the SDK receives, and the SDK's reading of it is not what the test holds.
_CASES = "Protocol's case tables and conformance cases, the test's fixtures"
_STORED = "what the SDK stored, which the test holds to what it wrote"
_SENT = "what the SDK sent the test's peer, which the test holds to what it wrote"
_LOG = "a bus-log line the SDK wrote"
_SHAPES = "the required-shape table the generator wrote into the SDK"
# Each source that reads JSON text other than through Xynolog.Internal.ReadJson, how many times, and why. Nothing else may.
JSON_READERS: dict[str, tuple[int, str]] = {
    "internal/Xynolog/Internal/ReadJson.hs": (3, "the reader, and its scan's reading of a member's name"),
    "internal/Xynolog/Internal/Required.hs": (1, _SHAPES),
    "test/ActorCases.hs": (1, _CASES),
    "test/AnnotationCases.hs": (1, _CASES),
    "test/AnswerCases.hs": (1, _CASES),
    "test/BinaryCases.hs": (1, _CASES),
    "test/BusCases.hs": (1, _CASES),
    "test/BusLogCases.hs": (2, f"{_CASES}; {_LOG}"),
    "test/CacheDocumentCases.hs": (2, f"{_CASES}; {_STORED}"),
    "test/ClientAssertionCases.hs": (3, f"{_CASES}; the header and claims of an assertion the SDK signed"),
    "test/ClockCases.hs": (1, _CASES),
    "test/DeriveViewsCases.hs": (1, _CASES),
    "test/FlowCases.hs": (1, _CASES),
    "test/FrameCases.hs": (1, _CASES),
    "test/GatewayCases.hs": (1, _CASES),
    "test/GatewayStage.hs": (1, _SENT),
    "test/HeldCases.hs": (1, _CASES),
    "test/HttpCases.hs": (3, f"{_LOG}; the state the test's own peer reports"),
    "test/IdentityCases.hs": (1, _CASES),
    "test/IssuerCases.hs": (2, f"{_STORED}; the claims of an assertion the SDK signed"),
    "test/Main.hs": (3, _CASES),
    "test/NumberCases.hs": (1, _CASES),
    "test/OpenResourceCases.hs": (2, f"{_CASES}; {_STORED}"),
    "test/PersistedCases.hs": (2, f"{_CASES}, and its tokens, for the order its rows are written in"),
    "test/PersistenceCases.hs": (1, _STORED),
    "test/RefreshCases.hs": (1, _CASES),
    "test/RegistryCases.hs": (1, _CASES),
    "test/RegistryErrorsCases.hs": (1, _CASES),
    "test/ResourceCases.hs": (1, _CASES),
    "test/SessionCases.hs": (1, _CASES),
    "test/ShapeCases.hs": (2, _CASES),
    "test/SignInStoreCases.hs": (1, f"{_CASES}; {_STORED}"),
    "test/StateUnitCases.hs": (1, _CASES),
    "test/SurfaceCases.hs": (1, f"{_CASES}, and the SDK's public-API inventory"),
    "test/TableSamples.hs": (1, _SHAPES),
    "test/TextCases.hs": (1, _CASES),
    "test/TokenStorageCases.hs": (1, _CASES),
    "test/WorkerCases.hs": (1, _CASES),
}
SOURCES = sorted(path for top in ("src", "internal", "conformance", "test", "generated") for path in Path(top).rglob("*.hs"))
found = Counter(str(path) for path in SOURCES for _ in json_reads(path.read_text(encoding="utf-8")))
if "internal/Xynolog/Internal/ReadJson.hs" not in found:
    raise AssertionError("the JSON census found no reader: it reads nothing")
stated = {path: count for path, (count, _) in JSON_READERS.items()}
if dict(found) != stated:
    raise AssertionError(
        f"JSON text read past readJson, against what JSON_READERS states: {sorted(set(found.items()) ^ set(stated.items()))}"
    )
print(f"PASS SDK JSON reads: {len(SOURCES)} sources, each read the reader's or stated", flush=True)

with tempfile.TemporaryDirectory() as output:
    command = [
        "cabal",
        "exec",
        "--",
        "ghc",
        "-fno-code",
        "-package",
        "xynolog",
        "-XGHC2021",
        "-Wall",
        "-Werror",
        "-outputdir",
        output,
    ]
    subprocess.run([*command, "test/refusals/Valid.hs"], check=True, timeout=30)
    expected = {
        "WrongPayload": "GHC-83865",
        "MissingScope": "GHC-83865",
        "UncheckedIdentifier": "GHC-01928",
        "CoercedIdentifier": "constructor",
        "CrossIdentifier": "GHC-83865",
        "RecordIdentifier": "GHC-22385",
        "IncompleteErrorCode": "non-exhaustive",
        "BusWrongPayload": "GHC-83865",
        "BusMissingScope": "GHC-83865",
        "WritableState": "does not export",
        "TransportInputCoercion": "constructor",
        "HttpPoolCoercion": "constructor",
        "WrongHttpAnswer": "GHC-83865",
        "DelegateWrongResult": "GHC-83865",
        "WorkerWrongResult": "GHC-83865",
        "ClientRecordUpdate": "GHC-22385",
        "IncompleteCacheState": "non-exhaustive",
        "IncompleteFrameRefusalReason": "non-exhaustive",
        "PersisterValue": "Held Value",
        "ByteSourceSelector": "suppressed by NoFieldSelectors",
        "ServiceTextShort": "GHC-83865",
    }
    actual = {path.stem for path in Path("test/refusals").glob("*.hs")}
    if actual != set(expected) | {"Valid"}:
        raise AssertionError(f"external compiler cases differ from their runner: {actual ^ (set(expected) | {'Valid'})}")
    for name, diagnostic in expected.items():
        result = subprocess.run(
            [*command, f"test/refusals/{name}.hs"],
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=30,
        )
        if result.returncode == 0 or diagnostic not in result.stdout:
            raise AssertionError(f"{name}: wrong compilation result\n{result.stdout}")
        print(f"PASS SDK external compile refusal: {name}", flush=True)
    examples = re.findall(r"```haskell\n(.*?)\n```", Path("README.md").read_text(), re.DOTALL)
    if not examples:
        raise AssertionError("SDK README declares no Haskell examples")
    for index, source in enumerate(examples):
        path = Path(output) / f"ReadmeExample{index}.hs"
        path.write_text(source + "\n")
        subprocess.run([*command, str(path)], check=True, timeout=30)
        print(f"PASS SDK README example {index + 1}", flush=True)
