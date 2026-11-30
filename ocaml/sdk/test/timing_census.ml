(* The library builds no default record of a timing a caller may set: each
   maker takes the caller's, and only a caller builds the default. *)

let library = "../lib"
let defaults = [ "client_defaults"; "transport_defaults" ]

(* Client_timing is generated, and defines the default records. *)
let source name =
  (Filename.check_suffix name ".ml" || Filename.check_suffix name ".mli")
  && (not (Filename.check_suffix (Filename.remove_extension name) ".pp"))
  && Filename.remove_extension name <> "client_timing"

let words text =
  String.split_on_char ' '
    (String.map
       (fun c ->
         match c with
         | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' | '\'' -> c
         | _ -> ' ')
       text)

let census () =
  let sources =
    List.filter source (List.sort compare (Array.to_list (Sys.readdir library)))
  in
  Alcotest.(check bool)
    "the library's sources are read" true
    (List.mem "client_core.ml" sources && List.mem "oauth.ml" sources);
  let building =
    List.filter
      (fun name ->
        let text =
          In_channel.with_open_bin
            (Filename.concat library name)
            In_channel.input_all
        in
        List.exists (fun word -> List.mem word defaults) (words text))
      sources
  in
  Alcotest.(check (list string))
    "sources that build a default record" [] building

let () =
  Alcotest.run "timing_census"
    [ ("census", [ Alcotest.test_case "no default record" `Quick census ]) ]
