(* The census of hand-written reads of Protocol's printed tree
   (Loaders.Printed_reads), which coverage_census.exe runs, in a checkout of a
   few seeded files: a file under an SDK's directory that opens the tree is
   refused, by file and line, once the SDK's loader writer is registered. *)

open Xynolog_codegen

let case name test = Alcotest.test_case name `Quick test

let rec make_directory path =
  if not (Sys.file_exists path) then (
    make_directory (Filename.dirname path);
    Sys.mkdir path 0o755)

let checkout files =
  let root = Filename.temp_dir "printed-reads" "" in
  List.iter
    (fun (path, text) ->
      let full = Filename.concat root path in
      make_directory (Filename.dirname full);
      Out_channel.with_open_bin full (fun out ->
          Out_channel.output_string out text))
    ((".gitignore", "target/\n") :: files);
  root

(* The printed tree's files, from Protocol's root, as the catalog names them. *)
let tree =
  [
    "specs/src/retry/cases.json";
    "specs/src/client/timing.json";
    "specs/src/components/schemas/JobType.json";
    "specs/openapi.json";
    "conformance/sdk/wire/failure-codes.json";
    "conformance/worker/cases/lifecycle.json";
  ]

let strings = Alcotest.(list string)

let refusals ?(generated = []) root registered =
  Loaders.Printed_reads.refusals ~root ~tree ~generated registered

let refused file line what =
  Printf.sprintf "%s:%d: reads a printed file %s; read it through the loader"
    file line what

let retry_test =
  ( "go/retry_test.go",
    "package xynolog\n\n\
     func TestRetry(t *testing.T) {\n\
     \tb, err := os.ReadFile(filepath.Join(\"..\", \"protocol\", \"specs\", \
     \"src\", \"retry\", \"cases.json\"))\n\
     \t_, _ = b, err\n\
     }\n" )

let go_opens_a_case_table () =
  let root = checkout [ retry_test ] in
  Alcotest.check strings "the read, once Go's writer is registered"
    [
      "go/retry_test.go:4: reads a printed file (specs/src/retry/cases.json); \
       read it through the loader";
    ]
    (refusals root [ Go ]);
  Alcotest.check strings "none while it is not" [] (refusals root [])

let another_sdk_is_not_read () =
  let root =
    checkout
      [
        retry_test;
        ("python/sdk/tests/test_retry.py", "def test_retry():\n    pass\n");
      ]
  in
  Alcotest.check strings "Python's writer holds no Go test" []
    (refusals root [ Python ])

let the_loader_is_no_read () =
  let root =
    checkout
      [
        ( "go/retry_test.go",
          "package xynolog\n\n\
           func TestRetry(t *testing.T) {\n\
           \trows := protocoldata.RetryCases(filepath.Join(\"..\", \
           \"protocol\"))\n\
           \t_ = rows\n\
           }\n" );
        ( "go/protocoldata/loader.go",
          "package protocoldata\n\n\
           func RetryCases(root string) []byte {\n\
           \tb, _ := os.ReadFile(filepath.Join(root, \"specs\", \"src\", \
           \"retry\", \"cases.json\"))\n\
           \treturn b\n\
           }\n" );
      ]
  in
  Alcotest.check strings
    "a test that names the tree's root and calls the loader" []
    (refusals ~generated:[ "go/protocoldata/loader.go" ] root [ Go ]);
  Alcotest.check strings "the loader, were it not generated"
    [ refused "go/protocoldata/loader.go" 4 "(specs/src/retry/cases.json)" ]
    (refusals root [ Go ])

let prose_is_no_read () =
  let root =
    checkout
      [
        ( "go/retry_test.go",
          "package xynolog\n\n\
           // Reads \"../protocol/specs/src/retry/cases.json\".\n\
           /*\n\
           \tos.ReadFile(\"../protocol/specs/src/retry/cases.json\")\n\
           */\n\
           func TestRetry(t *testing.T) {}\n" );
        ( "python/sdk/tests/test_retry.py",
          "\"\"\"Retry's cases.\n\n\
           Each row of \"protocol/specs/src/retry/cases.json\".\n\
           \"\"\"\n" );
      ]
  in
  Alcotest.check strings "a comment, a block of comment and a docstring" []
    (refusals root [ Go; Python ])

let prose_ends_where_it_closes () =
  let root =
    checkout
      [
        ( "go/retry_test.go",
          "package xynolog\n\n\
           var pairs = [][]int{\n\
           \t{-1, 2},\n\
           }\n\n\
           func TestRetry(t *testing.T) {\n\
           \t(*t).Helper()\n\
           \tb, _ := os.ReadFile(filepath.Join(\"..\", \"protocol\", \
           \"specs\", \"src\", \"retry\", \"cases.json\"))\n\
           \t_ = b\n\
           }\n" );
        ( "python/sdk/tests/test_retry.py",
          "TEXT = \"\"\"\n\
           a string of lines\n\
           \"\"\"\n\
           ROWS = open(\"../protocol/specs/src/retry/cases.json\").read()\n" );
        ( "swift/sdk/Tests/XynologTests/RetryTests.swift",
          "let fixture = \"\"\"\n\
          \  {\"a\": 1}\n\
          \  \"\"\"\n\
           let table = try Spec.read(\"retry/cases.json\")\n" );
      ]
  in
  Alcotest.check strings
    "the read after a string of lines, or a mark of another language"
    [
      refused "go/retry_test.go" 9 "(specs/src/retry/cases.json)";
      refused "python/sdk/tests/test_retry.py" 4 "(specs/src/retry/cases.json)";
      refused "swift/sdk/Tests/XynologTests/RetryTests.swift" 4
        "(specs/src/retry/cases.json)";
    ]
    (refusals root [ Go; Python; Swift ])

let python_reads_through_spec () =
  let root =
    checkout
      [
        ( "python/sdk/tests/spec.py",
          "from pathlib import Path\n\n\
           ROOT = Path(__file__).resolve().parents[3]\n\
           SPEC = ROOT / \"protocol\" / \"specs\" / \"src\"\n" );
        ( "python/sdk/tests/test_retry.py",
          "\"\"\"Retry's cases, under SPEC.\"\"\"\n\
           import json\n\n\
           from spec import SPEC\n\n\n\
           def test_retry():\n\
          \    rows = json.loads((SPEC / \"retry\" / \
           \"cases.json\").read_text())\n\
          \    for path in sorted(SPEC.glob(\"**/*.json\")):\n\
          \        assert path\n" );
      ]
  in
  Alcotest.check strings "SPEC, and each read through it"
    [
      refused "python/sdk/tests/spec.py" 4 "(specs/src)";
      refused "python/sdk/tests/test_retry.py" 8 "(specs/src/retry/cases.json)";
      refused "python/sdk/tests/test_retry.py" 9
        "through SPEC (python/sdk/tests/spec.py:4)";
    ]
    (refusals root [ Python ])

let rust_reads_through_a_link () =
  let root =
    checkout
      [
        ( "rust/sdk/tests/tables.rs",
          "fn client() -> std::path::PathBuf {\n\
          \    \
           std::path::Path::new(env!(\"CARGO_MANIFEST_DIR\")).join(\"specs/client\")\n\
           }\n" );
        ("README.md", "readme\n");
      ]
  in
  Unix.symlink "../../protocol/specs/src"
    (Filename.concat root "rust/sdk/specs");
  Unix.symlink "../../README.md" (Filename.concat root "rust/sdk/README.md");
  Alcotest.check strings "a directory through rust/sdk/specs"
    [ refused "rust/sdk/tests/tables.rs" 2 "(specs/src/client)" ]
    (refusals root [ Rust ])

let csharp_reads_what_msbuild_copies () =
  let tests = "csharp/sdk/tests/Xynolog.Tests/" in
  let root =
    checkout
      [
        ( tests ^ "Xynolog.Tests.csproj",
          "<Project Sdk=\"Microsoft.NET.Sdk\">\n\
          \  <ItemGroup>\n\
          \    <Content Include=\"../../../../protocol/specs/src/**/*.json\" \
           Link=\"specs/%(RecursiveDir)%(Filename)%(Extension)\" />\n\
          \  </ItemGroup>\n\
           </Project>\n" );
        ( tests ^ "RepresentationTests.cs",
          "namespace Xynolog.Tests;\n\n\
           public sealed partial class TransportTests\n\
           {\n\
          \    private static JsonDocument ReadSpec(string file) =>\n\
          \        \
           JsonDocument.Parse(File.ReadAllText(Path.Join(AppContext.BaseDirectory, \
           \"specs\", file)));\n\
           }\n" );
        ( tests ^ "TimingTests.cs",
          "namespace Xynolog.Tests;\n\n\
           public sealed partial class TransportTests\n\
           {\n\
          \    private const string Timing = \"client/timing.json\";\n\n\
          \    [Fact]\n\
          \    public void TimingReads()\n\
          \    {\n\
          \        using var table = ReadSpec(Timing);\n\
          \    }\n\
           }\n" );
        ( tests ^ "OtherTests.cs",
          "namespace Xynolog.Tests;\n\n\
           public sealed class OtherTests\n\
           {\n\
          \    private static string ReadSpec(string text) => text;\n\n\
          \    [Fact]\n\
          \    public void Reads() => Assert.Equal(\"a\", ReadSpec(\"a\"));\n\
           }\n" );
      ]
  in
  Alcotest.check strings
    "the copy, its read, and each call in the partial class"
    [
      refused (tests ^ "RepresentationTests.cs") 6 "(specs/src)";
      refused (tests ^ "TimingTests.cs") 5 "(specs/src/client/timing.json)";
      refused (tests ^ "TimingTests.cs") 10
        ("through TransportTests.ReadSpec (" ^ tests
       ^ "RepresentationTests.cs:5)");
      refused (tests ^ "Xynolog.Tests.csproj") 3 "(specs/src)";
    ]
    (refusals root [ Csharp ])

let kotlin_reads_through_a_function_beside_a_value () =
  let dir = "kotlin/sdk/src/test/kotlin/xynolog/" in
  let root =
    checkout
      [
        ( dir ^ "Spec.kt",
          "package xynolog\n\n\
           import java.nio.file.Path\n\n\
           object Spec {\n\
          \    val src: Path = Path.of(\"../../protocol/specs/src\")\n\n\
          \    fun read(file: String): String = \
           src.resolve(file).toFile().readText()\n\
           }\n" );
        ( dir ^ "RetryTest.kt",
          "package xynolog\n\n\
           class RetryTest {\n\
          \    @Test\n\
          \    fun rows() {\n\
          \        val rows = Spec.read(\"retry/cases.json\")\n\
          \        val timing = Spec.read(\"client/\" + name + \".json\")\n\
          \    }\n\
           }\n" );
      ]
  in
  Alcotest.check strings "the value, the function that reads it, and its calls"
    [
      refused (dir ^ "RetryTest.kt") 6 "(specs/src/retry/cases.json)";
      refused (dir ^ "RetryTest.kt") 7
        ("through Spec.read (" ^ dir ^ "Spec.kt:8)");
      refused (dir ^ "Spec.kt") 6 "(specs/src)";
      refused (dir ^ "Spec.kt") 8 ("through Spec.src (" ^ dir ^ "Spec.kt:6)");
    ]
    (refusals root [ Kotlin ])

let a_test_names_the_case_data () =
  let root =
    checkout
      [
        ( "ocaml/sdk/test/retry.ml",
          "(* Protocol_cases.Retry_cases's rows. *)\n\
           let rows = Protocol_cases.Retry_cases.rows\n\
           let more = Protocol_cases.Retry_cases_more.rows\n" );
      ]
  in
  Alcotest.(check (list (triple string int string)))
    "each line that names a module, outside prose"
    [ ("ocaml/sdk/test/retry.ml", 2, "Protocol_cases.Retry_cases") ]
    (Loaders.Printed_reads.naming ~root ~generated:[] Ocaml
       [ "Protocol_cases.Retry_cases" ])

let () =
  Alcotest.run "printed_reads"
    [
      ( "refusals",
        [
          case "a Go test opens a case table" go_opens_a_case_table;
          case "another SDK's writer holds no Go test" another_sdk_is_not_read;
          case "a test that calls the loader reads nothing"
            the_loader_is_no_read;
          case "prose reads nothing" prose_is_no_read;
          case "prose ends where it closes" prose_ends_where_it_closes;
          case "Python reads through SPEC" python_reads_through_spec;
          case "Rust reads through its link" rust_reads_through_a_link;
          case "C# reads what MSBuild copies" csharp_reads_what_msbuild_copies;
          case "Kotlin reads through a function beside a value"
            kotlin_reads_through_a_function_beside_a_value;
        ] );
      ( "case data",
        [ case "a test names its module" a_test_names_the_case_data ] );
    ]
