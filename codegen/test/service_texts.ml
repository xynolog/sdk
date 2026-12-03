(* The texts of the services' tables that are filled: each placeholder a
   parameter, and a text refused, naming its place, where it and what its
   table states of it disagree. Each case changes one thing of a table every
   rule holds; the first case is that table. *)

open Xynolog_codegen
module M = Service_texts.Model

let case name test = Alcotest.test_case name `Quick test

let contains ~sub text =
  let n = String.length sub in
  let rec at i =
    i + n <= String.length text && (String.sub text i n = sub || at (i + 1))
  in
  at 0

let derive ?(describe = fun _ -> []) json =
  M.derive ~describe ~table:"archivist/messages.json"
    (Yojson.Safe.from_string json)

let refuses pointer saying = function
  | Ok _ -> Alcotest.failf "accepted what has a fault at %s" pointer
  | Error errors ->
      if
        not
          (List.exists
             (fun (e : Decode.error) ->
               e.pointer = pointer && contains ~sub:saying e.message)
             errors)
      then
        Alcotest.failf "refused, but not at %s saying %S: %s" pointer saying
          (String.concat "; " (List.map Decode.error_to_string errors))

let accepted = function
  | Ok texts -> texts
  | Error errors ->
      Alcotest.failf "refused: %s"
        (String.concat "; " (List.map Decode.error_to_string errors))

let table ?(comment = "`{channel}` is the operation's request channel.")
    ?(situation = "A command: `{jobId}` is the cited job.")
    ?(message = "{channel} refused: cites job {jobId}")
    ?(name = {|"name": "unassigned-job",|}) () =
  Printf.sprintf
    {|{ "$comment": %S,
        "refusals": [
          { %s "situation": %S, "message": %S },
          { "name": "path-escapes", "situation": "A path.", "message": "path escapes" }
        ] }|}
    comment name situation message

let names (t : M.t) = String.concat "_" t.words
let holes (t : M.t) = List.map (fun (p : M.param) -> p.hole) t.params

let cases =
  [
    case "a table every rule holds: each text of the section a function"
      (fun () ->
        match accepted (derive (table ())) with
        | [ refusal; constant ] ->
            Alcotest.(check string)
              "named" "archivist_messages_refusals_unassigned_job"
              (names refusal);
            Alcotest.(check (list string))
              "its placeholders, in order" [ "channel"; "jobId" ]
              (holes refusal);
            Alcotest.(check (list string)) "none" [] (holes constant)
        | texts -> Alcotest.failf "%d texts" (List.length texts));
    case "a text naming what its situation does not state" (fun () ->
        refuses "/refusals/0/message" "names {resourceId}"
          (derive
             (table ~message:"{channel} refused: {jobId} of {resourceId}" ())));
    case "a text naming what neither its situation nor its table states"
      (fun () ->
        refuses "/refusals/0/message" "names {channel}"
          (derive (table ~comment:"A refusal of an operation." ())));
    case "a placeholder the schema's description of the text states" (fun () ->
        ignore
          (accepted
             (derive
                ~describe:(fun _ -> [ "`{channel}` is the channel." ])
                (table ~comment:"A refusal of an operation." ()))));
    case "a brace that closes no placeholder" (fun () ->
        refuses "/refusals/0/message" "closes no placeholder name"
          (derive (table ~message:"{channel} refused: { jobId" ())));
    case "a row with no name" (fun () ->
        refuses "/refusals/0/message" "neither a name nor a key"
          (derive (table ~name:"" ())));
    case "a number beside its digits" (fun () ->
        let layout name =
          M.derive
            ~describe:(fun _ -> [ "`{number}` its number." ])
            ~table:"archivist/layout.json"
            (Yojson.Safe.from_string
               (Printf.sprintf {|{ "eventFile": { "name": %S, "digits": 6 } }|}
                  name))
        in
        (match accepted (layout "events-{number}.jsonl") with
        | [ { params = [ { form = Digits 6; _ } ]; _ } ] -> ()
        | _ -> Alcotest.fail "its number is not written in six digits");
        refuses "/eventFile/name" "names no {number}"
          (layout "events-{count}.jsonl"));
    case "a place another generator owns, which holds no placeholder" (fun () ->
        let read routes table =
          Yojson.Safe.from_string
            (match table with
            | "archivist/messages.json" ->
                Printf.sprintf {|{ "http": [ { "route": %S } ] }|} routes
            | _ ->
                {|{ "bus": { "line": "{channel} {op}" },
                    "logger": { "simple": "{timestamp} {message}" } }|})
        in
        Alcotest.(check int)
          "each owned place holds a placeholder" 0
          (List.length (M.unowned (read "/resources/{id}")));
        match M.unowned (read "/resources") with
        | [ { file = "archivist/messages.json"; pointer = "/http/*/route"; _ } ]
          ->
            ()
        | errors ->
            Alcotest.failf "refused %s"
              (String.concat "; " (List.map Decode.error_to_string errors)));
  ]

let placeholders =
  let pieces text =
    match Placeholders.pieces text with
    | Ok pieces -> pieces
    | Error why -> Alcotest.failf "%S refused: %s" text why
  in
  [
    case "a text's pieces, each placeholder once in its holes" (fun () ->
        let p = pieces "{a} and {b}, then {a}" in
        Alcotest.(check (list string))
          "holes" [ "a"; "b" ] (Placeholders.holes p);
        Alcotest.(check int) "pieces" 5 (List.length p));
    case "prose names what its braces enclose, and nothing else" (fun () ->
        Alcotest.(check (list string))
          "named" [ "x"; "y" ]
          (Placeholders.named "`{x}` and { \"type\": 1 } and `{y}`, then {x}"));
  ]

let () =
  Alcotest.run "service_texts"
    [ ("model", cases); ("placeholders", placeholders) ]
