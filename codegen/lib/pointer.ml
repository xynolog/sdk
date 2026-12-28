(* The schema a JSON pointer names inside [s]: each segment a member of
   [properties] or [$defs], or [items], [additionalProperties],
   [unevaluatedProperties], [not], or an index into [allOf], [anyOf] or
   [oneOf]. *)
let schema s pointer =
  let index list i = Option.bind list (fun l -> List.nth_opt l i) in
  let rec walk s = function
    | [] -> Some s
    | key :: rest -> (
        match s with
        | Schema.Boolean_schema _ -> None
        | Schema (layer : Schema.schema) -> (
            let next =
              match (key, rest) with
              | "properties", name :: rest ->
                  Option.map
                    (fun p -> (p, rest))
                    (Option.bind layer.properties
                       (List.assoc_opt (Decode.unescape name)))
              | "$defs", name :: rest ->
                  Option.map
                    (fun p -> (p, rest))
                    (Option.bind layer.defs
                       (List.assoc_opt (Decode.unescape name)))
              | "items", rest -> Option.map (fun p -> (p, rest)) layer.items
              | "additionalProperties", rest ->
                  Option.map (fun p -> (p, rest)) layer.additional_properties
              | "unevaluatedProperties", rest ->
                  Option.map (fun p -> (p, rest)) layer.unevaluated_properties
              | "not", rest -> Option.map (fun p -> (p, rest)) layer.not_
              | (("allOf" | "anyOf" | "oneOf") as k), i :: rest -> (
                  let list =
                    match k with
                    | "allOf" -> layer.all_of
                    | "anyOf" -> layer.any_of
                    | _ -> layer.one_of
                  in
                  match int_of_string_opt i with
                  | Some i -> Option.map (fun p -> (p, rest)) (index list i)
                  | None -> None)
              | _ -> None
            in
            match next with Some (p, rest) -> walk p rest | None -> None))
  in
  match String.split_on_char '/' pointer with
  | "" :: segments -> walk s segments
  | _ -> None

(* The members a JSON pointer names, one within another, by their names in
   letters and digits: ["/properties/a/properties/b"] is [a; b], and a whole
   schema's, [""], none. *)
let members pointer =
  let plain =
    String.for_all (function
      | '0' .. '9' | 'a' .. 'z' | 'A' .. 'Z' -> true
      | _ -> false)
  in
  let rec go = function
    | [] -> Some []
    | "properties" :: name :: rest when name <> "" && plain name ->
        Option.map (fun names -> name :: names) (go rest)
    | _ -> None
  in
  match String.split_on_char '/' pointer with
  | [ "" ] -> Some []
  | "" :: segments -> go segments
  | _ -> None
