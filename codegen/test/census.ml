(* census.exe: the pinned Protocol's model reads, Swift's table values are
   its own, and swift-sdk refuses the model changed so a failure channel is
   one Swift cannot model, which Protocol's own check admits. That Protocol
   refuses the model changed with what it does not know is Protocol's own
   census. *)

(* Protocol's model, named before the generator's own Definitions hides it. *)
let model = Definitions.spec
let cases = Definitions.cases

open Xynolog_codegen

let messages = function
  | Ok _ -> []
  | Error errors -> List.map Decode.error_to_string errors

let refused_by_protocol why errors =
  List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
  Printf.eprintf "The model changed so it %s is Protocol's to refuse\n" why;
  exit 1

(* The model, changed, must be one Protocol's check admits and the swift-sdk
   group refuses with this refusal. *)
let swift_refused spec ~why change expected =
  let changed = change spec in
  (match Spec.refusals changed with
  | [] -> ()
  | errors -> refused_by_protocol why errors);
  let found =
    match Protocol.of_model changed cases with
    | Error errors ->
        List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
        Printf.eprintf "The model changed so it %s was not read\n" why;
        exit 1
    | Ok protocol -> messages (Swift_sdk.files ~root:"" protocol)
  in
  if found <> [ expected ] then (
    Printf.eprintf
      "The model changed so it %s was not refused by swift-sdk with:\n\
      \  %s\n\
       but with:\n"
      why expected;
    List.iter (Printf.eprintf "  %s\n") found;
    exit 1)

let members f = function
  | `Assoc members -> `Assoc (f members)
  | _ -> failwith "not an object"

(* Each value of a table Swift's models hold as written, Spec_values', is the
   table's own member as Protocol's printer writes it. *)
let swift_values_are_the_tables (protocol : Protocol.t) =
  List.iter
    (fun (file, key, _, value) ->
      let printed =
        match Protocol.json protocol file with
        | `Assoc members -> List.assoc key members
        | _ -> failwith (file ^ " is not an object")
      in
      if not (Yojson.Safe.equal printed value) then (
        Printf.eprintf "Swift's %s of %s is not Protocol's:\n  %s\n" key file
          (Yojson.Safe.to_string value);
        exit 1))
    (Swift_sdk.Spec_values.all protocol.spec.tables)

let command_error = "components/schemas/CommandError.json"

(* [spec] with the layer of the JSON Schema [file] changed. *)
let schema_changed file change (spec : Spec.t) =
  if not (List.mem_assoc file spec.schemas) then
    failwith (file ^ " is no schema of the model");
  {
    spec with
    schemas =
      List.map
        (function
          | f, Schema.Schema layer when f = file ->
              (f, Schema.Schema (change layer))
          | schema -> schema)
        spec.schemas;
  }

let () =
  let spec =
    match model with
    | Ok spec -> spec
    | Error errors ->
        List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
        Printf.eprintf "The pinned Protocol has %d refusals\n"
          (List.length errors);
        exit 1
  in
  (match Protocol.of_model spec cases with
  | Ok protocol -> swift_values_are_the_tables protocol
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      Printf.eprintf "The generator refuses the pinned Protocol: %d refusals\n"
        (List.length errors);
      exit 1);
  swift_refused spec ~why:"makes a failure's message optional"
    (schema_changed command_error (fun layer ->
         { layer with required = Some [] }))
    "openapi.json: /: failure message must be a required string";
  let no_string_message =
    members
      (List.map (function
        | "message", _ -> ("message", `Bool false)
        | member -> member))
  in
  (* The cases that state a failure state one of the changed schema: those of
     how an answer is handled, and the state units' whose request fails. *)
  swift_refused spec ~why:"makes a failure's message no string"
    (fun spec ->
      let answers = spec.tables.bus_answer_cases in
      let units = spec.tables.client_state_units in
      let is_failure channel =
        List.exists
          (fun (operation : Tables.Bus_registry.operations_item) ->
            operation.failure = channel)
          spec.tables.bus_registry.operations
      in
      let spec =
        {
          spec with
          tables =
            {
              spec.tables with
              bus_answer_cases =
                {
                  answers with
                  cases =
                    List.map
                      (fun (case : Tables.Bus_answer_cases.cases_item) ->
                        match case.handled with
                        | Some (Fails { fails }) ->
                            {
                              case with
                              handled =
                                Some (Fails { fails = no_string_message fails });
                            }
                        | Some (Answers _ | Raises _) | None -> case)
                      answers.cases;
                };
              client_state_units =
                {
                  units with
                  cases =
                    List.map
                      (fun (case : Tables.Client_state_units.cases_item) ->
                        {
                          case with
                          steps =
                            List.map
                              (function
                                | Tables.Client_state_units.Answer answer
                                  when is_failure answer.reply ->
                                    Tables.Client_state_units.Answer
                                      {
                                        answer with
                                        payload =
                                          no_string_message answer.payload;
                                      }
                                | step -> step)
                              case.steps;
                        })
                      units.cases;
                };
            };
        }
      in
      schema_changed command_error
        (fun layer ->
          {
            layer with
            properties =
              Option.map
                (List.map (function
                  | "message", _ ->
                      ("message", Author.schema ~type_:[ Boolean ] ())
                  | property -> property))
                layer.properties;
          })
        spec)
    "openapi.json: /: failure message must be a required string";
  print_endline
    "The pinned Protocol reads; Swift's table values are Protocol's, and \
     swift-sdk refuses a failure channel without a required string message"
