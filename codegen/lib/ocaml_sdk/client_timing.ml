(* The timing as the OCaml SDK reads it (ocaml/sdk/lib/client_timing.ml): a
   value per entry no caller sets, under its name in snake case, a duration or
   a count as an int and a retry budget as the record of
   client/RetryBudget.json ([Records.Retry_budget]); and for each record of what a caller may set,
   its type, [client] or [transport], and the table's values of it. Then, for
   each record and for the client type a worker's claims take, its [row]s:
   each entry it holds by its name, with what sets it there, so that a reader
   of entries by their names restates none. *)

module O = Ocaml_syntax
module Table = Timing.Table

let banner = Banner.ocaml ~from_:("protocol/specs/src/" ^ Table.file) __FILE__
let budget = "Records.Retry_budget"
let name (e : Table.entry) = Text.snake e.name

let type_of (e : Table.entry) =
  O.type_ (match e.value with Budget _ -> budget ^ ".t" | _ -> "int")

let record_type = function
  | Table.Client -> "client"
  | Table.Transport -> "transport"

let defaults record = record_type record ^ "_defaults"

let declaration (t : Table.t) record =
  O.type_declaration (record_type record)
    (O.Record (List.map (fun e -> (name e, type_of e)) (Table.members record t)))

let literal (e : Table.entry) =
  match e.value with
  | Duration n | Count n -> O.int n
  | Budget b ->
      O.record
        [
          (budget ^ ".attempts", O.int b.attempts);
          ("initial_delay_ms", O.int b.initial_delay_ms);
          ("max_delay_ms", O.int b.max_delay_ms);
        ]

(* What sets an entry in a ['holder]: an amount (a duration or a count), or
   a retry budget. *)
let row =
  O.type_declaration ~params:[ "holder" ] "row"
    (O.Variant
       [
         O.constructor "Amount"
           ~args:
             [
               O.arrow (O.type_var "holder")
                 (O.arrow (O.type_ "int") (O.type_var "holder"));
             ];
         O.constructor "Budget"
           ~args:
             [
               O.arrow (O.type_var "holder")
                 (O.arrow (O.type_ (budget ^ ".t")) (O.type_var "holder"));
             ];
       ])

let rows_type holder =
  O.type_ "list"
    ~args:
      [
        O.type_tuple
          [ O.type_ "string"; O.type_ "row" ~args:[ O.type_ holder ] ];
      ]

(* Each of [held], by its entry's name, set at its [field] of the holder:
   [Some] of the value where the holder leaves it out until it is stated. *)
let rows ~optional held =
  O.list
    (List.map
       (fun ((e : Table.entry), field) ->
         let value = if optional then O.some (O.ident "v") else O.ident "v" in
         O.tuple
           [
             O.string e.name;
             O.construct
               (match e.value with
               | Budget _ -> "Budget"
               | Duration _ | Count _ -> "Amount")
               ~arg:
                 (O.fun_
                    [ O.Pattern.var "t"; O.Pattern.var "v" ]
                    (O.record ~with_:(O.ident "t") [ (field, value) ]));
           ])
       held)

let claims (t : Table.t) =
  let owner, waits = Table.claim_waits t in
  let module_ = "Records." ^ Enums.module_name owner in
  ( Text.snake owner ^ "_rows",
    module_ ^ ".t",
    List.map
      (fun (e, member) -> (e, module_ ^ "." ^ Records.field_name member))
      waits )

let files (t : Table.t) =
  let claim_rows, claim_holder, claim_waits = claims t in
  [
    O.implementation ~path:"ocaml/sdk/lib/client_timing.ml" ~banner
      (List.map
         (fun (e : Table.entry) -> O.let_ (name e) (literal e))
         (Table.fixed t)
      @ List.concat_map
          (fun record ->
            [
              O.type_item (declaration t record);
              O.let_
                ~type_:(O.type_ (record_type record))
                (defaults record)
                (O.record
                   (List.map
                      (fun e -> (name e, literal e))
                      (Table.members record t)));
            ])
          Table.records
      @ [ O.type_item row ]
      @ List.map
          (fun record ->
            O.let_
              ~type_:(rows_type (record_type record))
              (record_type record ^ "_rows")
              (rows ~optional:false
                 (List.map (fun e -> (e, name e)) (Table.members record t))))
          Table.records
      @ [
          O.let_ ~type_:(rows_type claim_holder) claim_rows
            (rows ~optional:true claim_waits);
        ]);
    O.interface ~path:"ocaml/sdk/lib/client_timing.mli" ~banner
      (List.map (fun e -> O.val_ (name e) (type_of e)) (Table.fixed t)
      @ List.concat_map
          (fun record ->
            [
              O.type_spec (declaration t record);
              O.val_ (defaults record) (O.type_ (record_type record));
            ])
          Table.records
      @ [ O.type_spec row ]
      @ List.map
          (fun record ->
            O.val_
              (record_type record ^ "_rows")
              (rows_type (record_type record)))
          Table.records
      @ [ O.val_ claim_rows (rows_type claim_holder) ]);
  ]
