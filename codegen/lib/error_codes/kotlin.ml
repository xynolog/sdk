(* The failure vocabularies as the Kotlin SDK writes them (xynolog.errors):
   an enum per vocabulary, named as Go names its type, each value as the wire
   spells it; a sealed interface per code of several vocabularies, named after
   its schema, which each of its vocabularies' enums implements, so a code of
   one is that code too, and which reads and writes as the code's text; the
   transport code each HTTP status becomes; and the bus code
   each of the wire's own codes (CommandError.code, in its enum's order,
   [Table.wire_codes]) becomes, as an exhaustive [when] over the type the Kotlin
   types give CommandError's code; and each vocabulary's codes by the name a
   schema's x-xynolog-codes names it by ([Table.codes_by_member]). *)

module K = Kotlin_syntax
module Names = Kotlin_sdk.Names
module Types = Kotlin_sdk.Types

(* A code's constant: its part after its first dot. *)
let variant code =
  Names.variant_of
    (match String.index_opt code '.' with
    | Some i -> String.sub code (i + 1) (String.length code - i - 1)
    | None -> code)

let about_code = "The code as the wire and every SDK spell it."

(* The codes of several vocabularies [v] is one of. *)
let member_of (several : Types.several_vocabularies list) (v : Table.vocabulary)
    =
  List.filter_map
    (fun (c : Types.several_vocabularies) ->
      if List.mem v.member c.vocabularies then Some c.code else None)
    several

let vocabulary ~several ~docs (v : Table.vocabulary) =
  let taken = Hashtbl.create 16 in
  let members = member_of several v in
  K.class_ ~about:(K.Doc docs)
    ~annotations:[ K.annotation "Generated"; K.annotation "Serializable" ]
    ~visibility:K.Public
    ~constructor:
      (K.constructor
         [
           K.param ~about:(K.Doc about_code)
             ~binding:
               (if members = [] then
                  K.Bound { visibility = K.Public; mutable_ = false }
                else K.Overriding)
             "code" (K.Type "String");
         ])
    ~supers:(List.map (fun code -> K.super (K.Type code)) members)
    ~entries:
      (List.map
         (fun (c : Table.code) ->
           let constant = variant c.code in
           if Hashtbl.mem taken constant then
             Names.refuse "%s: two codes would both be %s" v.go_name constant;
           Hashtbl.replace taken constant ();
           K.entry ~about:(K.Block c.docs)
             ~annotations:
               [ K.annotation ~args:[ K.arg (K.Str c.code) ] "SerialName" ]
             ~args:[ K.Str c.code ] constant)
         v.codes)
    K.Enum_class v.go_name

(* A code of several vocabularies: a sealed interface its vocabularies' enums
   implement, read and written as the code's text by its serializer, which
   reads a text as the one of the vocabularies' codes it is (they share
   none: Protocol's compiler refuses vocabularies that do). *)
let several_vocabularies (vocabularies : Table.vocabulary list)
    (c : Types.several_vocabularies) =
  let serializer = c.code ^ "Serializer" in
  let entries =
    List.map
      (fun member ->
        match
          List.find_opt
            (fun (v : Table.vocabulary) -> v.member = member)
            vocabularies
        with
        | Some v -> K.Member (K.Name v.go_name, "entries")
        | None ->
            Names.refuse
              "%s: a code of %s, which errors/codes.json states no vocabulary \
               of"
              c.code member)
      c.vocabularies
  in
  [
    K.class_ ?about:c.about
      ~annotations:
        [
          K.annotation "Generated";
          K.annotation
            ~args:[ K.arg ~label:"with" (K.Class_literal serializer) ]
            "Serializable";
        ]
      ~visibility:K.Public
      ~members:
        [
          K.property ~about:(K.Doc about_code) ~visibility:K.Public
            ~type_:(K.Type "String") "code";
        ]
      K.Sealed_interface c.code;
    K.class_
      ~about:
        (K.Doc
           (Printf.sprintf
              "How a `%s` reads and writes: as the code's text, which is one \
               of its vocabularies' codes."
              c.code))
      ~visibility:K.Internal
      ~supers:
        [
          K.super
            ~args:
              [
                K.arg (K.Class_literal c.code);
                K.arg
                  (match entries with
                  | first :: rest ->
                      List.fold_left
                        (fun sum e -> K.Binary (sum, K.Plus, e))
                        first rest
                  | [] -> Names.refuse "%s: a code of no vocabulary" c.code);
                K.arg (K.Reference (c.code, "code"));
              ]
            (K.Generic ("CodeTextSerializer", [ K.Type c.code ]));
        ]
      K.Object serializer;
  ]

let member type_ (c : Table.code) = K.Member (K.Name type_, variant c.code)
let rpc_constant r = "CONTROL_RPC_" ^ Text.upper_snake (Table.rpc_pascal r)

(* The JSON-RPC codes the control API answers with, a constant each, and the
   one each control code is answered under, with whether it is retryable. *)
let control_answers (t : Table.t) =
  let control = t.control.go_name in
  let answering ~about ~returns name key value =
    K.function_ ~about:(K.Doc about) ~visibility:K.Public
      ~params:[ K.param "code" (K.Type control) ]
      ~returns:(K.Type returns) name
      (K.Same_line
         (K.When
            {
              subject = Some (K.Name "code");
              branches =
                List.map
                  (fun (k, codes) ->
                    {
                      K.conditions =
                        List.map
                          (fun (c : Table.code) -> K.Equal (member control c))
                          codes;
                      result = value k;
                    })
                  (Table.grouped key t);
            }))
  in
  List.map
    (fun (r : Tables.Control_rpc_codes.codes_item) ->
      K.property ~about:(K.Doc r.docs) ~visibility:K.Public
        ~type_:(K.Type "Int") ~value:(K.Same_line (K.Int r.number))
        (rpc_constant r))
    t.rpc_codes
  @ [
      answering
        ~about:
          "The JSON-RPC code of control/rpc-codes.json an answer carries \
           `code` under."
        ~returns:"Int" "controlRpcCodeOf"
        (fun (a : Table.answered) -> a.rpc)
        (fun r -> K.Name (rpc_constant r));
      answering
        ~about:
          "Whether the same request can succeed sent again unchanged, once \
           something outside it changes: what `ErrorData.retryable` says of \
           `code`."
        ~returns:"Boolean" "controlCodeRetryable"
        (fun (a : Table.answered) -> a.retryable)
        (fun r -> K.Bool r);
    ]

let file ~(types : Typing.t) (t : Table.t) =
  let code_type =
    Kotlin_sdk.Types.value_type_of types ~component:"CommandError"
      ~member:(Some "code")
  in
  let code_name =
    match code_type with
    | K.Type name -> name
    | _ -> Names.refuse "CommandError's code is no enum the Kotlin types name"
  in
  let transport = t.transport.go_name and bus = t.bus.go_name in
  let several = Types.several_vocabularies types in
  let vocabulary = vocabulary ~several in
  let status op n = K.Binary (K.Name "status", op, K.Int n) in
  Kotlin_sdk.table ~from_:Table.file __FILE__ ~package:"xynolog.errors"
    ~name:"ErrorCodes"
    ~imports:
      (List.sort_uniq String.compare
         ("xynolog.Generated" :: "kotlinx.serialization.SerialName"
        :: "kotlinx.serialization.Serializable"
         :: Kotlin_sdk.Types.imports_of types code_type))
    (List.concat_map
       (several_vocabularies
          ([ t.transport; t.bus ] @ t.others @ [ t.control ]))
       several
    @ [
        vocabulary
          ~docs:
            "Why a transport failed a request: what a server refused, or that \
             none answered."
          t.transport;
        vocabulary ~docs:"Why a bus request did not resolve." t.bus;
      ]
    @ List.map
        (fun (v : Table.vocabulary) -> vocabulary ~docs:v.docs v)
        (t.others @ [ t.control ])
    @ [
        K.function_ ~about:(K.Doc "The code a refusal of `status` fails with.")
          ~visibility:K.Internal
          ~params:[ K.param "status" (K.Type "Int") ]
          ~returns:(K.Type transport) "transportErrorCodeFor"
          (K.Same_line
             (K.When
                {
                  subject = None;
                  branches =
                    List.map
                      (fun (n, code) ->
                        {
                          K.conditions = [ K.Equal (status K.Eq n) ];
                          result = member transport code;
                        })
                      t.exact
                    @ List.map
                        (fun (n, code) ->
                          {
                            K.conditions = [ K.Equal (status K.Ge n) ];
                            result = member transport code;
                          })
                        (Option.to_list t.from)
                    @ [
                        {
                          K.conditions = [];
                          result = member transport t.unclassified;
                        };
                      ];
                }));
        K.function_
          ~about:
            (K.Doc
               "The client code each of CommandError's codes, a failure's own \
                code, becomes.")
          ~visibility:K.Internal
          ~params:[ K.param "code" code_type ]
          ~returns:(K.Type bus) "busRequestCodeOf"
          (K.Same_line
             (K.When
                {
                  subject = Some (K.Name "code");
                  branches =
                    List.map
                      (fun wire ->
                        {
                          K.conditions =
                            [
                              K.Equal
                                (K.Member
                                   (K.Name code_name, Names.variant_of wire));
                            ];
                          result = member bus (List.assoc wire t.wire);
                        })
                      Table.wire_codes;
                }));
        K.property
          ~about:
            (K.Doc
               "The client code of a failure that states no code: one whose \
                code the required table does not recognize is read as stating \
                none.")
          ~visibility:K.Internal ~type_:(K.Type bus)
          ~value:(K.Same_line (member bus t.unrecognized))
          "UNRECOGNIZED_FAILURE";
        K.class_
          ~about:
            (K.Doc
               "A gateway refusal of a limit that is a transport code too: its \
                status, its `LimitRefusal` code, and the transport code it is.")
          ~annotations:[ K.annotation "Generated" ]
          ~visibility:K.Public
          ~constructor:
            (K.constructor
               (List.map
                  (fun (name, type_) ->
                    K.param
                      ~binding:
                        (K.Bound { visibility = K.Public; mutable_ = false })
                      name (K.Type type_))
                  [
                    ("status", "Int");
                    ("code", "String");
                    ("transport", transport);
                  ]))
          K.Data_class "LimitRefusalTransportCode";
        K.property
          ~about:
            (K.Doc
               "Each gateway refusal of a limit that is a transport code too.")
          ~visibility:K.Public
          ~type_:(K.Generic ("List", [ K.Type "LimitRefusalTransportCode" ]))
          ~value:
            (K.Same_line
               (K.call (K.Name "listOf")
                  (List.map
                     (fun (status, limit, (c : Table.code)) ->
                       K.call (K.Name "LimitRefusalTransportCode")
                         [ K.Int status; K.Str limit; member transport c ])
                     t.limit_refusals)))
          "LIMIT_REFUSAL_TRANSPORT_CODES";
      ]
    @ control_answers t
    @ [
        K.property
          ~about:(K.Doc (String.capitalize_ascii Table.codes_by_member_docs))
          ~visibility:K.Public
          ~type_:
            (K.Generic
               ( "Map",
                 [ K.Type "String"; K.Generic ("List", [ K.Type "String" ]) ] ))
          ~value:
            (K.Below
               (K.call (K.Name "mapOf")
                  (List.map
                     (fun (member, codes) ->
                       K.Binary
                         ( K.Str member,
                           K.To,
                           K.call (K.Name "listOf")
                             (List.map (fun c -> K.Str c) codes) ))
                     (Table.codes_by_member t))))
          "CODE_VOCABULARIES";
      ])
