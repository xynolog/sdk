(* Nothing in the library waits, measures an interval or draws a jitter
   outside what its caller controls. Each wait and each monotonic reading is
   the Clock.t a maker was handed, which keeps the caller's Eio clocks, and
   each draw is from a random source its caller gave. A reading of the wall
   clock is no wait, and passes. The census reads the library's sources, each
   name however a module alias or an open spells it there, and refuses:
   - Eio.Time, but in clock.ml and clock.mli, which keep the caller's clocks;
   - Clock.make: only a caller builds a Clock.t;
   - a sleep on the system's clock: Unix.sleep, Unix.sleepf, Thread.delay,
     Eio_unix.sleep;
   - Mtime_clock, the system's monotonic clock;
   - a draw from the global random source, a function of Random itself, or
     a source of the library's own: Random.State.make,
     Random.State.make_self_init. *)

let library = "../lib"

let source name =
  (Filename.check_suffix name ".ml" || Filename.check_suffix name ".mli")
  && not (Filename.check_suffix (Filename.remove_extension name) ".pp")

let module_path = "[A-Z][A-Za-z0-9_']*\\(\\.[A-Z][A-Za-z0-9_']*\\)*"

(* What [read] makes of each match of [pattern] in [text]. *)
let each pattern text read =
  let pattern = Str.regexp pattern in
  let rec from at =
    match Str.search_forward pattern text at with
    | exception Not_found -> []
    | _ ->
        let value = read text in
        value :: from (Str.match_end ())
  in
  from 0

(* [path]'s segments, a leading module alias the source declares replaced by
   the path it names, and Stdlib's prefix dropped. *)
let rec resolved aliases rounds = function
  | "Stdlib" :: rest -> resolved aliases rounds rest
  | first :: rest as path when rounds > 0 -> (
      match List.assoc_opt first aliases with
      | Some named when named <> [ first ] ->
          resolved aliases (rounds - 1) (named @ rest)
      | _ -> path)
  | path -> path

let lowercase name =
  name <> "" && match name.[0] with 'a' .. 'z' | '_' -> true | _ -> false

(* Why [path] waits, measures or draws outside what the library's caller
   controls, if it does. [keeps_clocks] is whether the source is the one that
   keeps the caller's clocks. *)
let escape ~keeps_clocks = function
  | "Eio" :: "Time" :: _ when not keeps_clocks ->
      Some "keeps time on an Eio clock: keep it on the Clock.t it was handed"
  | [ "Clock"; "make" ] -> Some "builds a Clock.t, which only a caller builds"
  | [ "Unix"; ("sleep" | "sleepf") ]
  | [ "Thread"; "delay" ]
  | [ "Eio_unix"; "sleep" ] ->
      Some "sleeps on the system's clock: wait with Clock.sleep_until"
  | "Mtime_clock" :: _ ->
      Some "reads the system's monotonic clock: read Clock.monotonic_now"
  | [ "Random"; "State"; ("make" | "make_self_init") ] ->
      Some "makes a random source of its own: draw from the one it was handed"
  | [ "Random"; name ] when lowercase name ->
      Some
        "draws from the global random source: draw from the one it was handed"
  | _ -> None

(* Each name in [text] that escapes, as written, with why. *)
let escapes ~keeps_clocks text =
  let said = Source_text.without_strings (Source_text.code text) in
  let path text = String.split_on_char '.' text in
  let aliases =
    each
      ("\\bmodule \\([A-Z][A-Za-z0-9_']*\\) = \\(" ^ module_path ^ "\\)")
      said
      (fun said -> (Str.matched_group 1 said, path (Str.matched_group 2 said)))
  in
  let resolved = resolved aliases 8 in
  let opened =
    each ("\\bopen!? \\(" ^ module_path ^ "\\)") said (Str.matched_group 1)
    @ each ("\\(" ^ module_path ^ "\\)\\.[[({]") said (Str.matched_group 1)
    |> List.map (fun opened -> resolved (path opened))
    |> List.sort_uniq compare
  in
  each "[A-Za-z_][A-Za-z0-9_']*\\(\\.[A-Za-z_][A-Za-z0-9_']*\\)*" said
    Str.matched_string
  |> List.filter_map (fun written ->
      let named = path written in
      resolved named
      :: List.map (fun opened -> resolved (opened @ named)) opened
      |> List.find_map (escape ~keeps_clocks)
      |> Option.map (fun why -> (written, why)))

let sample =
  {sample|open Eio.Std
module E = Eio
module R = Random
let a = Eio.Time.now wall and b = E.Time.Mono.sleep mono 1.
let c = let open Eio in Time.sleep wall 1.
let d = Unix.sleepf 0.1 and e = Thread.delay 0.1 and f = Eio_unix.sleep 1.
let g = Mtime_clock.now () and h = Random.int 3 and i = R.float 1.
let j = Random.State.make [| 1 |] and k = Random.State.make_self_init ()
let l = Clock.make ~monotonic ~wall ~jitter
(* Unix.sleepf 1. *) let m = "Unix.sleepf 1." and n = {|Random.int 3|}
let o = Random.State.int state 4 and p = Unix.gettimeofday () and q = Unix.time ()
let r = Clock.sleep_until clock due and s = Fiber.first wait (fun () -> Promise.await p)
let t = Unix.(sleepf 0.)|sample}

let census () =
  let written ~keeps_clocks text = List.map fst (escapes ~keeps_clocks text) in
  let beyond_eio_time =
    [
      "Unix.sleepf";
      "Thread.delay";
      "Eio_unix.sleep";
      "Mtime_clock.now";
      "Random.int";
      "R.float";
      "Random.State.make";
      "Random.State.make_self_init";
      "Clock.make";
      "sleepf";
    ]
  in
  Alcotest.(check (list string))
    "the census reads what it is shown"
    ([ "Eio.Time.now"; "E.Time.Mono.sleep"; "Time.sleep" ] @ beyond_eio_time)
    (written ~keeps_clocks:false sample);
  Alcotest.(check (list string))
    "the clock's own source may keep time on Eio's clocks" beyond_eio_time
    (written ~keeps_clocks:true sample);
  let sources =
    List.filter source (List.sort compare (Array.to_list (Sys.readdir library)))
  in
  Alcotest.(check bool)
    "the library's sources are read" true
    (List.mem "clock.ml" sources && List.mem "client_core.ml" sources);
  let found =
    List.concat_map
      (fun name ->
        let text =
          In_channel.with_open_bin
            (Filename.concat library name)
            In_channel.input_all
        in
        let keeps_clocks = Filename.remove_extension name = "clock" in
        List.map
          (fun (written, why) ->
            Printf.sprintf "lib/%s: %s %s" name written why)
          (escapes ~keeps_clocks text))
      sources
  in
  Alcotest.(check (list string))
    "names that wait, measure or draw outside what the caller controls" [] found

let () =
  Alcotest.run "clock_census"
    [
      ( "census",
        [
          Alcotest.test_case "the caller's clock and random source" `Quick
            census;
        ] );
    ]
