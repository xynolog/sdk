module Places = Set.Make (Int)

(* The places among [points] that [step] comes to from any of [places]. *)
let stepped (ranges, minimum, maximum) points places =
  let length = Array.length points in
  let holds point =
    List.exists (fun (lo, hi) -> lo <= point && point <= hi) ranges
  in
  let rec run most at =
    if at < most && holds points.(at) then run most (at + 1) else at
  in
  let rec add next upto after =
    if next > upto then after else add (next + 1) upto (Places.add next after)
  in
  (* [read] is where the points the step holds, from the last place on, have
     been read to, and [next] the first place not yet in [after]. *)
  let _, _, after =
    Places.fold
      (fun place (read, next, after) ->
        let most =
          Option.fold ~none:length
            ~some:(fun n -> min length (place + n))
            maximum
        in
        let read = run most (max read place) in
        let next = max next (place + minimum) in
        (read, max next (read + 1), add next read after))
      places (0, 0, Places.empty)
  in
  after

(* The places [terms] come to from any of [places]. *)
let rec reached (terms : Schema_shape.term list) points places =
  List.fold_left
    (fun places -> function
      | Schema_shape.Step (ranges, minimum, maximum) ->
          stepped (ranges, minimum, maximum) points places
      | Schema_shape.Group (either, minimum, maximum) ->
          repeated (either, minimum, maximum) points places)
    places terms

(* The places the group comes to from any of [places], repeated as often as it
   may be: a repetition past its minimum that comes to no new place adds
   none. *)
and repeated (either, minimum, maximum) points places =
  let once places =
    List.fold_left
      (fun after series -> Places.union after (reached series points places))
      Places.empty either
  in
  let rec more count last after =
    if
      Places.is_empty last
      || Option.fold ~none:false ~some:(fun most -> count >= most) maximum
    then after
    else
      let added = Places.diff (once last) after in
      more (count + 1) added (Places.union after added)
  in
  let rec least count places =
    if count = minimum then more count places places
    else least (count + 1) (once places)
  in
  least 0 places

(* Whether all of [text] is of [terms]. Every way of reading it is followed at
   once, as the places it has come to, so neither the depth of the calls nor
   the ways there are grow with its length. *)
let matches terms text =
  let valid = ref true in
  let points =
    Uutf.String.fold_utf_8
      (fun points _ -> function
        | `Uchar point -> Uchar.to_int point :: points
        | `Malformed _ ->
            valid := false;
            points)
      [] text
    |> List.rev |> Array.of_list
  in
  !valid
  && Places.mem (Array.length points)
       (reached terms points (Places.singleton 0))
