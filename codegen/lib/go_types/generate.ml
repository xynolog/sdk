(* Go types from Protocol's schemas as [Typing] reads them, for the Go SDK's
   package api: a struct per object, a named string, integer or boolean per
   enumeration, with a constant per value, a defined type per named string,
   number, list or map, a named string per code of several vocabularies, made
   from a code of each, and a union per [oneOf] or [anyOf]. A field is a
   pointer where its schema leaves it out or admits null, but one of any type
   and one of the SDK's own error, which hold nil themselves. It spells what
   [Typing] decides, and refuses a form Go has no spelling for.

   A union holds its value as the wire carries it, in the hand-written
   generic [union] (go/api/union.go), whose [From] and [As] take only one of
   its members: each member has the union's marker method, which is all this
   writes of the membership. A member that is no named schema (a text, a
   list, an object written in place) is named after the union. A member
   whose schema states one value of the property its union is told apart by
   says so ([told]), and [From] states it. A generic union is no [union]: it
   is an interface its members have, each a struct ([sealed]).

   The SDK's own error is Go's [error], which every failure of the SDK is,
   a read-once stream is an [io.ReadCloser], and a source of bytes is a
   struct of the function that opens them afresh, as such a stream, and
   their length when it is known; or, where its schema says the host may
   hold them, an interface its two kinds have, that struct and an
   [*os.File] ([source]). A type with no wire form
   ([Typing.has_wire_form]) has no JSON tag and no method that writes it.

   The kinds of id are go/api/ids_gen.go's (the identifiers group), and are
   not written here.

   Each type that holds a list its schema requires gets a [MarshalJSON] that
   writes the list Go holds as nil as [[]]: encoding/json writes a nil slice
   as null, which a required member may not be. An object that keeps the
   members its schema does not name ([AdditionalProperties]) reads and writes
   them through go/api/written.go's [readOpen] and [writeOpen], and a member
   of a generic union is written with the value it is told apart by through
   its [writeTold]. *)

module G = Go_syntax
module T = Typing

let refuse = Definitions.refuse

type state = {
  typing : T.t;
  written : (string, G.decl list) Hashtbl.t;
      (** Every type written, by name, so a schema reached twice is written
          once. *)
  markers : (string, string list) Hashtbl.t;
      (** The unions each member type is a member of. *)
  told : (string, string * string) Hashtbl.t;
      (** The property and value each member of a union told apart states. *)
  marshal : (string, G.decl list) Hashtbl.t;
      (** The methods that write and read a type, by its name. *)
  holders : (string, unit) Hashtbl.t;
      (** Each type of its own that holds a value of another type. *)
  mutable json : bool;  (** Whether a method calls encoding/json. *)
  mutable io : bool;  (** Whether a type is package io's. *)
  mutable os : bool;  (** Whether a type is package os's. *)
}

let named name = G.Named name
let any = named "any"
let string_ = named "string"
let empty_object = "EmptyObject"
let shape what = refuse "%s: a schema shape the generator does not know" what

(* A description, after the name Go's doc comments open with. *)
let doc_of name description =
  match description with
  | Some d -> G.prose (name ^ " " ^ String.trim d)
  | None -> []

(* A value a schema states, as Go writes it. *)
let literal (l : Schema.literal) =
  match l with
  | Schema.String_literal s -> G.Quoted s
  | Schema.Int_literal n -> G.Int n
  | Schema.Bool_literal b -> G.Name (string_of_bool b)

let values ls =
  G.Literal
    {
      of_ = Some (G.Slice any);
      elements = List.map (fun l -> G.element (literal l)) ls;
      layout = G.Inline;
    }

let words ws =
  G.Literal
    {
      of_ = Some (G.Slice string_);
      elements = List.map (fun w -> G.element (G.Quoted w)) ws;
      layout = G.Inline;
    }

(* What a member of a union admits, as go/api/members.go's [signature] holds
   it, stating only what it says. *)
let signature (s : T.signature) =
  let kind =
    match s.kind with
    | T.Text_kind -> "textKind"
    | T.Integer_kind -> "integerKind"
    | T.Number_kind -> "numberKind"
    | T.Boolean_kind -> "booleanKind"
    | T.List_kind -> "listKind"
    | T.Object_kind -> "objectKind"
    | T.Null_kind -> "nullKind"
    | T.Any_kind -> "anyKind"
  in
  let field name value = G.element ~key:(G.Name name) value in
  G.Literal
    {
      of_ = None;
      elements =
        ([ field "kind" (G.Name kind) ]
        @ (if s.required = [] then []
           else [ field "required" (words s.required) ])
        @ (match s.allowed with
          | Some allowed -> [ field "allowed" (words allowed) ]
          | None -> [])
        @ (if s.fixed = [] then []
           else
             [
               field "fixed"
                 (G.Literal
                    {
                      of_ = Some (G.Slice (named "fixedValues"));
                      elements =
                        List.map
                          (fun (p, vs) ->
                            G.element
                              (G.Literal
                                 {
                                   of_ = None;
                                   elements =
                                     [
                                       G.element (G.Quoted p);
                                       G.element (values vs);
                                     ];
                                   layout = G.Inline;
                                 }))
                          s.fixed;
                      layout = G.Inline;
                    });
             ])
        @
        match s.values with
        | Some vs -> [ field "values" (values vs) ]
        | None -> []);
      layout = G.Inline;
    }

let marker union = "memberOf" ^ union
let member_interface union = union ^ "Member"

let mark st member union =
  let unions = Option.value ~default:[] (Hashtbl.find_opt st.markers member) in
  if not (List.mem union unions) then
    Hashtbl.replace st.markers member (unions @ [ union ])

(* [name] of [parameters], each passed as itself. *)
let of_parameters name (parameters : T.parameter list) =
  match parameters with
  | [] -> named name
  | ps -> G.Generic (name, List.map (fun (p : T.parameter) -> named p.name) ps)

(* The type parameters [name]'s schema states. *)
let d_parameters st name = (st.typing.find name).parameters

let identifier st name =
  match (st.typing.find name).form with T.Identifier _ -> true | _ -> false

(* [name] where a type refers to it, declared: never a generic one, which no
   schema refers to without its arguments. *)
let rec named_type st name =
  declare_named st name;
  if d_parameters st name <> [] then
    refuse "%s is generic, and named with no type arguments" name;
  named name

and declare_named st name =
  if (not (identifier st name)) && not (Hashtbl.mem st.written name) then (
    let d = st.typing.find name in
    Hashtbl.replace st.written name [];
    Hashtbl.replace st.written name
      (declaration st name ~parameters:d.parameters
         ~wire:(T.has_wire_form st.typing (T.Named name))
         d.form
         (doc_of name d.node_description)))

(* A type of its own written in place, declared by the name [Typing] gives
   it. *)
and declared st (i : T.inline) =
  if not (Hashtbl.mem st.written i.name) then (
    Hashtbl.replace st.written i.name [];
    Hashtbl.replace st.written i.name
      (declaration st i.name ~parameters:i.parameters
         ~wire:(T.has_wire_form st.typing (T.Inline i))
         i.form
         (doc_of i.name i.node_description)));
  of_parameters i.name i.parameters

(* [name]'s type parameters, each with its constraint: the type its schema
   says a value of it always is, a union by its member interface, else
   any. *)
and type_params st (parameters : T.parameter list) =
  List.map
    (fun (p : T.parameter) ->
      ( p.name,
        match p.bound with
        | None -> any
        | Some bound -> (
            let t = named_type st bound in
            match (st.typing.find bound).form with
            | T.Union u when not (Deviations.text_union u) ->
                named (member_interface bound)
            | _ -> t) ))
    parameters

and empty st =
  if not (Hashtbl.mem st.written empty_object) then
    Hashtbl.replace st.written empty_object
      [
        G.Type
          {
            params = [];
            doc = G.prose (empty_object ^ " is an object with no properties.");
            name = empty_object;
            def = G.Struct { fields = []; spacing = Packed };
          };
      ];
  named empty_object

(* The Go type of a value of [ty], without the pointer its field may be,
   [what] holding it. *)
and type_of st what (ty : T.ty) =
  match ty with
  | T.Named name -> named_type st name
  | T.Parameter p -> named p.name
  | T.Sdk_error -> named "error"
  | T.Source _ ->
      refuse "%s: a source of bytes in place, which no schema names a type of"
        what
  | T.Stream ->
      st.io <- true;
      named "io.ReadCloser"
  | T.Any -> any
  | T.Nullable inner -> type_of st what inner
  | T.Inline i -> in_place st what i
  | T.Scalar (T.Text { binary = true; _ }) -> G.Slice (named "byte")
  | T.Scalar (T.Text _) -> string_
  | T.Scalar (T.Code [ vocabulary ]) ->
      named (snd (Code_names.named vocabulary))
  | T.Scalar (T.Code vocabularies) ->
      refuse
        "%s: a code of several vocabularies (%s) in place, which no schema \
         names a type of"
        what
        (String.concat ", " vocabularies)
  | T.Scalar T.Boolean -> named "bool"
  | T.Scalar T.Number -> named "float64"
  | T.Scalar (T.Integer _) -> named "int"
  | T.Null -> refuse "%s: null alone" what
  | T.List items -> G.Slice (type_of st what items)
  | T.Nothing -> shape what

(* A schema in place: a type of its own where it names members, states
   values or is a union of more than text; the empty object where it may
   hold no member; and otherwise a map of the values it may hold. *)
and in_place st what (i : T.inline) =
  match (i.form, i.composition) with
  | _, Some _ | (T.Record _ | T.Enum _), None -> declared st i
  | T.Union u, None ->
      if Deviations.text_union u then string_ else declared st i
  | form, None when T.holds_none form -> empty st
  | T.Empty _, None -> G.Map (string_, any)
  | T.Map { key; value }, None -> map_of st what key value
  | (T.Alias _ | T.Identifier _ | T.Json), None -> shape what

and declaration st name ~parameters ~wire (form : T.form) doc =
  (* A type of its own, not an alias, that holds a value of [held]
     ([Typing.holds_another]): the required table holds a value of it to
     whatever rules its schema states. *)
  let holding held =
    if List.mem name (T.keys st.typing) then
      refuse "%s holds a value of another type, and keys a map" name;
    Hashtbl.replace st.holders name ();
    [ G.Type { params = []; doc; name; def = G.Is held } ]
  in
  match form with
  | T.Record { members; rest } ->
      structure st name ~parameters ~wire ~told:None members rest doc
  | T.Union u when parameters <> [] -> sealed st name ~parameters ~wire u doc
  | _ when parameters <> [] ->
      refuse "%s: a generic schema other than a struct of members" name
  | T.Union u -> union_declaration st name u doc
  | T.Enum { base; values; docs } -> enumeration name base values docs doc
  | form when Option.is_some (T.several_vocabularies form) ->
      several_vocabularies name (Option.get (T.several_vocabularies form)) doc
  | T.Alias ty when T.holds_another st.typing name ->
      holding (type_of st name ty)
  | T.Map { key; value } when T.holds_another st.typing name ->
      holding (map_of st name key value)
  | T.Alias (T.Source { held }) -> source st name ~held doc
  | T.Alias ((T.Scalar _ | T.List _ | T.Stream) as ty) when not wire ->
      (* Never JSON, a read-once stream: nothing to hold it to. *)
      [ G.Aliases { doc; specs = [ (name, type_of st name ty) ] } ]
  | T.Map _ | T.Empty { rest = T.Open | T.Of _; none = false } ->
      refuse "%s: a map that holds no value of another type" name
  | T.Empty _ ->
      (* One that holds no member, or says nothing of the members it does
         not name, which are read past. *)
      [
        G.Type
          {
            params = [];
            doc;
            name;
            def = G.Struct { fields = []; spacing = Packed };
          };
      ]
  | T.Alias _ | T.Identifier _ | T.Json -> shape name

(* A source of bytes. Produced, a struct, since Go has no type expression of
   a function and a length together: each call of [Open] is a stream of them
   from the first byte; its [Length], nil when it is not known. Where the host
   may hold them, an interface each kind has, as [sealed]'s, with no
   [Discriminator], since it has no wire form: the produced struct, and an
   [*os.File] the host holds, which the SDK reads at offsets of its own and
   never closes. *)
and source st name ~held doc =
  let produced_fields : G.field list =
    [
      {
        doc =
          G.prose
            "Open opens the bytes afresh, from the first byte. Whoever opens \
             them closes what it opened.";
        names = [ "Open" ];
        type_ = G.Func_type ([], [ type_of st name T.Stream; named "error" ]);
        tag = None;
      };
      {
        doc =
          G.prose
            "Length is how many bytes every opening gives: nil when that is \
             not known.";
        names = [ "Length" ];
        type_ = G.Pointer (named "int64");
        tag = None;
      };
    ]
  in
  let kind kind_name kind_doc fields =
    if Hashtbl.mem st.written kind_name then
      refuse "%s: its kind %s is another type's name" name kind_name;
    mark st kind_name name;
    Hashtbl.replace st.written kind_name
      [
        G.Type
          {
            params = [];
            doc = G.prose (kind_name ^ " " ^ kind_doc);
            name = kind_name;
            def = G.Struct { fields; spacing = Packed };
          };
      ];
    kind_name
  in
  if held then (
    st.os <- true;
    let kinds =
      [
        kind "HeldBytes"
          "are bytes the host holds, in a file its caller opened and closes. \
           The SDK reads them from the first byte each time they are sent, at \
           offsets of its own, so the file's own offset never moves, and never \
           closes it. Their length is the file's size as the upload begins."
          [
            {
              doc = G.prose "File is the file the bytes are held in.";
              names = [ "File" ];
              type_ = G.Pointer (named "os.File");
              tag = None;
            };
          ];
        kind "ProducedBytes"
          "are bytes the SDK opens and reads, from the first byte, each time \
           they are sent."
          produced_fields;
      ]
    in
    [
      G.Type
        {
          params = [];
          doc =
            (match doc with [] -> [] | said -> said @ [ G.Line "" ])
            @ G.prose ("Its kinds are " ^ String.concat ", " kinds ^ ".");
          name;
          def = G.Interface [ G.method_ (marker name) [] ];
        };
    ])
  else
    [
      G.Type
        {
          params = [];
          doc;
          name;
          def = G.Struct { fields = produced_fields; spacing = Packed };
        };
    ]

(* A code of several vocabularies, written as each vocabulary is
   (go/api/errorcodes_gen.go): a named string, read and written as the
   code's text. Its values are the vocabularies' codes, which share none: it
   is made from a code of each by [<name>Of<Vocabulary>], and a reader holds
   one it reads to them by the required table. *)
and several_vocabularies name vocabularies doc =
  G.Type { params = []; doc; name; def = G.Is string_ }
  :: List.map
       (fun vocabulary ->
         let member = snd (Code_names.named vocabulary) in
         G.func
           ~doc:
             (G.prose
                (Printf.sprintf "%sOf%s is code, a code of %s, as a %s." name
                   (Naming.variant vocabulary)
                   vocabulary name))
           ~params:[ ("code", named member) ]
           ~results:(G.Unnamed [ named name ])
           (name ^ "Of" ^ Naming.variant vocabulary)
           (G.Block [ G.Return [ G.Convert (named name, G.Name "code") ] ]))
       vocabularies

(* A map whose keys are each a [key], where it says. *)
and map_of st what key value =
  G.Map
    ( (match key with
      | Some key -> type_of st (what ^ ".key") key
      | None -> string_),
      type_of st what value )

(* A named enumeration: its type, a constant per value named after it, each
   with what it means where a table says, and [Valid], whether a value is one
   of them. *)
and enumeration name (base : T.scalar option) values docs doc =
  let base, literal =
    match base with
    | Some (T.Text _) ->
        ( "string",
          function
          | Schema.String_literal v -> (Naming.variant v, G.Quoted v)
          | _ -> refuse "%s: a value of no string enumeration" name )
    | Some (T.Integer _) ->
        ( "int",
          function
          | Schema.Int_literal v -> (Naming.variant (string_of_int v), G.Int v)
          | _ -> refuse "%s: a value of no integer enumeration" name )
    | Some T.Boolean ->
        ( "bool",
          function
          | Schema.Bool_literal v ->
              (Naming.variant (string_of_bool v), G.Name (string_of_bool v))
          | _ -> refuse "%s: a value of no boolean enumeration" name )
    | Some (T.Number | T.Code _) | None ->
        refuse "%s: an enumeration of a type the generator does not know" name
  in
  let constants =
    List.map
      (fun v ->
        let suffix, value = literal v in
        (name ^ suffix, value))
      values
  in
  let names = List.map fst constants in
  List.iteri
    (fun i c ->
      if List.mem c (List.filteri (fun j _ -> j < i) names) then
        refuse "%s: two values are both the constant %s" name c)
    names;
  [
    G.Type { params = []; doc; name; def = G.Is (named base) };
    G.Consts
      {
        doc = G.prose ("The values of " ^ name ^ ".");
        specs =
          List.mapi
            (fun i (c, value) ->
              let doc =
                match docs with
                | Some docs -> G.prose (c ^ ": " ^ List.nth docs i)
                | None -> []
              in
              G.spec ~doc ~type_:(named name) c value)
            constants;
        spacing = Packed;
      };
    G.func
      ~doc:(G.prose ("Valid is whether e is one of " ^ name ^ "'s values."))
      ~receiver:("e", named name)
      ~results:(G.Unnamed [ named "bool" ])
      "Valid"
      (G.Block
         [
           G.Switch
             {
               tag = Some (G.Name "e");
               cases =
                 [
                   ( List.map (fun c -> G.Name c) names,
                     [ G.Return [ G.Name "true" ] ] );
                 ];
               default = None;
             };
           G.Return [ G.Name "false" ];
         ]);
  ]

(* A struct of [members]: written as JSON by its tags where it has a wire
   form ([wire]), and a member of a union told apart by a property ([told]),
   which it states by being of its type, without the property. *)
and structure st name ~parameters ~wire ~told (members : T.member list)
    (rest : T.rest) doc =
  let members =
    match told with
    | None -> members
    | Some (property, _) ->
        List.filter (fun (m : T.member) -> m.wire <> property) members
  in
  let open_ =
    match rest with
    | T.Open -> true
    | T.Closed | T.Unstated -> false
    | T.Of _ ->
        refuse
          "%s: properties beside additionalProperties of a schema, which the \
           generator does not know"
          name
  in
  let fields =
    List.map
      (fun (m : T.member) ->
        let field = Text.pascal m.wire in
        let t = type_of st (m.owner ^ "." ^ m.wire) m.ty in
        let nullable = match m.ty with T.Nullable _ -> true | _ -> false in
        let holds_nil = t = any || m.ty = T.Sdk_error in
        let held =
          if (m.required && not nullable) || holds_nil then t else G.Pointer t
        in
        let tag =
          if not wire then None
          else if m.required then Some (Printf.sprintf "json:%S" m.wire)
          else Some (Printf.sprintf "json:%S" (m.wire ^ ",omitempty"))
        in
        ( (field, m.required && not nullable, t),
          {
            G.doc = doc_of field m.node_description;
            names = [ field ];
            type_ = held;
            tag;
          } ))
      members
  in
  let names = List.map (fun ((f, _, _), _) -> f) fields in
  List.iteri
    (fun i f ->
      if List.mem f (List.filteri (fun j _ -> j < i) names) then
        refuse "%s: two properties are named %s in Go" name f)
    names;
  let rest =
    if open_ then
      [
        {
          G.doc =
            G.prose
              "AdditionalProperties is every member the schema does not name, \
               as it came.";
          names = [ "AdditionalProperties" ];
          type_ = G.Map (string_, any);
          tag = Some "json:\"-\"";
        };
      ]
    else []
  in
  let lists =
    List.filter_map
      (fun ((field, held_as_value, t), _) ->
        match t with G.Slice _ when held_as_value -> Some field | _ -> None)
      fields
  in
  if wire then marshalers st name ~parameters ~lists ~open_ ~told
  else if open_ then
    refuse "%s keeps the members its schema does not name, and is no JSON" name;
  [
    G.Type
      {
        params = type_params st parameters;
        doc;
        name;
        def = G.Struct { fields = List.map snd fields @ rest; spacing = Packed };
      };
  ]

(* How [name] is written, where it holds a list its schema requires, keeps
   the members its schema does not name or is a member of a union told apart
   by a property, which it is written with; and how an object that keeps
   them is read. *)
and marshalers st name ~parameters ~lists ~open_ ~told =
  let v = G.Name "v" in
  let self = of_parameters name parameters in
  let listed =
    List.map
      (fun field ->
        G.Assign
          (G.Name ("v." ^ field), G.call "listOf" [ G.Name ("v." ^ field) ]))
      lists
  in
  let written = G.Convert (named "written", v) in
  let write =
    if lists = [] && (not open_) && told = None then []
    else
      [
        G.func
          ~doc:
            (G.prose
               (match told with
               | Some (property, value) ->
                   "MarshalJSON writes v with the `" ^ property ^ "` " ^ value
                   ^
                   if lists = [] then "."
                   else
                     ", each list its schema requires that Go holds as nil \
                      written as the empty list."
               | None when open_ ->
                   "MarshalJSON writes v with the members its schema does not \
                    name, and each list its schema requires that Go holds as \
                    nil as the empty list."
               | None ->
                   "MarshalJSON writes v, each list its schema requires that \
                    Go holds as nil written as the empty list."))
          ~receiver:("v", self)
          ~results:(G.Unnamed [ G.Slice (named "byte"); named "error" ])
          "MarshalJSON"
          (G.Block
             ((G.Local_type ("written", self) :: listed)
             @ [
                 G.Return
                   [
                     (match told with
                     | Some _ when open_ ->
                         refuse
                           "%s: a member of a union told apart by a property \
                            that keeps the members its schema does not name"
                           name
                     | Some (property, value) ->
                         G.call "writeTold"
                           [ written; G.Quoted property; G.Quoted value ]
                     | None when open_ ->
                         G.call "writeOpen"
                           [ written; G.Name "v.AdditionalProperties" ]
                     | None ->
                         st.json <- true;
                         G.call "json.Marshal" [ written ]);
                   ];
               ]));
      ]
  in
  let read =
    if not open_ then []
    else
      [
        G.func
          ~doc:
            (G.prose
               "UnmarshalJSON reads v, and each member its schema does not \
                name into its AdditionalProperties.")
          ~receiver:("v", G.Pointer self)
          ~params:[ ("raw", G.Slice (named "byte")) ]
          ~results:(G.Unnamed [ named "error" ])
          "UnmarshalJSON"
          (G.Block
             [
               G.Local_type ("read", self);
               G.Return
                 [
                   G.call "readOpen"
                     [
                       G.Name "raw";
                       G.Convert (G.Pointer (named "read"), v);
                       G.Unary (G.Address, G.Name "v.AdditionalProperties");
                     ];
                 ];
             ]);
      ]
  in
  if write @ read <> [] then Hashtbl.replace st.marshal name (write @ read)

and union_declaration st name (u : T.union) doc =
  let told_apart =
    Option.map (fun (t : T.tag) -> (t.property, t.values)) u.tag
  in
  (* The Go type a member that is a number or a boolean is. *)
  let scalar (ty : T.ty) =
    match ty with
    | T.Scalar s | T.Inline { form = T.Enum { base = Some s; _ }; _ } -> (
        match s with
        | T.Integer _ -> Some "int"
        | T.Number -> Some "float64"
        | T.Boolean -> Some "bool"
        | T.Text _ | T.Code _ -> None)
    | _ -> None
  in
  let member_types =
    List.fold_left
      (fun acc (b : T.branch) ->
        (* A member that is no named schema, as a type of its own named for
           its variant. *)
        let declare what held =
          let t = name ^ b.variant in
          Hashtbl.replace st.written t
            [
              G.Type
                {
                  params = [];
                  doc = G.prose (t ^ " is a " ^ name ^ " that is " ^ what ^ ".");
                  name = t;
                  def = G.Is held;
                };
            ];
          t
        in
        let t =
          match (b.ty, scalar b.ty) with
          | T.Named target, _ ->
              if T.admits_only_text b && not (identifier st target) then
                refuse
                  "%s: its member %s is text, which Go holds as a string that \
                   can be a member of no union"
                  name target;
              ignore (named_type st target);
              target
          | T.Inline { form; composition = None; _ }, _ when T.holds_none form
            ->
              ignore (empty st);
              empty_object
          | _ when T.admits_only_text b -> declare "text" string_
          | T.List _, _ -> declare "a list" (type_of st name b.ty)
          | ( T.Inline
                {
                  form = T.Record _ | T.Empty _ | T.Map _ | T.Union _ | T.Enum _;
                  _;
                },
              _ ) -> (
              match type_of st name b.ty with
              | G.Named t -> t
              | held -> declare "an object" held)
          | _, Some held ->
              declare (String.lowercase_ascii b.variant) (named held)
          | _ -> refuse "%s: a union member the generator does not know" name
        in
        if List.mem t acc then
          refuse "%s: two members are both the type %s" name t;
        acc @ [ t ])
      [] u.branches
  in
  List.iter (fun t -> mark st t name) member_types;
  (match told_apart with
  | None -> ()
  | Some (property, values) ->
      List.iter2
        (fun t -> function
          | [ tag ] -> (
              match Hashtbl.find_opt st.told t with
              | Some stated when stated <> (property, tag) ->
                  refuse
                    "%s: its member %s states the `%s` %s, and another union's \
                     the `%s` %s"
                    name t property tag (fst stated) (snd stated)
              | _ -> Hashtbl.replace st.told t (property, tag))
          | _ -> ())
        member_types values);
  let interface = member_interface name in
  if List.mem interface member_types then
    refuse "%s: its member %s takes the name of its members' interface" name
      interface;
  let discriminated =
    match told_apart with
    | None -> []
    | Some (property, _) ->
        [
          G.func
            ~doc:
              (G.prose
                 ("Discriminator is the `" ^ property ^ "` this value states."))
            ~receiver:("u", named name)
            ~results:(G.Unnamed [ named "string"; named "error" ])
            "Discriminator"
            (G.One_line (G.Return [ G.call "u.stated" [ G.Quoted property ] ]));
        ]
  in
  (match T.apart_by_pattern_only u with
  | Some (a, b) ->
      refuse
        "%s: its members %s and %s are told apart only by a pattern, which the \
         Go SDK does not read"
        name a b
  | None -> ());
  let members = String.uncapitalize_ascii name ^ "Members" in
  let table =
    G.Var
      (G.spec
         ~doc:
           (G.prose
              (members ^ " is what each member of " ^ name
             ^ " admits, and how a value of it is read."))
         members
         (G.Literal
            {
              of_ = Some (G.Slice (named "unionMember"));
              elements =
                List.map2
                  (fun t (b : T.branch) ->
                    G.element
                      (G.Literal
                         {
                           of_ = None;
                           elements =
                             [
                               G.element (G.Quoted t);
                               G.element
                                 (G.Instance (G.Name "readAs", [ named t ]));
                               G.element
                                 (G.Literal
                                    {
                                      of_ = Some (G.Slice (named "signature"));
                                      elements =
                                        List.map
                                          (fun s -> G.element (signature s))
                                          b.signature;
                                      layout = G.Inline;
                                    });
                             ];
                           layout = G.Inline;
                         }))
                  member_types u.branches;
              layout = G.Lines G.Packed;
            }))
  in
  let member =
    G.func
      ~doc:
        (G.prose
           "Member is the member this value is: the one whose schema admits it.")
      ~receiver:("u", named name)
      ~results:(G.Unnamed [ any; named "error" ])
      "Member"
      (G.One_line
         (G.Return [ G.call "u.member" [ G.Quoted name; G.Name members ] ]))
  in
  [
    G.Type
      {
        params = [];
        doc;
        name;
        def =
          G.Struct
            {
              fields =
                [
                  {
                    doc = [];
                    names = [];
                    type_ = G.Generic ("union", [ named interface ]);
                    tag = None;
                  };
                ];
              spacing = G.Packed;
            };
      };
    G.Type
      {
        params = [];
        doc =
          G.prose
            (interface ^ " is a member of " ^ name ^ ": "
            ^ String.concat ", " member_types
            ^ ".");
        name = interface;
        def = G.Interface [ G.method_ (marker name) [] ];
      };
  ]
  @ discriminated @ [ member; table ]

(* A generic union: an interface each of its members has, generic in what the
   union is, and a struct per member, each an object written in place that
   states its one value of the property the union is told apart by by being
   of its type. Go's [union] holds a value as the wire carries it, read by a
   table of what each member admits, which no generic type has; and a union
   with no wire form holds no JSON. Where it has one, each member is written
   with the property ([structure]'s [told]). *)
and sealed st name ~parameters ~wire (u : T.union) doc =
  let property, tags =
    match u.tag with
    | Some { property; values } ->
        ( property,
          List.map
            (function
              | [ tag ] -> tag
              | _ ->
                  refuse
                    "%s: a member of a generic union states no one value of \
                     `%s`"
                    name property)
            values )
    | None -> refuse "%s: a generic union told apart by no property" name
  in
  let held =
    List.map (fun (p : T.parameter) -> ("", named p.name)) parameters
  in
  let member_types =
    List.map2
      (fun (b : T.branch) tag ->
        match b.ty with
        | T.Inline
            ({ form = T.Record { members; rest }; composition = None; _ } as i)
          ->
            let self = of_parameters i.name parameters in
            let methods =
              G.Adjacent
                [
                  G.func ~receiver:("", self) ~params:held (marker name) G.Empty;
                  G.func ~receiver:("", self) ~results:(G.Unnamed [ string_ ])
                    "Discriminator" (G.One_line (G.Return [ G.Quoted tag ]));
                ]
            in
            Hashtbl.replace st.written i.name [];
            Hashtbl.replace st.written i.name
              (structure st i.name ~parameters ~wire
                 ~told:(Some (property, tag))
                 members rest
                 (doc_of i.name i.node_description)
              @ [ methods ]);
            i.name
        | _ ->
            refuse
              "%s: its member %s is no object written in place, which each \
               member of a generic union is"
              name b.variant)
      u.branches tags
  in
  [
    G.Type
      {
        params = type_params st parameters;
        doc =
          (match doc with [] -> [] | said -> said @ [ G.Line "" ])
          @ G.prose ("Its members are " ^ String.concat ", " member_types ^ ".");
        name;
        def =
          G.Interface
            [
              G.method_ (marker name) held;
              G.method_
                ~doc:
                  (G.prose
                     ("Discriminator is the `" ^ property
                    ^ "` this value states."))
                ~results:(G.Unnamed [ string_ ]) "Discriminator" [];
            ];
      };
  ]

(* The methods that make each member type a member of its unions, and say the
   value it is told apart by. *)
let membership st t =
  let markers =
    List.map
      (fun union -> G.func ~receiver:("", named t) (marker union) G.Empty)
      (Option.value ~default:[] (Hashtbl.find_opt st.markers t))
  in
  let told =
    match Hashtbl.find_opt st.told t with
    | None -> []
    | Some (property, value) ->
        [
          G.func
            ~receiver:("", named t)
            ~results:(G.Unnamed [ named "string"; named "string" ])
            "told"
            (G.One_line (G.Return [ G.Quoted property; G.Quoted value ]));
        ]
  in
  match markers @ told with [] -> [] | methods -> [ G.Adjacent methods ]

type generated = {
  decls : G.decl list;
  imports : string list;
  declared : (string * string option) list;
      (** Every type the file declares, and what it is an alias of, if it is
          one. *)
  holders : string list;
      (** Every type of its own that holds a value of another type, which the
          required table must hold a value of to its schema. *)
}

let state typing =
  {
    typing;
    written = Hashtbl.create 1024;
    markers = Hashtbl.create 256;
    told = Hashtbl.create 64;
    marshal = Hashtbl.create 64;
    holders = Hashtbl.create 16;
    json = false;
    io = false;
    os = false;
  }

(* The Go type of a value of [ty], [what] holding it, without the pointer
   its place may make it, as package api's types name it. *)
let held (typing : T.t) what ty = type_of (state typing) what ty

(* Every type of [typing]'s generation, with every type written in place
   within them, in the order of their names. *)
let generate (typing : T.t) =
  let st = state typing in
  List.iter (declare_named st) typing.names;
  let names =
    List.sort_uniq String.compare
      (Hashtbl.fold (fun n _ acc -> n :: acc) st.written []
      @ Hashtbl.fold (fun n _ acc -> n :: acc) st.markers [])
  in
  let decls =
    List.concat_map
      (fun n ->
        Option.value ~default:[] (Hashtbl.find_opt st.written n)
        @ membership st n
        @ Option.value ~default:[] (Hashtbl.find_opt st.marshal n))
      names
  in
  let declared =
    List.concat_map
      (function
        | G.Type { name; _ } -> [ (name, None) ]
        | G.Aliases { specs; _ } ->
            List.map (fun (n, t) -> (n, Some (G.type_text t))) specs
        | _ -> [])
      decls
  in
  {
    decls;
    imports =
      ((if st.json then [ "encoding/json" ] else [])
      @ (if st.io then [ "io" ] else [])
      @ if st.os then [ "os" ] else []);
    declared;
    holders =
      List.sort String.compare
        (Hashtbl.fold (fun n () acc -> n :: acc) st.holders []);
  }
