(* The archivist-waits group: how long a Python service waits for the
   Archivist, its document's x-xynolog-limits (protocol/specs/src/archivist/
   openapi.json), for shared/python/service's client of it. *)

module P = Python_syntax

let path = "shared/python/service/src/xynolog_service/_archivist_waits.py"

let derive (spec : Spec.t) =
  let waits = Archivist_routes.waits spec in
  {
    Output.path;
    text =
      P.text
        {
          header =
            [
              "Generated from protocol/specs/src/"
              ^ Schema_texts.Model.archivist ^ "; do not edit.";
              "Regenerate: make generate (xynolog/sdk's "
              ^ Banner.writer __FILE__ ^ ")";
              Banner.python_exempt;
            ];
          doc =
            As_is
              "How long a caller waits for the Archivist: its document's \
               `x-xynolog-limits`.";
          imports = [ [ P.From ("typing", [ "Final" ]) ] ];
          body =
            P.assign "__all__"
              ~value:
                (P.List
                   (P.items
                      (List.map
                         (fun (w : Archivist_routes.wait) ->
                           P.item (P.Str (Text.upper_snake w.limit)))
                         waits)))
            :: List.map
                 (fun (w : Archivist_routes.wait) ->
                   P.assign
                     ~about:[ Prose ("`" ^ w.limit ^ "`: " ^ w.about) ]
                     ~annotation:(P.Name "Final") ~value:(P.Int w.seconds)
                     (Text.upper_snake w.limit))
                 waits;
        };
  }

let files ~root:_ ({ spec; _ } : Protocol.t) =
  match derive spec with
  | file -> Ok [ file ]
  | exception Definitions.Refused message ->
      Error
        [
          { Decode.file = Schema_texts.Model.archivist; pointer = ""; message };
        ]
