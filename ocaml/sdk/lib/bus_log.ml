include Bus_log_line

let rec shown = function
  | `Assoc fields ->
      `Assoc
        (List.map
           (fun (key, value) ->
             ( key,
               if List.mem key Log_facts.credentials then `String "[withheld]"
               else shown value ))
           fields)
  | `List values -> `List (List.map shown values)
  | value -> value

let enabled =
  lazy
    (match Sys.getenv_opt Service_environment.xynolog_bus_log with
    | Some value -> value <> ""
    | None -> false)

let active () = Lazy.force enabled

let trace_id parent =
  match String.split_on_char '-' parent with
  | _ :: id :: _ when String.length id = 32 -> Some id
  | _ -> None

let rec position text placeholder index =
  let width = String.length placeholder in
  if index + width > String.length text then None
  else if String.sub text index width = placeholder then Some index
  else position text placeholder (index + 1)

let fill text placeholder value =
  match position text placeholder 0 with
  | Some index ->
      let after = index + String.length placeholder in
      String.sub text 0 index ^ value
      ^ String.sub text after (String.length text - after)
  | None -> invalid_arg (Printf.sprintf "%S holds no %s" text placeholder)

let placeholder part = "{" ^ part_text part ^ "}"

let part_of (row : Service_telemetry_log_lines.parts_item) =
  match
    List.find_opt
      (fun part -> Option.is_some (position row.text (placeholder part) 0))
      parts
  with
  | Some part -> part
  | None -> invalid_arg (Printf.sprintf "%S holds no part" row.text)

let head op ~channel =
  fill
    (fill Service_telemetry_log_lines.table.bus.line "{op}"
       (Service_telemetry_log_lines.ops_item_value op))
    "{channel}" channel

let line op ~channel ?scope ?correlation_id ?trace payload =
  let value = function
    | Scope -> scope
    | Correlation_id -> correlation_id
    | Trace_id -> trace
  in
  let written (row : Service_telemetry_log_lines.parts_item) =
    let part = part_of row in
    match value part with
    | None | Some "" -> ""
    | Some value ->
        let kept =
          match row.characters with
          | Some characters ->
              String.sub value 0 (min characters (String.length value))
          | None -> value
        in
        fill row.text (placeholder part) kept
  in
  String.concat ""
    (head op ~channel
    :: List.map written Service_telemetry_log_lines.table.bus.parts)
  ^ " "
  ^ Yojson.Safe.to_string (shown payload)

let linger_line ~channel =
  head Service_telemetry_log_lines.L_i_n_g_e_r ~channel
  ^ " " ^ Service_telemetry_log_lines.table.bus.linger_note

let write op ~channel ?scope ?correlation_id ?trace payload =
  if active () then
    Printf.eprintf "%s\n%!"
      (line op ~channel ?scope ?correlation_id ?trace payload)

let write_linger ~channel =
  if active () then Printf.eprintf "%s\n%!" (linger_line ~channel)
