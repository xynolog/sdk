(* Generated from protocol/specs/src/identifiers/kinds.json and the kinds' required shapes; do not edit.
   Regenerate: make generate (codegen/lib/identifiers/ocaml.ml) *)

let () =
  Alcotest.check Alcotest.bool "ResourceId: as the knowledge base mints one"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Resource_id.of_string
          "5bcd259ab1464cf68a556bbad21f513f"));
  Alcotest.check Alcotest.bool
    "ResourceId: the scope events about the knowledge base itself are logged \
     under"
    true
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "__system__"));
  Alcotest.check Alcotest.bool
    "ResourceId: how an id is made is not part of the rule" true
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "res-one"));
  Alcotest.check Alcotest.bool "ResourceId: 128 characters" true
    (Result.is_ok
       (Xynolog.Identifiers.Resource_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "ResourceId: an id names something" false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string ""));
  Alcotest.check Alcotest.bool
    "ResourceId: an id is one name in a file system, and this one names the \
     directory above"
    false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string ".."));
  Alcotest.check Alcotest.bool "ResourceId: and this one the directory itself"
    false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "."));
  Alcotest.check Alcotest.bool
    "ResourceId: no `.` at all: a store appends an extension to an id to name \
     a file"
    false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "a.json"));
  Alcotest.check Alcotest.bool "ResourceId: an id is one segment of a path"
    false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "a/b"));
  Alcotest.check Alcotest.bool "ResourceId: on any file system" false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "a\\b"));
  Alcotest.check Alcotest.bool
    "ResourceId: a URI is not an id: the id is its last segment" false
    (Result.is_ok
       (Xynolog.Identifiers.Resource_id.of_string
          "https://kb.example/resources/5bcd259ab1464cf68a556bbad21f513f"));
  Alcotest.check Alcotest.bool "ResourceId: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "a b"));
  Alcotest.check Alcotest.bool
    "ResourceId: a line end is whitespace too, at the end as anywhere" false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "abc\n"));
  Alcotest.check Alcotest.bool
    "ResourceId: nothing that needs encoding, and nothing already encoded" false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "a%2Fb"));
  Alcotest.check Alcotest.bool "ResourceId: nothing a URL reads as its own"
    false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "a?b"));
  Alcotest.check Alcotest.bool "ResourceId: nothing a URL reads as its own"
    false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "a#b"));
  Alcotest.check Alcotest.bool
    "ResourceId: ASCII only: one spelling, on every file system" false
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "na\195\175ve"));
  Alcotest.check Alcotest.bool
    "ResourceId: 129 characters: a file's name has a limit, and an id is well \
     inside it"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Resource_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "AnnotationId: as the knowledge base mints one"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Annotation_id.of_string
          "5bcd259ab1464cf68a556bbad21f513f"));
  Alcotest.check Alcotest.bool
    "AnnotationId: how an id is made is not part of the rule" true
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a-1"));
  Alcotest.check Alcotest.bool "AnnotationId: 128 characters" true
    (Result.is_ok
       (Xynolog.Identifiers.Annotation_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "AnnotationId: an id names something" false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string ""));
  Alcotest.check Alcotest.bool
    "AnnotationId: an id is one name in a file system, and this one names the \
     directory above"
    false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string ".."));
  Alcotest.check Alcotest.bool "AnnotationId: and this one the directory itself"
    false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "."));
  Alcotest.check Alcotest.bool
    "AnnotationId: no `.` at all: a store appends an extension to an id to \
     name a file"
    false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a.json"));
  Alcotest.check Alcotest.bool "AnnotationId: an id is one segment of a path"
    false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a/b"));
  Alcotest.check Alcotest.bool "AnnotationId: on any file system" false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a\\b"));
  Alcotest.check Alcotest.bool
    "AnnotationId: a URI is not an id: the id is its last segment" false
    (Result.is_ok
       (Xynolog.Identifiers.Annotation_id.of_string
          "https://kb.example/resources/5bcd259ab1464cf68a556bbad21f513f"));
  Alcotest.check Alcotest.bool "AnnotationId: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a b"));
  Alcotest.check Alcotest.bool
    "AnnotationId: a line end is whitespace too, at the end as anywhere" false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "abc\n"));
  Alcotest.check Alcotest.bool
    "AnnotationId: nothing that needs encoding, and nothing already encoded"
    false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a%2Fb"));
  Alcotest.check Alcotest.bool "AnnotationId: nothing a URL reads as its own"
    false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a?b"));
  Alcotest.check Alcotest.bool "AnnotationId: nothing a URL reads as its own"
    false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "a#b"));
  Alcotest.check Alcotest.bool
    "AnnotationId: ASCII only: one spelling, on every file system" false
    (Result.is_ok (Xynolog.Identifiers.Annotation_id.of_string "na\195\175ve"));
  Alcotest.check Alcotest.bool
    "AnnotationId: 129 characters: a file's name has a limit, and an id is \
     well inside it"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Annotation_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "JobId: as the dispatcher mints one" true
    (Result.is_ok
       (Xynolog.Identifiers.Job_id.of_string
          "job-5bcd259ab1464cf68a556bbad21f513f"));
  Alcotest.check Alcotest.bool
    "JobId: how an id is made is not part of the rule" true
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "job-1"));
  Alcotest.check Alcotest.bool "JobId: 128 characters" true
    (Result.is_ok
       (Xynolog.Identifiers.Job_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "JobId: an id names something" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string ""));
  Alcotest.check Alcotest.bool
    "JobId: an id is one name in a file system, and this one names the \
     directory above"
    false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string ".."));
  Alcotest.check Alcotest.bool "JobId: and this one the directory itself" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "."));
  Alcotest.check Alcotest.bool
    "JobId: no `.` at all: a store appends an extension to an id to name a file"
    false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "a.json"));
  Alcotest.check Alcotest.bool "JobId: an id is one segment of a path" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "a/b"));
  Alcotest.check Alcotest.bool "JobId: on any file system" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "a\\b"));
  Alcotest.check Alcotest.bool
    "JobId: a URI is not an id: the id is its last segment" false
    (Result.is_ok
       (Xynolog.Identifiers.Job_id.of_string
          "https://kb.example/resources/5bcd259ab1464cf68a556bbad21f513f"));
  Alcotest.check Alcotest.bool "JobId: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "a b"));
  Alcotest.check Alcotest.bool
    "JobId: a line end is whitespace too, at the end as anywhere" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "abc\n"));
  Alcotest.check Alcotest.bool
    "JobId: nothing that needs encoding, and nothing already encoded" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "a%2Fb"));
  Alcotest.check Alcotest.bool "JobId: nothing a URL reads as its own" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "a?b"));
  Alcotest.check Alcotest.bool "JobId: nothing a URL reads as its own" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "a#b"));
  Alcotest.check Alcotest.bool
    "JobId: ASCII only: one spelling, on every file system" false
    (Result.is_ok (Xynolog.Identifiers.Job_id.of_string "na\195\175ve"));
  Alcotest.check Alcotest.bool
    "JobId: 129 characters: a file's name has a limit, and an id is well \
     inside it"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Job_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "UserId: a person" true
    (Result.is_ok
       (Xynolog.Identifiers.User_id.of_string "did:web:kb.example:users:alice"));
  Alcotest.check Alcotest.bool "UserId: a software agent" true
    (Result.is_ok
       (Xynolog.Identifiers.User_id.of_string
          "did:web:kb.example:agents:xynolog-worker"));
  Alcotest.check Alcotest.bool
    "UserId: a domain with a port, and a subject, both percent-encoded" true
    (Result.is_ok
       (Xynolog.Identifiers.User_id.of_string
          "did:web:localhost%3A4000:users:a%40b.example"));
  Alcotest.check Alcotest.bool
    "UserId: a subject is the issuer's, and its encoding leaves these as they \
     are"
    true
    (Result.is_ok
       (Xynolog.Identifiers.User_id.of_string
          "did:web:kb.example:users:o'brien!"));
  Alcotest.check Alcotest.bool "UserId: an id names someone" false
    (Result.is_ok (Xynolog.Identifiers.User_id.of_string ""));
  Alcotest.check Alcotest.bool "UserId: a name is not an identity" false
    (Result.is_ok (Xynolog.Identifiers.User_id.of_string "alice"));
  Alcotest.check Alcotest.bool "UserId: nor is an address" false
    (Result.is_ok (Xynolog.Identifiers.User_id.of_string "alice@kb.example"));
  Alcotest.check Alcotest.bool "UserId: nor is a row in a table" false
    (Result.is_ok (Xynolog.Identifiers.User_id.of_string "user-123"));
  Alcotest.check Alcotest.bool "UserId: a DID names something" false
    (Result.is_ok (Xynolog.Identifiers.User_id.of_string "did:"));
  Alcotest.check Alcotest.bool "UserId: no whitespace" false
    (Result.is_ok
       (Xynolog.Identifiers.User_id.of_string "did:web:kb.example:users:a b"));
  Alcotest.check Alcotest.bool "UserId: a line end is whitespace too" false
    (Result.is_ok
       (Xynolog.Identifiers.User_id.of_string "did:web:kb.example:users:alice\n"));
  Alcotest.check Alcotest.bool "UserId: no whitespace, before it either" false
    (Result.is_ok
       (Xynolog.Identifiers.User_id.of_string " did:web:kb.example:users:alice"));
  Alcotest.check Alcotest.bool "KbDid: as xynolog init writes a domain" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:test-kb"));
  Alcotest.check Alcotest.bool "KbDid: a bare domain" true
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:kb.example"));
  Alcotest.check Alcotest.bool "KbDid: a domain with a port, percent-encoded"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:localhost%3A4000"));
  Alcotest.check Alcotest.bool "KbDid: a DID names something" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string ""));
  Alcotest.check Alcotest.bool "KbDid: and names it by a domain" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:"));
  Alcotest.check Alcotest.bool "KbDid: a domain is not its DID" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "kb.example"));
  Alcotest.check Alcotest.bool "KbDid: nor is the resource its tokens carry"
    false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "https://kb.example"));
  Alcotest.check Alcotest.bool "KbDid: a knowledge base is named by did:web"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string
          "did:key:z6MkhaXgBZDvotDkL5257faiztiGiC2QtKLGpbnnEGta2doK"));
  Alcotest.check Alcotest.bool "KbDid: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:kb example"));
  Alcotest.check Alcotest.bool "KbDid: a line end is whitespace too" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:kb.example\n"));
  ()
