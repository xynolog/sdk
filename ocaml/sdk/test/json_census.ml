(* Every JSON text the SDK reads, received or stored, is read by Strict_json.
   A yojson reader of JSON text called anywhere else, in the library, the
   conformance driver, the probes, the examples or the tests, is one [stated]
   names, with why, unless it is handed a string literal or what one of the
   SDK's JSON encoders just wrote: text the source itself holds. A source that no longer reads
   what it states fails as one that newly reads does. *)

let root = ".."
let directories = [ "lib"; "conformance"; "test"; "probes"; "examples" ]

(* Why a test reads JSON text itself: it is no text the SDK receives, and the
   SDK's reading of it is not what the test holds. *)
let cases = "Protocol's case tables, the test's fixtures"
let stored = "what the SDK stored, which the test holds to what it wrote"
let sent = "what the SDK sent the test's peer, which the test holds to it"
let literal = "a string literal of a value Strict_json read"

(* Each source that reads JSON text other than through Strict_json, how many
   times, and why. Nothing else may. *)
let stated =
  [
    ("lib/client_query.ml", 1, "a listing's argument, which the SDK encoded");
    ("lib/http_wire.ml", 1, "the payload the SDK sends, for its bus-log line");
    ("lib/json_scan.ml", 2, "Strict_json's scan, and its reading of a string");
    ("lib/match_state.ml", 1, "the payload the SDK encoded the line before");
    ("lib/record_reader.ml", 1, literal);
    ("lib/schema_codec.ml", 1, literal);
    ("lib/storage_persister.ml", 2, "the held texts the SDK wrote");
    ("lib/strict_json.ml", 1, "the reader");
    ("lib/tokens.ml", 1, literal);
    ("lib/wire_stream.ml", 1, literal);
    ("test/anchored_text_behavior.ml", 1, sent);
    ("test/answer_cases.ml", 1, sent);
    ("test/cache_cases.ml", 1, stored);
    ("test/completion_behavior.ml", 1, stored);
    ("test/generated_protocol.ml", 2, "the test's own text");
    ("test/helper_behavior.ml", 1, "a bus-log line the SDK wrote");
    ("test/queue_world.ml", 1, sent ^ "; the test's own text");
    ("test/registry_behavior.ml", 4, stored ^ "; " ^ sent);
    ("test/shape_cases.ml", 2, cases);
    ("test/sign_in.ml", 5, stored ^ "; an assertion the SDK signed");
    ("test/state_behavior.ml", 1, sent);
    ("test/substrate.ml", 1, "the test's own text");
    ("test/surface_behavior.ml", 2, sent);
  ]

let rec sources directory =
  Sys.readdir (Filename.concat root directory)
  |> Array.to_list |> List.sort compare
  |> List.concat_map (fun name ->
      let path = directory ^ "/" ^ name in
      if Sys.is_directory (Filename.concat root path) then sources path
      else if
        (Filename.check_suffix name ".ml" || Filename.check_suffix name ".mli")
        && not (Filename.check_suffix (Filename.remove_extension name) ".pp")
      then [ path ]
      else [])

(* [text] as code: no comment, each run of white space one space, its
   string literals as written but a quoted one's, which is held empty, and
   each character literal one that holds no quote. *)
let code text =
  let length = String.length text in
  let out = Buffer.create length in
  let at_ index = if index < length then text.[index] else '\000' in
  let rec string_end index =
    match at_ index with
    | '"' -> index + 1
    | '\\' -> string_end (index + 2)
    | '\000' -> length
    | _ -> string_end (index + 1)
  in
  let rec scan index depth =
    if index < length then
      match (text.[index], at_ (index + 1)) with
      | '(', '*' -> scan (index + 2) (depth + 1)
      | '*', ')' when depth > 0 -> scan (index + 2) (depth - 1)
      | _ when depth > 0 -> scan (index + 1) depth
      | '"', _ ->
          let last = string_end (index + 1) in
          Buffer.add_string out (String.sub text index (last - index));
          scan last 0
      | '{', '|' ->
          Buffer.add_string out "\"\"";
          scan (Str.search_forward (Str.regexp_string "|}") text index + 2) 0
      | '\'', '\\' ->
          Buffer.add_string out "'c'";
          scan (String.index_from text (index + 3) '\'' + 1) 0
      | '\'', _ when at_ (index + 2) = '\'' ->
          Buffer.add_string out "'c'";
          scan (index + 3) 0
      | (' ' | '\n' | '\t' | '\r'), _ ->
          if
            Buffer.length out > 0
            && Buffer.nth out (Buffer.length out - 1) <> ' '
          then Buffer.add_char out ' ';
          scan (index + 1) 0
      | character, _ ->
          Buffer.add_char out character;
          scan (index + 1) 0
  in
  scan 0 0;
  Buffer.contents out

let reader =
  "\\(from_string\\|from_channel\\|from_file\\|from_lexbuf\\|\\(line\\)?seq_from_[a-z_]+\\|linestream_from_[a-z_]+\\)"

(* A reader handed a string literal, or what one of the SDK's JSON encoders
   just wrote: a model's or a payload's (Models and Bus_registry, as M and B
   too), yojson's, or Json.write. *)
let own =
  Str.regexp
    (reader
   ^ " \
      \\(\"\\|(\\(\\(Xynolog\\.\\)?\\(B\\|M\\|Bus_registry\\|Models\\)\\.encode\\|Yojson\\.\\(Safe\\|Raw\\|Basic\\)\\.to_string\\|\\(Xynolog\\.\\)?Json\\.write\\)[ \
      )]\\)")

let word = function
  | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' | '\'' -> true
  | _ -> false

(* How many times [text] calls a yojson reader of JSON text, whatever its
   module is called there, but for a literal or an encoder's text. *)
let reads text =
  let said =
    Str.global_replace own " " (code text)
    |> Str.global_replace (Str.regexp "\"\\([^\"\\\\]\\|\\\\.\\)*\"") "\"\""
  in
  let reader = Str.regexp reader in
  let rec count from found =
    match Str.search_forward reader said from with
    | exception Not_found -> found
    | at ->
        let next = Str.match_end () in
        count next (if at > 0 && word said.[at - 1] then found else found + 1)
  in
  count 0 0

let sample =
  {|let a = Yojson.Safe.from_string body (* Yojson.Safe.from_string body *)
let b = Yojson.Safe.from_string (B.encode value) and c = Y.from_channel input
let d = Yojson.Raw.from_string "{}" and e = Cstruct.blit_from_string text
let f = from_string (Yojson.Raw.to_string raw) and g = '"' and h = Y.seq_from_string text
let i = "Yojson.Safe.from_string body" and j = from_string
  (Models.encode
     model) and k = Yojson.Safe.from_string (Cstruct.to_string body)|}

let census () =
  Alcotest.(check int) "the census reads what it is shown" 4 (reads sample);
  let found =
    List.concat_map sources directories
    |> List.filter_map (fun path ->
        let text =
          In_channel.with_open_bin
            (Filename.concat root path)
            In_channel.input_all
        in
        match reads text with 0 -> None | count -> Some (path, count))
  in
  Alcotest.(check bool)
    "the reader is read" true
    (List.mem_assoc "lib/strict_json.ml" found);
  Alcotest.(check (list (pair string int)))
    "sources that read JSON text past Strict_json"
    (List.map (fun (path, count, _) -> (path, count)) stated)
    found

let () =
  Alcotest.run "json_census"
    [ ("census", [ Alcotest.test_case "one reader" `Quick census ]) ]
