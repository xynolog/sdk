(* What each SDK says of a text's function: what its row or its schema says
   of it, and where it is. *)

let from_ = "the services' tables of protocol/specs/src"

(* Where [t] is, as a line of its own. *)
let place (t : Model.t) =
  "protocol/specs/src/" ^ t.table ^ ", " ^ t.pointer ^ "."

(* Its doc: what is said of it, a blank line, and where it is. *)
let lines (t : Model.t) =
  (if t.about = "" then [] else [ t.about; "" ]) @ [ place t ]

(* [text] in pieces of at most [width] bytes, each but the last ending at a
   space where one is, and never inside a character: for a language whose
   layout keeps a line within its width only where no literal is longer. *)
let chunks ~width text =
  let n = String.length text in
  let rec from i acc =
    if n - i <= width then List.rev (String.sub text i (n - i) :: acc)
    else
      let limit = i + width in
      let at_space =
        match String.rindex_from_opt text (limit - 1) ' ' with
        | Some s when s >= i -> Some (s + 1)
        | _ -> None
      in
      let cut =
        match at_space with
        | Some c -> c
        | None ->
            let c = ref limit in
            while !c > i + 1 && Char.code text.[!c] land 0xC0 = 0x80 do
              decr c
            done;
            !c
      in
      from cut (String.sub text i (cut - i) :: acc)
  in
  if n = 0 then [ "" ] else from 0 []

(* Its doc as one paragraph. *)
let prose (t : Model.t) = String.concat " " (List.filter (( <> ) "") (lines t))
