(* Where a knowledge base's stream was, protocol/specs/src/session/stored.json's
   [lastEventIds]: each resource's id, and the PersistedEventId of the last
   event read in its scope. *)

let place scope (value : Yojson.Raw.t) =
  match
    ( Identifiers.Resource_id.of_string scope,
      Models.read Models.persisted_event_id value )
  with
  | Ok _, Ok _ -> Some (scope, Record_reader.string value)
  | _ -> None

(* The places a stored text keeps: a pair that is not a resource's id and a
   PersistedEventId is skipped, and a text that is no object keeps none. *)
let of_text source =
  match Option.map Strict_json.parse source with
  | Some (Ok (`Assoc pairs)) ->
      List.filter_map (fun (scope, value) -> place scope value) pairs
  | _ -> []

let load storage key = of_text (Storage.get storage key)

(* Writes [places] over those kept, each that is a resource's id and a
   PersistedEventId. *)
let write storage key places =
  let places =
    List.filter_map
      (fun (scope, id) ->
        place scope (Storage_persister.json Storage_persister.string id))
      places
  in
  if places <> [] then
    Storage.update storage key (fun prior ->
        let kept =
          List.filter
            (fun (scope, _) -> not (List.mem_assoc scope places))
            (of_text prior)
        in
        Some
          (Yojson.Raw.to_string
             (`Assoc
                (List.map
                   (fun (scope, id) ->
                     (scope, Storage_persister.json Storage_persister.string id))
                   (kept @ places)))))
