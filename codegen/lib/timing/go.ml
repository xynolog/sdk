(* The timing as the Go SDK reads it: in package timing, which the module
   alone imports (go/internal/timing), a value per entry no caller sets; and
   in package xynolog (go/timing_gen.go) the structs of what a caller may set,
   each with a function giving the table's values. A duration is a time.Duration named
   without its unit ([reconnectMs] is [Reconnect]), a retry budget package
   api's RetryBudget, and a count an int. The conformance drivers read a
   case's timing by the entries' names, into the member of each struct, and
   of the client type a worker's claims take, that holds it
   (go/conformance/internal/protocol/timing_gen.go). *)

module G = Go_syntax

let header =
  G.verbatim
    "Code generated from protocol/specs/src/client/timing.json; DO NOT EDIT.\n\n\
     Regenerate: make generate (codegen/lib/timing/go.ml)\n\
     The TypeScript, Python and Rust constants are generated from the same \
     table."

let api = "github.com/xynolog/sdk/go/api"

let field (e : Table.entry) =
  let name =
    match e.value with
    | Duration _ -> String.sub e.name 0 (String.length e.name - 2)
    | Budget _ | Count _ -> e.name
  in
  String.capitalize_ascii name

let type_of (e : Table.entry) =
  G.Named
    (match e.value with
    | Duration _ -> "time.Duration"
    | Budget _ -> "api.RetryBudget"
    | Count _ -> "int")

let ms n = G.Binary (G.Int n, G.Mul, G.Name "time.Millisecond")

let about (e : Table.entry) =
  G.prose (Printf.sprintf "%s is %s: %s" (field e) e.name e.docs)

let literal (e : Table.entry) =
  match e.value with
  | Duration n -> ms n
  | Count n -> G.Int n
  | Budget { attempts; initial_delay_ms; max_delay_ms } ->
      G.inline ~of_:(G.Named "api.RetryBudget")
        [
          G.keyed "Attempts" (G.Int attempts);
          G.keyed "InitialDelayMs" (G.Int initial_delay_ms);
          G.keyed "MaxDelayMs" (G.Int max_delay_ms);
        ]

let value (e : Table.entry) =
  let spec = G.spec ~doc:(about e) (field e) (literal e) in
  match e.value with
  | Duration _ | Count _ -> G.Const spec
  | Budget _ -> G.Var spec

let values (t : Table.t) =
  G.text
    {
      header;
      package = "timing";
      imports = [ [ "time" ]; [ api ] ];
      decls = List.map value (Table.fixed t);
    }

let record (t : Table.t) record =
  let name = Table.record_name record in
  let members = Table.members record t in
  let defaults = "Default" ^ name in
  [
    G.Type
      {
        params = [];
        doc =
          G.prose
            (Printf.sprintf
               "%s holds what a caller may set of the timing a %s keeps, one \
                field per entry of protocol/specs/src/%s under the entry's \
                name. %s is the table's values; a caller that wants another \
                sets that field."
               name
               (match record with
               | Table.Client -> "client"
               | Table.Transport -> "transport")
               Table.file defaults);
        name;
        def =
          Struct
            {
              spacing = Packed;
              fields =
                List.map
                  (fun e ->
                    {
                      G.doc = about e;
                      names = [ field e ];
                      type_ = type_of e;
                      tag = None;
                    })
                  members;
            };
      };
    G.func
      ~doc:[ G.Line (defaults ^ " is the table's values of " ^ name ^ ".") ]
      ~results:(Unnamed [ G.Named name ]) defaults
      (Block
         [
           Return
             [
               G.lines ~of_:(G.Named name)
                 (List.map (fun e -> G.keyed (field e) (literal e)) members);
             ];
         ]);
  ]

let records (t : Table.t) =
  G.text
    {
      header;
      package = "xynolog";
      imports = [ [ "time" ]; [ api ] ];
      decls = List.concat_map (record t) Table.records;
    }

(* Each entry [holder] holds, by its name, read into its member by the
   driver's reader of the entry's kind: [durationRow], [countRow] and
   [budgetRow] into a struct's field, [optionRow] into a member a client type
   leaves out until it is stated. *)
let rows ~name ~of_ ~holder ~doc held =
  let map = G.Map (G.Named "string", G.Named "timingRow") in
  G.func ~doc:(G.prose doc)
    ~params:[ (holder, G.Pointer (G.Named of_)) ]
    ~results:(Unnamed [ map ]) name
    (Block
       [
         Return
           [
             G.lines ~of_:map
               (List.map
                  (fun ((e : Table.entry), reader, member) ->
                    G.element ~key:(G.Quoted e.name)
                      (G.call reader
                         [ G.Unary (Address, G.Name (holder ^ "." ^ member)) ]))
                  held);
           ];
       ])

let reader (e : Table.entry) =
  match e.value with
  | Duration _ -> "durationRow"
  | Count _ -> "countRow"
  | Budget _ -> "budgetRow"

let driver_rows (t : Table.t) =
  let owner, waits = Table.claim_waits t in
  let rows_of name = String.uncapitalize_ascii name ^ "Rows" in
  G.text
    {
      header;
      package = "protocol";
      imports = [ [ "github.com/xynolog/sdk/go"; api ] ];
      decls =
        List.map
          (fun record ->
            let name = Table.record_name record in
            rows ~name:(rows_of name) ~of_:("xynolog." ^ name) ~holder:"timing"
              ~doc:
                (Printf.sprintf
                   "%s is each entry of protocol/specs/src/%s that %s holds, \
                    by its name, read into its field."
                   (rows_of name) Table.file name)
              (List.map
                 (fun e -> (e, reader e, field e))
                 (Table.members record t)))
          Table.records
        @ [
            rows ~name:(rows_of owner) ~of_:("api." ^ owner) ~holder:"options"
              ~doc:
                (Printf.sprintf
                   "%s is each wait a worker's claims keep, by the name of its \
                    entry of protocol/specs/src/%s, read into the member of %s \
                    that holds it."
                   (rows_of owner) Table.file owner)
              (List.map
                 (fun (e, member) -> (e, "optionRow", Text.pascal member))
                 waits);
          ];
    }

let files t =
  [
    { Output.path = "go/internal/timing/timing_gen.go"; text = values t };
    { Output.path = "go/timing_gen.go"; text = records t };
    {
      Output.path = "go/conformance/internal/protocol/timing_gen.go";
      text = driver_rows t;
    };
  ]
