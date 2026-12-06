(* OCaml source as a census reads it. *)

(* [text] as code: no comment, each run of white space one space, its
   string literals as written but a quoted one's, which is held empty, and
   each character literal one that holds no quote. *)
let code text =
  let length = String.length text in
  let out = Buffer.create length in
  let at_ index = if index < length then text.[index] else '\000' in
  let rec string_end index =
    match at_ index with
    | '"' -> index + 1
    | '\\' -> string_end (index + 2)
    | '\000' -> length
    | _ -> string_end (index + 1)
  in
  let rec scan index depth =
    if index < length then
      match (text.[index], at_ (index + 1)) with
      | '(', '*' -> scan (index + 2) (depth + 1)
      | '*', ')' when depth > 0 -> scan (index + 2) (depth - 1)
      | _ when depth > 0 -> scan (index + 1) depth
      | '"', _ ->
          let last = string_end (index + 1) in
          Buffer.add_string out (String.sub text index (last - index));
          scan last 0
      | '{', '|' ->
          Buffer.add_string out "\"\"";
          scan (Str.search_forward (Str.regexp_string "|}") text index + 2) 0
      | '\'', '\\' ->
          Buffer.add_string out "'c'";
          scan (String.index_from text (index + 3) '\'' + 1) 0
      | '\'', _ when at_ (index + 2) = '\'' ->
          Buffer.add_string out "'c'";
          scan (index + 3) 0
      | (' ' | '\n' | '\t' | '\r'), _ ->
          if
            Buffer.length out > 0
            && Buffer.nth out (Buffer.length out - 1) <> ' '
          then Buffer.add_char out ' ';
          scan (index + 1) 0
      | character, _ ->
          Buffer.add_char out character;
          scan (index + 1) 0
  in
  scan 0 0;
  Buffer.contents out

(* [code] with each string literal held empty. *)
let without_strings code =
  Str.global_replace (Str.regexp "\"\\([^\"\\\\]\\|\\\\.\\)*\"") "\"\"" code
