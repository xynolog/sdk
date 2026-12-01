(* ECMA-262's classes of character as the code points each names, in ranges,
   and the sets made of them: what a pattern's [\s], [\d], [\w] and [.] read
   as in the spec's ECMAScript patterns, whichever engine an SDK reads them
   with. *)

let last = 0x10FFFF

(* ECMA-262's white space and line terminators: [\s]. *)
let white_space =
  [
    (0x09, 0x0D);
    (0x20, 0x20);
    (0xA0, 0xA0);
    (0x1680, 0x1680);
    (0x2000, 0x200A);
    (0x2028, 0x2029);
    (0x202F, 0x202F);
    (0x205F, 0x205F);
    (0x3000, 0x3000);
    (0xFEFF, 0xFEFF);
  ]

(* ECMA-262's line terminators, which [.] is none of. *)
let line_terminators = [ (0x0A, 0x0A); (0x0D, 0x0D); (0x2028, 0x2029) ]
let digits = [ (0x30, 0x39) ]
let word = [ (0x30, 0x39); (0x41, 0x5A); (0x5F, 0x5F); (0x61, 0x7A) ]

(* [ranges] sorted, with those that touch or overlap made one. *)
let merged ranges =
  List.fold_left
    (fun out (from, to_) ->
      match out with
      | (first, upto) :: rest when from <= upto + 1 ->
          (first, max upto to_) :: rest
      | _ -> (from, to_) :: out)
    [] (List.sort compare ranges)
  |> List.rev

(* Every code point [ranges] leave out. *)
let complement ranges =
  let out, next =
    List.fold_left
      (fun (out, next) (from, to_) ->
        ((if from > next then (next, from - 1) :: out else out), to_ + 1))
      ([], 0) (merged ranges)
  in
  List.rev (if next <= last then (next, last) :: out else out)
