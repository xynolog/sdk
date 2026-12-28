(* What an operation answers a call that succeeds, by its status: its one 2xx.
   A 206 beside it is not counted. It answers a `Range` with a part of what
   the success carries. *)
let of_operation (operation : Openapi.operation) =
  match
    List.filter
      (fun (status, _) ->
        String.starts_with ~prefix:"2" status && status <> "206")
      operation.responses
  with
  | [ success ] -> Some success
  | _ -> None

(* One of the ways a success answers: by the name it goes by, and in which media
   type, of which schema. *)
type answer = { name : string; media : string; schema : Schema.t }

(* The answers a success with this [content] gives, one for each media type a
   caller may ask for. The first goes by its operation's id, and each further
   one by its media type's subtype as well: the description of a resource, in
   [application/ld+json], is [getResourceRepresentationAsLdJson]. *)
let answers (operation : Openapi.operation) content =
  List.mapi
    (fun at (media, (content : Openapi.media_type)) ->
      let further =
        if at = 0 then ""
        else "As" ^ Text.pascal (List.nth (String.split_on_char '/' media) 1)
      in
      {
        name = operation.operation_id ^ further;
        media;
        schema = content.schema;
      })
    content
