(* What each component requires, as the Rust SDK holds it
   (rust/sdk/src/required.rs): a reference by [reference], a value of some
   kinds that states nothing else by [of], and any other shape a Shape whose
   parts it does not state are NONE's, its parts in the order the table
   states them. A shape rustfmt cannot lay out where it is nested is a
   constant of its own, named by its place, and its place names it. *)

module R = Rust_syntax

let path = "rust/sdk/src/generated/required.rs"
let some e = R.call "Some" [ e ]
let slice items = R.Ref_of (R.Array items)
let strings names = slice (List.map (fun n -> R.Str n) names)

let literal : Schema.literal -> R.expr = function
  | String_literal s -> R.call "Listed::Text" [ R.Str s ]
  | Int_literal n -> R.call "Listed::Number" [ R.Float (float_of_int n) ]
  | Bool_literal b -> R.call "Listed::Boolean" [ R.Bool b ]

(* The constant a shape is at [place] when it is one of its own: the
   place's steps, each in capitals, joined by underscores. *)
let constant_name place =
  String.concat "_"
    (List.map
       (fun step ->
         String.uppercase_ascii
           (String.concat ""
              (List.of_seq
                 (Seq.filter_map
                    (fun c ->
                      match c with
                      | 'a' .. 'z' | '0' .. '9' -> Some (String.make 1 c)
                      | 'A' .. 'Z' -> Some ("_" ^ String.make 1 c)
                      | _ -> Some "_")
                    (String.to_seq step)))))
       place)
  |> String.split_on_char '_'
  |> List.filter (fun s -> s <> "")
  |> String.concat "_"

(* The shapes [b] holds, each by the step from [b] to it. *)
let children (b : Shape.body) =
  b.members
  @ Option.fold ~none:[] ~some:(fun s -> [ ("items", s) ]) b.items
  @ Option.fold ~none:[] ~some:(fun s -> [ ("values", s) ]) b.values
  @ List.mapi (fun i s -> ("oneOf" ^ string_of_int i, s)) b.one_of
  @ List.mapi (fun i s -> ("allOf" ^ string_of_int i, s)) b.all_of
  @ Option.fold ~none:[] ~some:(fun s -> [ ("names", s) ]) b.names

(* How deep [s] nests shapes. *)
let rec depth : Shape.shape -> int = function
  | Ref _ -> 0
  | Shape b ->
      1 + List.fold_left (fun m (_, s) -> max m (depth s)) 0 (children b)

(* [s] at [place], each shape within it whose place [constant] names written
   as that constant. *)
let rec shape ~constant ~place : Shape.shape -> R.expr = function
  | Ref name -> R.call "reference" [ R.Str name ]
  | Shape b -> (
      let shape step s =
        let place = place @ [ step ] in
        match constant place with
        | Some name -> R.p name
        | None -> shape ~constant ~place s
      in
      let part name write = Option.map (fun v -> (name, write v)) in
      let nonempty name write = function
        | [] -> None
        | items -> Some (name, write items)
      in
      let max = function Some m -> some (R.Int m) | None -> R.p "None" in
      let rec term : Shape.term -> R.expr = function
        | Step s ->
            R.call "Term::Step"
              [
                R.Struct
                  ( [ "Step" ],
                    [
                      ( "of",
                        slice
                          (List.map
                             (fun (lo, hi) -> R.Tuple [ R.Int lo; R.Int hi ])
                             s.of_) );
                      ("min", R.Int s.min);
                      ("max", max s.max);
                    ],
                    None );
              ]
        | Group g ->
            R.call "Term::Group"
              [
                R.Struct
                  ( [ "Group" ],
                    [
                      ( "either",
                        slice
                          (List.map
                             (fun terms -> slice (List.map term terms))
                             g.either) );
                      ("min", R.Int g.min);
                      ("max", max g.max);
                    ],
                    None );
              ]
      in
      let fields =
        List.filter_map Fun.id
          [
            part "kinds"
              (fun ks ->
                some
                  (slice
                     (List.map
                        (fun k ->
                          R.Path
                            [
                              "Kind";
                              String.capitalize_ascii (Shape.kind_name k);
                            ])
                        ks)))
              b.kinds;
            part "recognized" (fun names -> some (strings names)) b.recognized;
            part "enumeration"
              (fun vs -> some (slice (List.map literal vs)))
              b.enum;
            part "pattern"
              (fun terms -> some (slice (List.map term terms)))
              b.pattern;
            part "min_length" (fun n -> some (R.Int n)) b.min_length;
            part "max_length" (fun n -> some (R.Int n)) b.max_length;
            part "minimum" (fun n -> some (R.Float n)) b.minimum;
            part "maximum" (fun n -> some (R.Float n)) b.maximum;
            part "min_items" (fun n -> some (R.Int n)) b.min_items;
            part "max_items" (fun n -> some (R.Int n)) b.max_items;
            part "required" strings b.required;
            nonempty "members"
              (fun members ->
                slice
                  (List.map
                     (fun (name, s) -> R.Tuple [ R.Str name; shape name s ])
                     members))
              b.members;
            part "closed" (fun names -> some (strings names)) b.closed;
            part "items" (fun s -> some (R.Ref_of (shape "items" s))) b.items;
            part "values" (fun s -> some (R.Ref_of (shape "values" s))) b.values;
            nonempty "one_of"
              (fun shapes ->
                slice
                  (List.mapi
                     (fun i -> shape ("oneOf" ^ string_of_int i))
                     shapes))
              b.one_of;
            part "discriminator"
              (fun (d : Shape.discriminator) ->
                some
                  (R.Struct
                     ( [ "Discriminator" ],
                       [
                         ("property", R.Str d.property);
                         ( "mapping",
                           slice
                             (List.map
                                (fun (v, i) -> R.Tuple [ R.Str v; R.Int i ])
                                d.mapping) );
                       ],
                       None )))
              b.discriminator;
            nonempty "all_of"
              (fun shapes ->
                slice
                  (List.mapi
                     (fun i -> shape ("allOf" ^ string_of_int i))
                     shapes))
              b.all_of;
            nonempty "not_all"
              (fun sets -> slice (List.map strings sets))
              b.not_all;
            part "min_members" (fun n -> some (R.Int n)) b.min_members;
            part "max_members" (fun n -> some (R.Int n)) b.max_members;
            part "names" (fun s -> some (R.Ref_of (shape "names" s))) b.names;
          ]
      in
      match fields with
      | [ ("kinds", R.Call (_, [ kinds ])) ] -> R.call "of" [ kinds ]
      | _ -> R.Struct ([ "Shape" ], fields, Some (R.p "NONE")))

let schemas_type =
  R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; R.named "Shape" ]))

let schemas entries =
  R.Const
    {
      doc = [];
      attrs = [];
      vis = Pub_crate;
      name = "SCHEMAS";
      ty = schemas_type;
      value = slice entries;
    }

let constant name value =
  R.Const
    { doc = []; attrs = []; vis = Private; name; ty = R.named "Shape"; value }

(* Whether rustfmt lays [item] out as Rust_syntax writes it. *)
let fits item =
  match R.text ~header:[] [ item ] with
  | _ -> true
  | exception Invalid_argument _ -> false

(* The entry [name] holds, and the constants it needs, each the shape at a
   place that rustfmt cannot lay out nested: of the shapes within, the
   deepest first, each written as a constant, until what is left fits. *)
let entry (name, s) =
  let constants : (string list * R.expr) list ref = ref [] in
  let constant_at place =
    Option.map (fun _ -> constant_name place) (List.assoc_opt place !constants)
  in
  let rec lay ~test place s =
    let laid () = shape ~constant:constant_at ~place s in
    if not (test (laid ())) then
      match s with
      | Shape.Ref _ -> ()
      | Shape b ->
          let rec hoist = function
            | [] -> ()
            | (step, child) :: rest ->
                let place = place @ [ step ] in
                lay
                  ~test:(fun e -> fits (constant (constant_name place) e))
                  place child;
                constants :=
                  !constants
                  @ [ (place, shape ~constant:constant_at ~place child) ];
                if not (test (laid ())) then hoist rest
          in
          hoist
            (List.stable_sort
               (fun (_, a) (_, b) -> compare (depth b) (depth a))
               (children b))
  in
  let tuple e = R.Tuple [ R.Str name; e ] in
  (* Beside another, as in the table: rustfmt lays an array's only item nearer
     the margin than one of several. *)
  lay ~test:(fun e -> fits (schemas [ tuple e; tuple e ])) [ name ] s;
  ( tuple (shape ~constant:constant_at ~place:[ name ] s),
    List.map (fun (place, e) -> constant (constant_name place) e) !constants )

let file (shapes : (string * Shape.shape) list) =
  let entries = List.map entry shapes in
  let constants = List.concat_map snd entries in
  {
    Output.path;
    text =
      R.text
        ~header:(Banner.lines ~from_:Table.authority __FILE__)
        (schemas (List.map fst entries)
        :: List.concat_map (fun c -> [ R.Blank; c ]) constants);
  }
