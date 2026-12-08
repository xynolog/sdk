(* Each case of Protocol's binary cases: the text a Binary is held as in
   JSON. Each case's text is the data of a ResourceRepresentation, decoded
   as the SDK decodes one, held to the table, and read as its record: a case
   with bytes is read as them, and one without is refused, its data
   malformed. Each case's bytes are written by the record as its text. *)
module T = Xynolog.Protocol_data.Json_binary_cases

let json_binary_cases =
  Xynolog.Protocol_data.json_binary_cases Protocol_root.root

module Models = Xynolog.Models
module Representation = Xynolog.Records.Resource_representation

let representation text =
  Yojson.Safe.to_string
    (`Assoc
       [
         ("data", `String text);
         ("contentType", `String "application/octet-stream");
       ])

(* The bytes a case states in hexadecimal, two digits to a byte. *)
let bytes_of hexadecimal =
  String.split_on_char ' ' hexadecimal
  |> List.filter (( <> ) "")
  |> List.map (fun digits -> Char.chr (int_of_string ("0x" ^ digits)))
  |> List.to_seq |> String.of_seq

let read (row : T.cases_item) () =
  let decoded =
    Models.decode Models.resource_representation (representation row.text)
  in
  match (row.bytes, decoded) with
  | None, Error (Models.Invalid_payload fault) ->
      Alcotest.(check bool)
        "the fault" true
        (fault = { Xynolog.Fault.member = "data"; reason = Malformed })
  | None, Error (Models.Invalid_json problem) ->
      Alcotest.failf "%S is no JSON: %s" row.text problem
  | None, Ok _ -> Alcotest.failf "%S is read" row.text
  | Some _, Error _ -> Alcotest.failf "%S is refused" row.text
  | Some hexadecimal, Ok model -> (
      match
        Representation.of_json (Yojson.Safe.from_string (Models.encode model))
      with
      | Error _ -> Alcotest.failf "%S is refused as a record" row.text
      | Ok { data = Xynolog.Records.Binary.Binary bytes; _ } ->
          Alcotest.(check string) "the bytes" (bytes_of hexadecimal) bytes)

let written (row : T.cases_item) hexadecimal () =
  let json =
    Representation.to_json
      {
        data = Xynolog.Records.Binary.Binary (bytes_of hexadecimal);
        content_type = "application/octet-stream";
      }
  in
  match json with
  | `Assoc members ->
      Alcotest.(check string)
        "the text"
        (Yojson.Safe.to_string (`String row.text))
        (Yojson.Safe.to_string (List.assoc "data" members))
  | _ -> Alcotest.fail "a representation is written as no object"

let () =
  Alcotest.run "binary_cases"
    [
      ( "read",
        List.map
          (fun (row : T.cases_item) ->
            Alcotest.test_case row.why `Quick (read row))
          json_binary_cases.cases );
      ( "written",
        List.filter_map
          (fun (row : T.cases_item) ->
            Option.map
              (fun hexadecimal ->
                Alcotest.test_case row.why `Quick (written row hexadecimal))
              row.bytes)
          json_binary_cases.cases );
    ]
