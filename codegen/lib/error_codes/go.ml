(* The vocabularies as the Go SDK reads them (go/errors.go): a named type per
   vocabulary with a constant per code, the bus code a wire code becomes, and
   the transport code an HTTP status becomes. They are in package api, beside
   the types that name them ([Typing.Code]). A wire code's constant is the one
   the Go types group writes for CommandErrorCode's value, named by the same
   rule ([Naming.variant]). Beside them, each vocabulary's codes by the name a
   schema's x-xynolog-codes names it by ([Table.codes_by_member]). *)

module G = Go_syntax

let path = "go/api/errorcodes_gen.go"
let wire_constant wire = G.Name ("CommandErrorCode" ^ Naming.variant wire)

(* A vocabulary: its type, and a constant per code in the table's order, each
   under its comment. *)
let vocabulary (v : Table.vocabulary) =
  [
    G.Type
      {
        params = [];
        doc = G.prose v.docs;
        name = v.go_name;
        def = G.Is (G.Named "string");
      };
    G.Consts
      {
        doc = [];
        spacing = G.Packed;
        specs =
          List.map
            (fun (c : Table.code) ->
              G.spec ~doc:(G.prose c.docs) ~type_:(G.Named v.go_name) c.go
                (G.Quoted c.code))
            v.codes;
      };
  ]

let returning pairs =
  List.map (fun (case, result) -> ([ case ], [ G.Return result ])) pairs

let rpc_constant r = "ControlRpcCode" ^ Table.rpc_pascal r

(* A method of the control codes' type that returns what [key] says of each
   code, a case for each, and panics given a code that is none of them. *)
let answering (t : Table.t) ~doc ~results name key value =
  G.func ~doc:(G.prose doc)
    ~receiver:("c", G.Named t.control.go_name)
    ~results:(G.Unnamed [ results ]) name
    (G.Block
       [
         G.Switch
           {
             tag = Some (G.Name "c");
             cases =
               List.map
                 (fun (k, codes) ->
                   ( List.map (fun (c : Table.code) -> G.Name c.go) codes,
                     [ G.Return [ value k ] ] ))
                 (Table.grouped key t);
             default =
               Some
                 [
                   G.Do
                     (G.call "panic"
                        [
                          G.Binary
                            ( G.Binary
                                ( G.Quoted "a control code \"",
                                  G.Add,
                                  G.Convert (G.Named "string", G.Name "c") ),
                              G.Add,
                              G.Quoted
                                ("\" is none of " ^ t.control.go_name ^ "'s") );
                        ]);
                 ];
           };
       ])

(* The JSON-RPC codes the control API answers with, a constant each, and the
   one each control code is answered under, with whether it is retryable. *)
let control_answers (t : Table.t) =
  [
    G.Type
      {
        params = [];
        doc =
          G.prose
            "ControlRpcCode is a JSON-RPC error code the launcher's control \
             API answers with (control/rpc-codes.json).";
        name = "ControlRpcCode";
        def = G.Is (G.Named "int");
      };
    G.Consts
      {
        doc = [];
        spacing = G.Packed;
        specs =
          List.map
            (fun (r : Tables.Control_rpc_codes.codes_item) ->
              G.spec ~doc:(G.prose r.docs) ~type_:(G.Named "ControlRpcCode")
                (rpc_constant r) (G.Int r.number))
            t.rpc_codes;
      };
    answering t ~results:(G.Named "ControlRpcCode")
      ~doc:"Rpc is the JSON-RPC code an answer carries the code under." "Rpc"
      (fun (a : Table.answered) -> a.rpc)
      (fun r -> G.Name (rpc_constant r));
    answering t ~results:(G.Named "bool")
      ~doc:
        "Retryable is whether the same request can succeed sent again \
         unchanged, once something outside it changes: what ErrorData's \
         retryable says of the code."
      "Retryable"
      (fun (a : Table.answered) -> a.retryable)
      (fun r -> G.Name (string_of_bool r));
  ]

(* Each vocabulary's codes, by the name x-xynolog-codes names it by. *)
let codes_by_member (t : Table.t) =
  let texts = G.Slice (G.Named "string") in
  G.Var
    {
      doc = G.prose ("CodeVocabularies is " ^ Table.codes_by_member_docs);
      name = "CodeVocabularies";
      type_ = None;
      value =
        G.Literal
          {
            of_ = Some (G.Map (G.Named "string", texts));
            layout = G.Lines G.Packed;
            elements =
              List.map
                (fun (member, codes) ->
                  {
                    G.about = [];
                    key = Some (G.Quoted member);
                    value =
                      G.Literal
                        {
                          of_ = None;
                          layout = G.Lines G.Packed;
                          elements =
                            List.map
                              (fun code ->
                                {
                                  G.about = [];
                                  key = None;
                                  value = G.Quoted code;
                                })
                              codes;
                        };
                  })
                (Table.codes_by_member t);
          };
    }

let text (t : Table.t) =
  let bus = G.Named t.bus.go_name and transport = G.Named t.transport.go_name in
  let code = G.Name "code" and status = G.Name "status" in
  G.text
    {
      header =
        G.verbatim
          "Code generated from protocol/specs/src/errors/codes.json; DO NOT \
           EDIT.\n\n\
           Regenerate: make generate (codegen/lib/error_codes/go.ml)\n\
           The TypeScript, Python and Rust vocabularies are generated from the \
           same\n\
           table.";
      package = "api";
      imports = [];
      decls =
        vocabulary t.bus
        @ [
            G.func
              ~doc:
                (G.prose
                   (Printf.sprintf
                      "%sOfWire is the code a failure's own code \
                       (CommandError.code) becomes, a case for each of \
                       CommandErrorCode's codes. A failure that states none is \
                       %s. A reader leaves a code the required table does not \
                       recognize out of the failure before it decodes it, so a \
                       code CommandErrorCode does not name is none a failure \
                       is read with: given one, it panics."
                      t.bus.go_name t.unrecognized.go))
              ~params:[ ("code", G.Pointer (G.Named "CommandErrorCode")) ]
              ~results:(G.Unnamed [ bus ]) (t.bus.go_name ^ "OfWire")
              (G.Block
                 [
                   G.If
                     ( G.Binary (code, G.Eq, G.Name "nil"),
                       [ G.Return [ G.Name t.unrecognized.go ] ] );
                   G.Switch
                     {
                       tag = Some (G.Unary (G.Deref, code));
                       cases =
                         returning
                           (List.map
                              (fun (wire, (c : Table.code)) ->
                                (wire_constant wire, [ G.Name c.go ]))
                              t.wire);
                       default =
                         Some
                           [
                             G.Do
                               (G.call "panic"
                                  [
                                    G.Binary
                                      ( G.Binary
                                          ( G.Quoted "a failure's code \"",
                                            G.Add,
                                            G.Convert
                                              ( G.Named "string",
                                                G.Unary (G.Deref, code) ) ),
                                        G.Add,
                                        G.Quoted
                                          "\" is none of CommandErrorCode's: \
                                           the required table recognizes a \
                                           code CommandError does not list" );
                                  ]);
                           ];
                     };
                 ]);
            G.func
              ~doc:
                (G.prose
                   "Wire is the wire code a peer stated, when this code \
                    restates one: what a service answers its own caller with. \
                    A failure only this side knows states none, and ok is \
                    false.")
              ~receiver:("c", bus)
              ~results:
                (G.Named_results
                   [
                     ("code", G.Named "CommandErrorCode"); ("ok", G.Named "bool");
                   ])
              "Wire"
              (G.Block
                 [
                   G.Switch
                     {
                       tag = Some (G.Name "c");
                       cases =
                         returning
                           (List.map
                              (fun (wire, (c : Table.code)) ->
                                ( G.Name c.go,
                                  [ wire_constant wire; G.Name "true" ] ))
                              t.wire);
                       default =
                         Some [ G.Return [ G.Quoted ""; G.Name "false" ] ];
                     };
                 ]);
          ]
        @ vocabulary t.transport
        @ [
            G.func
              ~doc:
                (G.prose
                   (Printf.sprintf
                      "%sOfStatus is the code an HTTP status becomes."
                      t.transport.go_name))
              ~params:[ ("status", G.Named "int") ]
              ~results:(G.Unnamed [ transport ])
              (t.transport.go_name ^ "OfStatus")
              (G.Block
                 [
                   G.Switch
                     {
                       tag = None;
                       cases =
                         returning
                           (List.map
                              (fun (n, (c : Table.code)) ->
                                ( G.Binary (status, G.Eq, G.Int n),
                                  [ G.Name c.go ] ))
                              t.exact
                           @ List.map
                               (fun (n, (c : Table.code)) ->
                                 ( G.Binary (status, G.Ge, G.Int n),
                                   [ G.Name c.go ] ))
                               (Option.to_list t.from));
                       default = Some [ G.Return [ G.Name t.unclassified.go ] ];
                     };
                 ]);
          ]
        @ [
            G.Type
              {
                params = [];
                doc =
                  G.prose
                    "LimitRefusalTransportCode is a gateway refusal of a limit \
                     that is a transport code too: its status, its \
                     LimitRefusal code, and the transport code it is.";
                name = "LimitRefusalTransportCode";
                def =
                  G.Struct
                    {
                      fields =
                        List.map
                          (fun (name, type_) ->
                            { G.doc = []; names = [ name ]; type_; tag = None })
                          [
                            ("Status", G.Named "int");
                            ("Code", G.Named "string");
                            ("Transport", transport);
                          ];
                      spacing = G.Packed;
                    };
              };
            G.Var
              {
                doc =
                  G.prose
                    "LimitRefusalTransportCodes is each gateway refusal of a \
                     limit that is a transport code too.";
                name = "LimitRefusalTransportCodes";
                type_ = None;
                value =
                  G.Literal
                    {
                      of_ = Some (G.Slice (G.Named "LimitRefusalTransportCode"));
                      layout = G.Lines G.Packed;
                      elements =
                        List.map
                          (fun (status, limit, (c : Table.code)) ->
                            {
                              G.about = [];
                              key = None;
                              value =
                                G.Literal
                                  {
                                    of_ = None;
                                    layout = G.Inline;
                                    elements =
                                      List.map
                                        (fun (k, v) ->
                                          {
                                            G.about = [];
                                            key = Some (G.Name k);
                                            value = v;
                                          })
                                        [
                                          ("Status", G.Int status);
                                          ("Code", G.Quoted limit);
                                          ("Transport", G.Name c.go);
                                        ];
                                  };
                            })
                          t.limit_refusals;
                    };
              };
          ]
        @ List.concat_map vocabulary t.others
        @ vocabulary t.control @ control_answers t
        @ [ codes_by_member t ];
    }

let file t = { Output.path; text = text t }
