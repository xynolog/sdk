(* Generated from protocol/specs/src/identifiers/kinds.json and the kinds' required shapes; do not edit.
   Regenerate: make generate (codegen/lib/identifiers/ocaml.ml) *)

let () =
  Alcotest.check Alcotest.bool "ResourceId: as the knowledge base mints one"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Resource_id.of_string
          "5bcd259ab1464cf68a556bbad21f513f"));
  Alcotest.check Alcotest.bool
    "ResourceId: `_` is a letter like any other, at either end too" true
    (Result.is_ok (Xynolog.Identifiers.Resource_id.of_string "_res_one"));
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
  Alcotest.check Alcotest.bool
    "PrincipalDid: a person's, as the gateway writes one" true
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:kb:users:ada"));
  Alcotest.check Alcotest.bool "PrincipalDid: an agent's" true
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:kb:agents:xynolog-worker"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: a domain with a port, and a subject, both percent-encoded"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:localhost%3A4000:users:ada%40example.org"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: the punctuation encodeURIComponent leaves is written as \
     itself"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:a-b_c.d!e~f*g'h(i)j"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: a subject is the issuer's, whatever it is" true
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:."));
  Alcotest.check Alcotest.bool
    "PrincipalDid: the last two parts say who, and a domain's part may be \
     either word"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:ada:agents:ada"));
  Alcotest.check Alcotest.bool "PrincipalDid: as many escapes as a name needs"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5"));
  Alcotest.check Alcotest.bool "PrincipalDid: an id names somebody" false
    (Result.is_ok (Xynolog.Identifiers.Principal_did.of_string ""));
  Alcotest.check Alcotest.bool "PrincipalDid: a name is not an identity" false
    (Result.is_ok (Xynolog.Identifiers.Principal_did.of_string "ada"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: a knowledge base's own names nobody it keeps a log of" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string "did:web:example.org:kb"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: a principal is a person or an agent" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:groups:ada"));
  Alcotest.check Alcotest.bool "PrincipalDid: of a knowledge base" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string "did:web:users:ada"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: a principal's DID is of the method `web`" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string "did:key:users:ada"));
  Alcotest.check Alcotest.bool "PrincipalDid: a subject says who" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string "did:web:example.org:users:"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: a `:` in a subject is escaped, so it splits nothing" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:google-oauth2:104859221"));
  Alcotest.check Alcotest.bool "PrincipalDid: and so is a `/`" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:tenant/ada"));
  Alcotest.check Alcotest.bool "PrincipalDid: and an `@`" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:ada@example.org"));
  Alcotest.check Alcotest.bool "PrincipalDid: and what a URL reads as its own"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:ada?name"));
  Alcotest.check Alcotest.bool "PrincipalDid: and a space" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:a b"));
  Alcotest.check Alcotest.bool "PrincipalDid: and a character outside ASCII"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:jos\195\169"));
  Alcotest.check Alcotest.bool "PrincipalDid: in upper case: one spelling" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:jos%c3%a9"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: and what is written as itself is never escaped" false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:a%7Eb"));
  Alcotest.check Alcotest.bool "PrincipalDid: a `%` begins an escape, or is one"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:100%"));
  Alcotest.check Alcotest.bool
    "PrincipalDid: its domain is a knowledge base's, with its one spelling"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:%6Bb:users:ada"));
  Alcotest.check Alcotest.bool "PrincipalDid: a line end is no part of one"
    false
    (Result.is_ok
       (Xynolog.Identifiers.Principal_did.of_string
          "did:web:example.org:users:ada\n"));
  Alcotest.check Alcotest.bool "KbDid: as xynolog init writes a domain" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:test-kb"));
  Alcotest.check Alcotest.bool "KbDid: a bare domain" true
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:kb.example"));
  Alcotest.check Alcotest.bool "KbDid: a domain with a port, percent-encoded"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:localhost%3A4000"));
  Alcotest.check Alcotest.bool "KbDid: a domain of several parts" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:group:deep-kb"));
  Alcotest.check Alcotest.bool "KbDid: a DID keeps its case" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:Example.ORG:My_KB"));
  Alcotest.check Alcotest.bool
    "KbDid: a character outside ASCII, percent-encoded" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:b%C3%BCcher.example"));
  Alcotest.check Alcotest.bool
    "KbDid: one that a URL reads as its own, which its escape keeps from being \
     read so"
    true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:a%2Fb%3Fc%23d"));
  Alcotest.check Alcotest.bool
    "KbDid: an escaped `%`, which is not unescaped again" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:%2572esearch"));
  Alcotest.check Alcotest.bool
    "KbDid: a part that begins with a dot, and one of three" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:.kb:..."));
  Alcotest.check Alcotest.bool "KbDid: as many escapes as a name needs" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string
          "did:web:example.org:%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5%E7%9F%A5"));
  Alcotest.check Alcotest.bool "KbDid: as many parts as a domain has" true
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string
          "did:web:example.org:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a:a"));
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
  Alcotest.check Alcotest.bool "KbDid: a method's name is lower case" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:WEB:kb.example"));
  Alcotest.check Alcotest.bool "KbDid: no part of a domain is empty" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org::kb"));
  Alcotest.check Alcotest.bool "KbDid: nor is the last" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:"));
  Alcotest.check Alcotest.bool "KbDid: nor the first" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web::kb"));
  Alcotest.check Alcotest.bool
    "KbDid: nor is one `..`, which a path takes as a step" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:.."));
  Alcotest.check Alcotest.bool "KbDid: nor `.`, the host among them" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:."));
  Alcotest.check Alcotest.bool "KbDid: a DID has no path" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org/kb"));
  Alcotest.check Alcotest.bool "KbDid: nor a query" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org?kb"));
  Alcotest.check Alcotest.bool "KbDid: nor a fragment" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org#kb"));
  Alcotest.check Alcotest.bool "KbDid: nor a user before its host" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:a@b"));
  Alcotest.check Alcotest.bool "KbDid: nor an address in brackets" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:[::1]"));
  Alcotest.check Alcotest.bool
    "KbDid: nor any other punctuation, which it percent-encodes" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:kb.example:a,b=c"));
  Alcotest.check Alcotest.bool
    "KbDid: a character outside ASCII is percent-encoded" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:b\195\188cher.example"));
  Alcotest.check Alcotest.bool
    "KbDid: an escape's digits are upper case: a DID has one spelling" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:localhost%3a4000"));
  Alcotest.check Alcotest.bool
    "KbDid: a letter is written as itself, and never escaped" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:%72esearch"));
  Alcotest.check Alcotest.bool "KbDid: a digit too" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:kb%31.example"));
  Alcotest.check Alcotest.bool "KbDid: a `.` too" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:kb%2Eexample"));
  Alcotest.check Alcotest.bool "KbDid: a `-` too" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:my%2Dkb"));
  Alcotest.check Alcotest.bool "KbDid: a `_` too" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:my%5Fkb"));
  Alcotest.check Alcotest.bool "KbDid: a DID holds no `~`" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:a~b"));
  Alcotest.check Alcotest.bool
    "KbDid: nor one escaped, which a URL library may unescape" false
    (Result.is_ok
       (Xynolog.Identifiers.Kb_did.of_string "did:web:example.org:a%7Eb"));
  Alcotest.check Alcotest.bool "KbDid: `%` begins two hexadecimal digits" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:a%zz"));
  Alcotest.check Alcotest.bool "KbDid: two, and not one" false
    (Result.is_ok (Xynolog.Identifiers.Kb_did.of_string "did:web:a%2"));
  Alcotest.check Alcotest.bool "ConversationId: a UUID is one" true
    (Result.is_ok
       (Xynolog.Identifiers.Conversation_id.of_string
          "0b7c4a52-9d1e-4f63-8a57-2f1f0c6f7e3d"));
  Alcotest.check Alcotest.bool
    "ConversationId: whoever begins a conversation chooses its id" true
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "_c-1"));
  Alcotest.check Alcotest.bool
    "ConversationId: it may begin with a name Windows keeps for itself" true
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "con-2"));
  Alcotest.check Alcotest.bool
    "ConversationId: or with a port's, and have more digits" true
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "com10"));
  Alcotest.check Alcotest.bool
    "ConversationId: Windows keeps `com1` to `com9`, and not this" true
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "com0"));
  Alcotest.check Alcotest.bool "ConversationId: 128 characters" true
    (Result.is_ok
       (Xynolog.Identifiers.Conversation_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "ConversationId: an id names something" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string ""));
  Alcotest.check Alcotest.bool
    "ConversationId: a conversation is a folder named by its id, and this \
     names the one above"
    false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string ".."));
  Alcotest.check Alcotest.bool
    "ConversationId: no capital: where the file system ignores case, the \
     folders of `C-1` and `c-1` are one"
    false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "C-1"));
  Alcotest.check Alcotest.bool
    "ConversationId: Windows keeps this name for itself, and checks out no \
     folder of it"
    false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "con"));
  Alcotest.check Alcotest.bool "ConversationId: nor of this one" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "aux"));
  Alcotest.check Alcotest.bool "ConversationId: nor of this" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "nul"));
  Alcotest.check Alcotest.bool "ConversationId: nor of this" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "prn"));
  Alcotest.check Alcotest.bool "ConversationId: nor of a port's, from `com1`"
    false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "com1"));
  Alcotest.check Alcotest.bool "ConversationId: to `com9`" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "com9"));
  Alcotest.check Alcotest.bool "ConversationId: and from `lpt1`" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "lpt1"));
  Alcotest.check Alcotest.bool "ConversationId: to `lpt9`" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "lpt9"));
  Alcotest.check Alcotest.bool
    "ConversationId: Git for Windows checks out no folder of this name" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "lpt0"));
  Alcotest.check Alcotest.bool "ConversationId: no `.` at all" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "a.json"));
  Alcotest.check Alcotest.bool "ConversationId: an id is one segment of a path"
    false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "a/b"));
  Alcotest.check Alcotest.bool "ConversationId: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "a b"));
  Alcotest.check Alcotest.bool "ConversationId: a line end is whitespace too"
    false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "abc\n"));
  Alcotest.check Alcotest.bool "ConversationId: nothing already encoded" false
    (Result.is_ok (Xynolog.Identifiers.Conversation_id.of_string "a%2Fb"));
  Alcotest.check Alcotest.bool "ConversationId: ASCII only: one spelling" false
    (Result.is_ok
       (Xynolog.Identifiers.Conversation_id.of_string "na\195\175ve"));
  Alcotest.check Alcotest.bool "ConversationId: 129 characters" false
    (Result.is_ok
       (Xynolog.Identifiers.Conversation_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "TurnId: a UUID is one" true
    (Result.is_ok
       (Xynolog.Identifiers.Turn_id.of_string
          "0b7c4a52-9d1e-4f63-8a57-2f1f0c6f7e3d"));
  Alcotest.check Alcotest.bool
    "TurnId: it names no folder, so it may have a capital" true
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "T-1"));
  Alcotest.check Alcotest.bool
    "TurnId: a turn's id is its own within its conversation, so a number will \
     do"
    true
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "1"));
  Alcotest.check Alcotest.bool "TurnId: 128 characters" true
    (Result.is_ok
       (Xynolog.Identifiers.Turn_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "TurnId: an id names something" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string ""));
  Alcotest.check Alcotest.bool
    "TurnId: an id is one segment of a path, and this one is a step up" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string ".."));
  Alcotest.check Alcotest.bool "TurnId: no `.` at all" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "a.json"));
  Alcotest.check Alcotest.bool "TurnId: an id is one segment of a path" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "a/b"));
  Alcotest.check Alcotest.bool "TurnId: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "a b"));
  Alcotest.check Alcotest.bool "TurnId: a line end is whitespace too" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "abc\n"));
  Alcotest.check Alcotest.bool "TurnId: nothing already encoded" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "a%2Fb"));
  Alcotest.check Alcotest.bool "TurnId: ASCII only: one spelling" false
    (Result.is_ok (Xynolog.Identifiers.Turn_id.of_string "na\195\175ve"));
  Alcotest.check Alcotest.bool "TurnId: 129 characters" false
    (Result.is_ok
       (Xynolog.Identifiers.Turn_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "RunId: a UUID is one" true
    (Result.is_ok
       (Xynolog.Identifiers.Run_id.of_string
          "0b7c4a52-9d1e-4f63-8a57-2f1f0c6f7e3d"));
  Alcotest.check Alcotest.bool
    "RunId: a run's id is its own within its conversation" true
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string "run_1"));
  Alcotest.check Alcotest.bool "RunId: 128 characters" true
    (Result.is_ok
       (Xynolog.Identifiers.Run_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "RunId: an id names something" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string ""));
  Alcotest.check Alcotest.bool
    "RunId: an id is one segment of a path, and this one is a step up" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string ".."));
  Alcotest.check Alcotest.bool "RunId: no `.` at all" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string "a.json"));
  Alcotest.check Alcotest.bool "RunId: an id is one segment of a path" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string "a/b"));
  Alcotest.check Alcotest.bool "RunId: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string "a b"));
  Alcotest.check Alcotest.bool "RunId: a line end is whitespace too" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string "abc\n"));
  Alcotest.check Alcotest.bool "RunId: nothing already encoded" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string "a%2Fb"));
  Alcotest.check Alcotest.bool "RunId: ASCII only: one spelling" false
    (Result.is_ok (Xynolog.Identifiers.Run_id.of_string "na\195\175ve"));
  Alcotest.check Alcotest.bool "RunId: 129 characters" false
    (Result.is_ok
       (Xynolog.Identifiers.Run_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "CallId: a UUID is one" true
    (Result.is_ok
       (Xynolog.Identifiers.Call_id.of_string
          "0b7c4a52-9d1e-4f63-8a57-2f1f0c6f7e3d"));
  Alcotest.check Alcotest.bool
    "CallId: a model's own id for a call, where it is of this form" true
    (Result.is_ok
       (Xynolog.Identifiers.Call_id.of_string "toolu_01A09q90qw90lq917835lq9"));
  Alcotest.check Alcotest.bool "CallId: 128 characters" true
    (Result.is_ok
       (Xynolog.Identifiers.Call_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  Alcotest.check Alcotest.bool "CallId: an id names something" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string ""));
  Alcotest.check Alcotest.bool "CallId: no `.`, however many" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string ".."));
  Alcotest.check Alcotest.bool "CallId: no `.` at all" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string "a.json"));
  Alcotest.check Alcotest.bool "CallId: an id is one segment of a path" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string "a/b"));
  Alcotest.check Alcotest.bool "CallId: no whitespace" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string "a b"));
  Alcotest.check Alcotest.bool "CallId: a line end is whitespace too" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string "abc\n"));
  Alcotest.check Alcotest.bool "CallId: nothing already encoded" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string "a%2Fb"));
  Alcotest.check Alcotest.bool "CallId: ASCII only: one spelling" false
    (Result.is_ok (Xynolog.Identifiers.Call_id.of_string "na\195\175ve"));
  Alcotest.check Alcotest.bool "CallId: 129 characters" false
    (Result.is_ok
       (Xynolog.Identifiers.Call_id.of_string
          "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"));
  ()
