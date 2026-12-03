(* The secret proof's and the testing kit's writers: what each writes of a
   shape it can state, and each shape it refuses. *)

open Xynolog_codegen
module G = Gateway_http.Model
module T = Tables.Client_testing

let case name test = Alcotest.test_case name `Quick test

let schema text =
  match
    Decode.run ~file:G.secret_form (Yojson.Safe.from_string text) Schema.decode
  with
  | Ok (s, _) -> s
  | Error _ -> Alcotest.fail "no schema"

let model client_secret_form =
  {
    G.routes = [];
    asked = [];
    answered = [];
    upload_fields = [];
    client_secret_form;
    bus_frame = [];
    api_keys = [];
  }

let refused = function
  | Ok _ -> Alcotest.fail "wrote what it should refuse"
  | Error (_ :: _) -> ()
  | Error [] -> Alcotest.fail "refused, naming nothing"

let contains needle haystack =
  let n = String.length needle and h = String.length haystack in
  let rec at i =
    i + n <= h && (String.sub haystack i n = needle || at (i + 1))
  in
  at 0

let fault name kind holds : T.fault_actions_item =
  { name; kind; docs = "d"; holds }

let table ~records =
  {
    T.comment = "c";
    fault_actions =
      [ fault "Deliver" "deliver" []; fault "Delay" "delay" [ "ms" ] ];
    delay_ms = { docs = "d"; minimum = 0; maximum = 5 };
    schedule_length = { docs = "d"; minimum = 1; maximum = 8 };
    slack = { docs = "d"; times = 4 };
    delivery_ops = { docs = "d"; ops = [ "write"; "transition" ] };
    records;
  }

let kit_records =
  [
    {
      T.name = "RequestLogEntry";
      docs = "d";
      members = [ "channel"; "action"; "correlationId"; "retryKey"; "payload" ];
    };
    {
      name = "LivenessScenario";
      docs = "d";
      members = [ "outputs"; "settlements" ];
    };
    {
      name = "LivenessSpec";
      docs = "d";
      members =
        [
          "setup";
          "timeoutMs";
          "retryBudget";
          "cases";
          "schedules";
          "makeResponse";
        ];
    };
  ]

let cases =
  [
    case "a secret form whose grant is not the client assertion's is refused"
      (fun () ->
        refused
          (G.form_member ~grant:"client_credentials"
             ~declared:(fun _ -> Some "ClientSecretFormGrantType")
             ("grant_type", schema {|{"type":"string","enum":["password"]}|})));
    case
      "a secret proof of a member the account fills but no argument is refused"
      (fun () ->
        refused (Gateway_http.Haskell.file (model [ G.Filled "password" ])));
    case "the kit's records are typed member for member" (fun () ->
        match Testing.Haskell.file (table ~records:kit_records) with
        | Ok file ->
            Alcotest.(check bool)
              "the spec holds its clock" true
              (contains "    livenessClock :: RetryOptions" file.Output.text)
        | Error _ -> Alcotest.fail "refused");
    case "a record member Haskell gives no type is refused" (fun () ->
        refused
          (Testing.Haskell.file
             (table
                ~records:
                  (List.map
                     (fun (r : T.records_item) ->
                       if r.name = "LivenessScenario" then
                         { r with members = r.members @ [ "deadline" ] }
                       else r)
                     kit_records))));
    case "a member Haskell types that the table no longer has is refused"
      (fun () ->
        refused
          (Testing.Haskell.file
             (table
                ~records:
                  (List.map
                     (fun (r : T.records_item) ->
                       if r.name = "RequestLogEntry" then
                         {
                           r with
                           members = List.filter (( <> ) "retryKey") r.members;
                         }
                       else r)
                     kit_records))));
    case "a record member TypeScript gives no type is refused" (fun () ->
        refused
          (Testing.Typescript.file
             (table
                ~records:
                  (List.map
                     (fun (r : T.records_item) ->
                       if r.name = "LivenessScenario" then
                         { r with members = r.members @ [ "deadline" ] }
                       else r)
                     kit_records))));
    case "a fault holding other than one delay is refused" (fun () ->
        refused
          (Testing.Table.derive
             {
               (table ~records:kit_records) with
               fault_actions = [ fault "Burst" "burst" [ "count" ] ];
             }));
    case "a delay whose maximum is below its minimum is refused" (fun () ->
        let t = table ~records:kit_records in
        refused
          (Testing.Table.derive
             { t with delay_ms = { t.delay_ms with minimum = 5; maximum = 4 } }));
  ]

let () = Alcotest.run "client_types" [ ("the writers", cases) ]
