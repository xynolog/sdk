open Schema_shape

type error = Invalid_json of string | Invalid_payload of Fault.t

let ( let* ) = Result.bind

let malformed member =
  Error { Fault.member; reason = Enums.Frame_refusal_reason.Malformed }

let lacks member =
  Error { Fault.member; reason = Enums.Frame_refusal_reason.Lacks }

let child path key = if path = "" then key else path ^ "." ^ key

let shapes =
  List.to_seq Schema_shapes.all
  |> Seq.map (fun (name, shape) -> (name, shape ()))
  |> Hashtbl.of_seq

let rec resolve shape =
  match shape.reference with
  | None -> shape
  | Some name -> resolve (Hashtbl.find shapes name)

(* A coefficient and decimal exponent keep comparison exact without expanding
   a literal such as 1e1000000000 into a billion digits. *)
let number literal =
  let sign, unsigned =
    if literal.[0] = '-' then
      (-1, String.sub literal 1 (String.length literal - 1))
    else (1, literal)
  in
  let mantissa, exponent =
    match String.split_on_char 'e' (String.lowercase_ascii unsigned) with
    | [ mantissa; exponent ] -> (mantissa, Z.of_string exponent)
    | [ mantissa ] -> (mantissa, Z.zero)
    | _ -> assert false
  in
  let digits, fraction =
    match String.split_on_char '.' mantissa with
    | [ whole; fraction ] -> (whole ^ fraction, String.length fraction)
    | [ whole ] -> (whole, 0)
    | _ -> assert false
  in
  let length = String.length digits in
  let rec first at =
    if at < length && digits.[at] = '0' then first (at + 1) else at
  in
  let rec last at = if digits.[at] = '0' then last (at - 1) else at in
  let start = first 0 in
  if start = length then (0, "", Z.zero)
  else
    let stop = last (length - 1) in
    let scale = Z.add exponent (Z.of_int (length - 1 - stop - fraction)) in
    (sign, String.sub digits start (stop - start + 1), scale)

let compare_number (left_sign, left, left_scale) (right_sign, right, right_scale)
    =
  let order = Int.compare left_sign right_sign in
  if order <> 0 then order
  else
    let magnitude digits scale =
      Z.add scale (Z.of_int (String.length digits))
    in
    let order =
      Z.compare (magnitude left left_scale) (magnitude right right_scale)
    in
    left_sign * if order = 0 then String.compare left right else order

let text literal =
  match Yojson.Safe.from_string literal with
  | `String value -> value
  | _ -> assert false

let allows kind = function None -> true | Some kinds -> List.mem kind kinds

let allows_value shape value =
  let kinds = (resolve shape).kinds in
  match value with
  | `Assoc _ -> allows Object kinds
  | `List _ -> allows Array kinds
  | `Stringlit _ -> allows String kinds
  | `Intlit _ -> allows Integer kinds || allows Number kinds
  | `Floatlit literal ->
      allows Number kinds
      || allows Integer kinds
         &&
         let _, _, scale = number literal in
         Z.sign scale >= 0
  | `Bool _ -> allows Boolean kinds
  | `Null -> allows Null kinds

let equal_scalar left right =
  match (left, right) with
  | `Stringlit left, `Stringlit right -> String.equal (text left) (text right)
  | (`Intlit left | `Floatlit left), (`Intlit right | `Floatlit right) ->
      compare_number (number left) (number right) = 0
  | _ -> left = right

(* Whether [shape], one of its parts or one of its branches says [what] of a
   value. *)
let rec says what shape =
  let shape = resolve shape in
  what shape
  || List.exists (says what) shape.all_of
  || List.exists (says what) shape.variants

(* A value a payload carries, which no shape that holds it says anything of:
   each number in it written as every Xynolog SDK writes a number. A shape is
   held to on reading and writing alike, so one past every finite float is
   kept as read: what writes it, as [Wire_stream.encode_emit] and [Json.write]
   do, refuses it. *)
let carried = Record_reader.json_numbers Record_reader.read_number

(* A [number] member's value written as every Xynolog SDK writes a number, and
   an [integer] member's read with a point or an exponent written as its
   digits. A number none of [holders] states a kind of is one a payload
   carries, and is written as a [number] member's is. One past every finite
   float is kept as read, as [carried] keeps one. *)
let number_written holders shape
    (value : [ `Intlit of string | `Floatlit of string ]) =
  let stated kind = Option.fold ~none:false ~some:(List.mem kind) shape.kinds in
  match value with
  | `Intlit _ when stated Number -> Record_reader.read_number value
  | `Floatlit _ when stated Number || stated Integer ->
      Record_reader.read_number value
  | _ when List.exists (says (fun shape -> shape.kinds <> None)) holders ->
      (value :> Yojson.Raw.t)
  | _ -> Record_reader.read_number value

let check path condition = if condition then Ok () else malformed path

let within compare lower upper value =
  Option.fold ~none:true ~some:(fun bound -> compare value bound >= 0) lower
  && Option.fold ~none:true ~some:(fun bound -> compare value bound <= 0) upper

let rec each visit = function
  | [] -> Ok ()
  | item :: rest ->
      let* () = visit item in
      each visit rest

let rec read_each visit = function
  | [] -> Ok []
  | item :: rest ->
      let* read = visit item in
      let* reads = read_each visit rest in
      Ok (read :: reads)

(* A member whose shape recognizes texts, holding a text none of them: a reader
   reads it as absent, and a writer holds it to them as to an enum. *)
type direction = Reading | Writing

let recognizes codes = function
  | `Stringlit literal -> List.mem (text literal) codes
  | _ -> false

let unrecognized shape value =
  match ((resolve shape).recognized, value) with
  | Some codes, `Stringlit _ -> not (recognizes codes value)
  | _ -> false

let reread fields reads =
  List.map
    (fun (key, value) ->
      match List.assoc_opt key reads with
      | Some read -> (key, read)
      | None -> (key, value))
    fields

let by_name fields =
  List.sort (fun (left, _) (right, _) -> String.compare left right) fields

(* What the shapes that held a value name of it, and of the values in it. Two of
   them may each hold a member of the same object, as a command's shape and the
   branch of it that states its params' kind do: what a member keeps is known
   once every shape has held it. *)
module Kept = struct
  type t = {
    held : bool;
    names : string list;
    members : (string * t) list;
    items : t list;
  }

  let nothing = { held = false; names = []; members = []; items = [] }

  let by (shape : Schema_shape.t) =
    match (shape.held, shape.closed) with
    | None, None -> nothing
    | held, closed ->
        {
          nothing with
          held = held <> None;
          names = List.concat (List.filter_map Fun.id [ held; closed ]);
        }

  let of_members members =
    match List.filter (fun (_, kept) -> kept != nothing) members with
    | [] -> nothing
    | members -> { nothing with members }

  let of_items items =
    if List.for_all (( == ) nothing) items then nothing
    else { nothing with items }

  let rec together left right =
    if left == nothing then right
    else if right == nothing then left
    else
      {
        held = left.held || right.held;
        names = left.names @ right.names;
        members =
          List.fold_left
            (fun members (key, kept) ->
              match List.assoc_opt key members with
              | None -> (key, kept) :: members
              | Some other ->
                  (key, together other kept) :: List.remove_assoc key members)
            left.members right.members;
        items =
          (match (left.items, right.items) with
          | items, [] | [], items -> items
          | left, right -> List.map2 together left right);
      }

  (* [value] without what is read past: a member none of the shapes that held
     its object names, where one of them states [held] of it. *)
  let rec read kept (value : Yojson.Raw.t) : Yojson.Raw.t =
    match value with
    | `Assoc fields ->
        `Assoc
          (List.filter_map
             (fun (key, value) ->
               if kept.held && not (List.mem key kept.names) then None
               else
                 Some
                   ( key,
                     Option.fold ~none:value
                       ~some:(fun kept -> read kept value)
                       (List.assoc_opt key kept.members) ))
             fields)
    | `List values when kept.items <> [] ->
        `List (List.map2 read kept.items values)
    | value -> value
end

(* [value] held to [shape] beside [around], the shapes that hold the same value
   around it: the one [shape] is a part of, and the one it is a branch of
   without its other branches. The value is read with what the shapes that held
   it name: [shape], the branch of it that did, and its parts. *)
let rec hold direction path around shape value =
  let shape = resolve shape in
  let holders = shape :: around in
  let* () = check path (allows_value shape value) in
  let* () =
    check path
      (Option.fold ~none:true
         ~some:(List.exists (equal_scalar value))
         shape.enum)
  in
  let* () =
    check path
      (Option.fold ~none:true
         ~some:(fun codes -> recognizes codes value)
         shape.recognized)
  in
  let* value, within = validate_kind direction path holders shape value in
  let around_branch = { shape with variants = [] } :: around in
  let* value, branch =
    validate_variants direction path around_branch shape value
  in
  let* value, parts = validate_all direction path holders shape.all_of value in
  Ok
    ( value,
      List.fold_left Kept.together (Kept.by shape) [ within; branch; parts ] )

and validate_all direction path around parts value =
  match parts with
  | [] -> Ok (value, Kept.nothing)
  | part :: rest ->
      let* value, kept = hold direction path around part value in
      let* value, others = validate_all direction path around rest value in
      Ok (value, Kept.together kept others)

and validate_kind direction path holders shape = function
  | `Assoc fields ->
      let* () =
        check path
          (within Int.compare shape.min_members shape.max_members
             (List.length fields))
      in
      let* fields, kept = validate_object direction path holders shape fields in
      Ok (`Assoc fields, kept)
  | `List values -> (
      let* () =
        check path
          (within Int.compare shape.min_items shape.max_items
             (List.length values))
      in
      match shape.items with
      | Some item ->
          let* reads = read_each (hold direction path [] item) values in
          let values, kept = List.split reads in
          Ok (`List values, Kept.of_items kept)
      | None ->
          if List.exists (says (fun shape -> shape.items <> None)) holders then
            Ok (`List values, Kept.nothing)
          else Ok (`List (List.map carried values), Kept.nothing))
  | `Stringlit literal as value ->
      let content = text literal in
      let length =
        Uutf.String.fold_utf_8 (fun count _ _ -> count + 1) 0 content
      in
      let* () =
        check path
          (within Int.compare shape.min_length shape.max_length length
          && Option.fold ~none:true
               ~some:(fun terms -> Pattern.matches terms content)
               shape.pattern)
      in
      Ok (value, Kept.nothing)
  | (`Intlit literal | `Floatlit literal) as value ->
      let* () =
        if shape.minimum = None && shape.maximum = None then Ok ()
        else
          check path
            (within
               (fun numeric bound -> compare_number numeric (number bound))
               shape.minimum shape.maximum (number literal))
      in
      Ok (number_written holders shape value, Kept.nothing)
  | (`Bool _ | `Null) as value -> Ok (value, Kept.nothing)

and validate_object direction path holders shape received =
  let member key = List.assoc_opt key shape.members in
  let fields =
    match direction with
    | Writing -> received
    | Reading ->
        List.filter
          (fun (key, value) ->
            match member key with
            | Some shape -> not (unrecognized shape value)
            | None -> true)
          received
  in
  let* () =
    each
      (fun key ->
        match List.assoc_opt key fields with
        | None -> lacks (child path key)
        | Some `Null ->
            if
              Option.fold ~none:true
                ~some:(fun shape -> allows_value shape `Null)
                (member key)
            then Ok ()
            else lacks (child path key)
        | Some _ -> Ok ())
      shape.required
  in
  let* members =
    read_each
      (fun (key, shape) ->
        match List.assoc_opt key fields with
        | None -> Ok []
        | Some value ->
            let* read, kept = hold direction (child path key) [] shape value in
            Ok [ (key, read, kept) ])
      shape.members
  in
  let members = List.concat members in
  let kept =
    Kept.of_members (List.map (fun (key, _, kept) -> (key, kept)) members)
  in
  let held key =
    List.exists
      (says (fun shape ->
           List.mem_assoc key shape.members || shape.values <> None))
      holders
  in
  let fields =
    List.map
      (fun (key, value) ->
        if held key then (key, value) else (key, carried value))
      (reread fields (List.map (fun (key, read, _) -> (key, read)) members))
  in
  let* () =
    Option.fold ~none:(Ok ())
      ~some:(fun names ->
        each
          (fun (key, _) -> check (child path key) (List.mem key names))
          (by_name fields))
      shape.closed
  in
  let* () =
    Option.fold ~none:(Ok ())
      ~some:(fun names ->
        each
          (fun (key, _) ->
            check (child path key)
              (Result.is_ok
                 (hold direction "" [] names
                    (`Stringlit (Yojson.Safe.to_string (`String key))))))
          (by_name received))
      shape.names
  in
  let* () =
    each
      (fun set ->
        check path
          (not (List.for_all (fun key -> List.mem_assoc key received) set)))
      shape.not_all
  in
  match shape.values with
  | None -> Ok (fields, kept)
  | Some shape ->
      let* values =
        read_each
          (fun (key, value) ->
            let* read, kept = hold direction path [] shape value in
            Ok (key, read, kept))
          (by_name fields)
      in
      Ok
        ( reread fields (List.map (fun (key, read, _) -> (key, read)) values),
          Kept.together kept
            (Kept.of_members
               (List.map (fun (key, _, kept) -> (key, kept)) values)) )

and validate_variants direction path around shape value =
  match shape.variants with
  | [] -> Ok (value, Kept.nothing)
  | variants -> (
      let selected =
        match (shape.discriminator, value) with
        | Some (key, mapping), `Assoc fields -> (
            match List.assoc_opt key fields with
            | Some (`Stringlit literal) ->
                Option.map (List.nth variants)
                  (List.assoc_opt (text literal) mapping)
            | _ -> None)
        | _ -> None
      in
      match selected with
      | Some variant -> hold direction path around variant value
      | None -> (
          let candidates =
            List.filter (fun shape -> allows_value shape value) variants
          in
          let rec try_rest first = function
            | [] -> first
            | variant :: rest -> (
                match hold direction path around variant value with
                | Ok _ as read -> read
                | Error _ -> try_rest first rest)
          in
          match candidates with
          | [] -> malformed path
          | first :: rest -> (
              match hold direction path around first value with
              | Ok _ as read -> read
              | Error _ as fault -> try_rest fault rest)))

let read_as direction shape value =
  let* value, kept = hold direction "" [] shape value in
  match direction with
  | Reading -> Ok (Kept.read kept value)
  | Writing -> Ok value

let decode shape source =
  match Strict_json.parse source with
  | Error message -> Error (Invalid_json message)
  | Ok value -> (
      match read_as Writing shape value with
      | Ok value -> Ok value
      | Error fault -> Error (Invalid_payload fault))

(* A value as the table reads it: a member whose code the table does not
   recognize is left out, as a reader leaves it. *)
let read shape value = read_as Reading shape value

(* A frame's payload, read as [shape]. A member a gateway stamps on it, one
   whose name begins "_", is the payload's where it is among [stamps], those
   the channel's payload declares. Any other is the bus's, and is left out
   before the payload is held to its shape
   (contract/TRANSPORT-CONTRACT.md § Identity). *)
let decode_received stamps shape source =
  match Strict_json.parse source with
  | Error message -> Error (Invalid_json message)
  | Ok value ->
      let payload =
        match value with
        | `Assoc members ->
            `Assoc
              (List.filter
                 (fun (name, _) ->
                   (not (String.starts_with ~prefix:"_" name))
                   || List.mem name stamps)
                 members)
        | value -> value
      in
      read shape payload
      |> Result.map_error (fun fault -> Invalid_payload fault)
