(* A text of Protocol's tables that holds placeholders: [{name}], each filled
   with what its table says, the rest of the text written as it stands. A
   name is a run of ASCII letters and digits. *)

type piece = Literal of string | Hole of string

let is_word = function
  | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true
  | _ -> false

let is_name name = name <> "" && String.for_all is_word name

(* [text]'s pieces, in order, with no two literals adjacent and no empty
   literal; refused, saying why, where a brace opens or closes no name. *)
let pieces text =
  let n = String.length text in
  let literal from upto acc =
    if upto > from then Literal (String.sub text from (upto - from)) :: acc
    else acc
  in
  let rec scan from i acc =
    if i = n then Ok (List.rev (literal from i acc))
    else
      match text.[i] with
      | '{' -> (
          match String.index_from_opt text (i + 1) '}' with
          | Some close when is_name (String.sub text (i + 1) (close - i - 1)) ->
              let name = String.sub text (i + 1) (close - i - 1) in
              scan (close + 1) (close + 1) (Hole name :: literal from i acc)
          | _ ->
              Error
                (Printf.sprintf
                   "opens a brace at %d that closes no placeholder name" i))
      | '}' -> Error (Printf.sprintf "closes a brace at %d that opens none" i)
      | _ -> scan from (i + 1) acc
  in
  scan 0 0 []

(* The names [pieces] fill, each once, in the order they first appear. *)
let holes pieces =
  List.rev
    (List.fold_left
       (fun names -> function
         | Hole name when not (List.mem name names) -> name :: names
         | Hole _ | Literal _ -> names)
       [] pieces)

(* The names prose says a text's placeholders are, as [{name}]: every brace
   that encloses a name, whatever else the prose holds. *)
let named prose =
  let n = String.length prose in
  let rec scan i names =
    match String.index_from_opt prose i '{' with
    | None -> List.rev names
    | Some open_ -> (
        match String.index_from_opt prose (open_ + 1) '}' with
        | Some close
          when is_name (String.sub prose (open_ + 1) (close - open_ - 1)) ->
            let name = String.sub prose (open_ + 1) (close - open_ - 1) in
            scan (close + 1)
              (if List.mem name names then names else name :: names)
        | _ -> if open_ + 1 < n then scan (open_ + 1) names else List.rev names)
  in
  scan 0 []
