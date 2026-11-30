(* The form a service account posts with a client secret
   (session/ClientSecretForm.json), read once into its members, refusing a
   keyword the reader does not know; and the client assertion's grant, which
   its grant_type states. *)

let form = "session/ClientSecretForm.json"

(* What a member holds: a scalar by its JSON Schema type, or one of some
   words. *)
type held = Scalar of Schema.type_name | Word of string list
type member = { name : string; held : held; required : bool }

type t = {
  form : member list;  (** The client secret form's members, in order. *)
  grant_type : string;  (** The client assertion's grant. *)
}

let words_of literals =
  List.fold_right
    (fun literal rest ->
      match (literal, rest) with
      | Schema.String_literal w, Some rest -> Some (w :: rest)
      | _ -> None)
    literals (Some [])

let derive (spec : Spec.t) =
  let refusals : Decode.error list ref = ref [] in
  let refuse pointer message =
    refusals := { Decode.file = form; pointer; message } :: !refusals
  in
  (* The keywords a schema states beyond what it holds: what is said of it.
     A scalar's bounds and pattern no reader reads. *)
  let described s =
    List.filter (fun k -> k <> "description") (Schema.keywords s)
  in
  let held pointer = function
    | Schema.Schema ({ type_ = Some [ String ]; enum = Some literals; _ } as l)
      when described l = [ "type"; "enum" ] -> (
        match words_of literals with
        | Some words -> Some (Word words)
        | None ->
            refuse pointer "is no enum of words";
            None)
    | Schema.Schema ({ type_ = Some [ t ]; _ } as l)
      when List.for_all
             (fun k ->
               List.mem k
                 [
                   "type";
                   "minimum";
                   "maximum";
                   "minLength";
                   "maxLength";
                   "pattern";
                 ])
             (described l)
           && t <> Schema.Array && t <> Schema.Object ->
        Some (Scalar t)
    | _ ->
        refuse pointer "holds what no member of the form is stated as";
        None
  in
  let members =
    match List.assoc_opt form spec.schemas with
    | Some (Schema.Schema ({ properties = Some properties; _ } as s))
      when s.type_ = Some [ Object ]
           && (match s.additional_properties with
             | None | Some (Schema.Boolean_schema false) -> true
             | Some _ -> false)
           && List.for_all
                (fun k ->
                  List.mem k
                    [
                      "title";
                      "type";
                      "properties";
                      "required";
                      "additionalProperties";
                    ])
                (described s) ->
        let required = Option.value s.required ~default:[] in
        List.iter
          (fun r ->
            if not (List.mem_assoc r properties) then
              refuse "/required" ("requires " ^ r ^ ", which it has not"))
          required;
        List.filter_map
          (fun (name, schema) ->
            Option.map
              (fun held -> { name; held; required = List.mem name required })
              (held ("/properties/" ^ Decode.escape name) schema))
          properties
    | _ ->
        refuse "" "is no object of named members";
        []
  in
  let grant_type = spec.tables.session_client_assertion_cases.grant_type in
  match List.rev !refusals with
  | [] -> Ok { form = members; grant_type }
  | errors -> Error errors
