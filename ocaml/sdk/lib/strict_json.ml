let parse = Json_scan.strict ~past_double_held:false

let read source =
  Result.map (fun _ -> Yojson.Safe.from_string source) (parse source)

let write value = Yojson.Raw.to_string (Record_reader.json_safe value)
