(* What each SDK's test of every text's function is given: each text called
   with each placeholder its own name ([{name}]), and a number in as many
   digits as its table states, beside the table and the place of the text it
   fills. The test reads the text there from the SDK's own table and holds
   the function's answer to it, the number written in for [{number}]. *)

let about =
  "Every text's function, called with each placeholder its own name and a \
   number in the digits its table states, beside the table and the place of \
   the text it fills."

(* The digits a text's [{number}] is given: as many as its table states, so
   none is a leading zero. *)
let digits n = String.init n (fun i -> Char.chr (Char.code '1' + (i mod 9)))

(* What a placeholder is given: its own name, or a number's digits. *)
let given (p : Model.param) =
  match p.form with Text -> `Text ("{" ^ p.hole ^ "}") | Digits n -> `Number n

(* The digits [t]'s number is given, if it takes one. *)
let number (t : Model.t) =
  List.find_map
    (fun (p : Model.param) ->
      match p.form with Digits n -> Some (digits n) | Text -> None)
    t.params

(* The texts that take no number, and those that do with the digits given. *)
let split texts =
  ( List.filter (fun t -> number t = None) texts,
    List.filter_map
      (fun t -> Option.map (fun digits -> (t, digits)) (number t))
      texts )
