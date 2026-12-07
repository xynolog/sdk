(* What an event on a bus channel is, as every reader of one holds it: the
   shape of a channel's payload. *)

(* What a channel's payload must be. A channel that carries a component is
   held to it; an envelope is an object holding only its response; an empty
   or void payload is an object with no members. *)
let channel ~known (c : Bus.Registry.channel) =
  let named name =
    if known name then Ok (Shape.Ref name)
    else
      Error
        {
          Decode.file = Bus.Registry.file;
          pointer = "/channels";
          message =
            Printf.sprintf "%S carries %s, which is no component" c.name name;
        }
  in
  match Bus.Registry.carried c.shape with
  | Component component -> named component
  | Response schema ->
      Result.map
        (fun response ->
          Shape.Shape
            {
              Shape.empty with
              kinds = Some [ Object ];
              required = Some [ "response" ];
              members = [ ("response", response) ];
              closed = Some [ "response" ];
            })
        (named schema)
  | Nothing ->
      Ok
        (Shape.Shape
           { Shape.empty with kinds = Some [ Object ]; closed = Some [] })
