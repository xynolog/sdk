(* What the gateway's HTTP surface states that an SDK's transport says:
   each operation of openapi.json's paths, by its operationId, with its
   method, its path (a parameter left as [{name}], for the SDK to fill),
   whether it is asked with an [Idempotency-Key], the media type it sends and
   the one it answers with; an operation that answers in several, once for
   each ([Operation_success.answers]); every header the
   gateway's operations name, those they are asked with apart from those they
   answer with, a header of both in both; every query parameter they take; the
   members of each upload, the multipart form an operation is sent; the form a service account posts with a client secret
   (session/ClientSecretForm.json), whose grant the client assertion's
   grantType refers to; the members of a bus frame (BusFrame); where each credential the gateway
   takes as a key goes, and by what name; and the media type a text a model is
   given is sent as, which its upload states nowhere
   (archivist/conversation-file-cases.json). Each SDK's writer names them in
   its language; filling a path and encoding a body stay the SDK's own. *)

let ( let* ) = Result.bind

type route = {
  name : string;
      (** Its operationId, or the name of one of its answers
          ([Operation_success.answers]). *)
  method_ : string;  (** Upper case, as it goes on the wire. *)
  path : string;
  keyed : bool;  (** Whether it is asked with an [Idempotency-Key]. *)
  sends : string option;  (** The request body's media type, if it has one. *)
  answers : string option;  (** The success's media type, if it has a body. *)
}

(* A member of the client secret form: one the form fixes, as the grant, or
   one the account fills, as its client id and secret. A fixed one's word is
   its [value] of the enumeration [Typing] declares it as, [type_]
   ([ClientSecretFormGrantType]), which each writer names as its SDK's
   types do. *)
type form_member =
  | Fixed of { name : string; value : string; type_ : string }
  | Filled of string

(* A member of an upload, and whether every upload sends it. *)
and upload_field = { field : string; required : bool }

(* The multipart form an operation is sent, by the schema it is of. *)
and upload = { schema : string; fields : upload_field list }

(* A credential the gateway takes as a key: where it goes, and its name
   there. *)
and api_key = { in_ : Openapi.location; name : string }

type t = {
  routes : route list;
  asked : string list;
      (** The headers the gateway's operations are asked with, each named once,
          as the document spells it. *)
  answered : string list;
      (** The headers the gateway's operations answer with, each named once, as
          the document spells it. *)
  queried : string list;
      (** The query parameters the gateway's operations take, each named once.
      *)
  uploads : upload list;  (** Each once, its members in its schema's order. *)
  client_secret_form : form_member list;  (** In the schema's order. *)
  bus_frame : string list;
  api_keys : (string * api_key) list;  (** By the security scheme's name. *)
  given_text_formats : (string * string) list;
      (** Each word of [given_text_kind], in the schema's order, and the media
          type of a text given to a model as that. *)
}

let given_text_kind = "GivenTextKind"

(* Each query parameter the gateway reads, by what a writer's constant is
   called for and the name it is sent by: an operation's is called for its
   name, and a credential's for its security scheme. *)
let query_parameters m =
  List.map (fun name -> (name, name)) m.queried
  @ List.filter_map
      (fun (scheme, (key : api_key)) ->
        match key.in_ with
        | Query -> Some (scheme, key.name)
        | Path | Header -> None)
      m.api_keys

(* A header's name as words, lower case, for a writer to case as its
   language names a constant ([WWW-Authenticate] is [www], [authenticate]). *)
let words header =
  List.map String.lowercase_ascii (String.split_on_char '-' header)

let refusal file pointer message = { Decode.file; pointer; message }

(* [f] of each of [xs], in order, or every refusal any of them gives. *)
let each f xs =
  let found, refused =
    List.fold_left
      (fun (found, refused) x ->
        match f x with
        | Ok y -> (y :: found, refused)
        | Error e -> (found, e @ refused))
      ([], []) xs
  in
  match refused with [] -> Ok (List.rev found) | e -> Error (List.rev e)

let one_media file pointer what = function
  | None | Some [] -> Ok None
  | Some [ (media, _) ] -> Ok (Some media)
  | Some _ ->
      Error [ refusal file pointer (what ^ " states more than one media type") ]

let response (spec : Spec.t) file pointer = function
  | Openapi.Inline r -> Ok r
  | Ref reference -> (
      let target, _ = Decode.resolve spec.Spec.ids reference in
      match List.assoc_opt target spec.responses with
      | Some r -> Ok r
      | None -> Error [ refusal file pointer ("names no response " ^ target) ])

(* What each SDK fills in a path by hand: a resource's [{id}], and what a
   conversation's paths name. A path that names any other parameter is one no
   SDK fills. *)
let filled = [ "id"; "conversationId"; "turnId"; "runId" ]

let filled_by_hand file path =
  let parameters =
    List.filter_map
      (fun segment ->
        let n = String.length segment in
        if n >= 2 && segment.[0] = '{' && segment.[n - 1] = '}' then
          Some (String.sub segment 1 (n - 2))
        else None)
      (String.split_on_char '/' path)
  in
  match List.filter (fun p -> not (List.mem p filled)) parameters with
  | [] -> Ok ()
  | other :: _ ->
      Error
        [
          refusal file "/"
            (Printf.sprintf "names the path parameter {%s}; the SDKs fill %s"
               other
               (Text.series (List.map (Printf.sprintf "{%s}") filled)));
        ]

let route spec file path method_ (operation : Openapi.operation) =
  let keyed =
    List.exists
      (fun (p : Openapi.parameter) ->
        p.in_ = Header && String.lowercase_ascii p.name = "idempotency-key")
      (Operation_parameters.of_operation spec operation)
  in
  let at = "/" ^ String.lowercase_ascii method_ in
  let* () = filled_by_hand file path in
  let* sends =
    match operation.request_body with
    | None -> Ok None
    | Some body ->
        one_media file (at ^ "/requestBody") "its request" (Some body.content)
  in
  let answered (name, answers) =
    { name; method_; path; keyed; sends; answers }
  in
  match Operation_success.of_operation operation with
  | None -> Error [ refusal file at "states other than one success" ]
  | Some (status, r) -> (
      let pointer = at ^ "/responses/" ^ status in
      let* r = response spec file pointer r in
      match r.content with
      | None | Some [] -> Ok [ answered (operation.operation_id, None) ]
      | Some content ->
          let answers = Operation_success.answers operation content in
          let names =
            List.map (fun (a : Operation_success.answer) -> a.name) answers
          in
          if List.compare_lengths (List.sort_uniq compare names) names <> 0 then
            Error
              [
                refusal file pointer
                  ("answers in media types whose routes go by one name: "
                 ^ String.concat ", " names);
              ]
          else
            Ok
              (List.map
                 (fun (a : Operation_success.answer) ->
                   answered (a.name, Some a.media))
                 answers))

let operations (spec : Spec.t) =
  each
    (fun (path, reference) ->
      let file, _ = Decode.resolve spec.Spec.ids reference in
      match List.assoc_opt file spec.path_items with
      | None ->
          Error
            [ refusal "openapi.json" "/paths" ("names no path item " ^ file) ]
      | Some (item : Openapi.path_item) ->
          Ok
            (List.filter_map
               (fun (method_, operation) ->
                 Option.map (fun o -> (file, path, method_, o)) operation)
               [ ("GET", item.get); ("PUT", item.put); ("POST", item.post) ]))
    spec.gateway.paths
  |> Result.map List.concat

(* Each name once, in order: a header's is the same in any case, and any
   other parameter's only as it is written. *)
let named (in_ : Openapi.location) names =
  let compared =
    match in_ with Header -> String.lowercase_ascii | Path | Query -> Fun.id
  in
  List.sort_uniq (fun a b -> compare (compared a) (compared b)) names

let answered spec operations =
  let* answered =
    each
      (fun (file, _, method_, (o : Openapi.operation)) ->
        each
          (fun (status, r) ->
            let pointer =
              "/" ^ String.lowercase_ascii method_ ^ "/responses/" ^ status
            in
            Result.map
              (fun (r : Openapi.response) ->
                List.map fst (Option.value r.headers ~default:[]))
              (response spec file pointer r))
          o.responses)
      operations
  in
  Ok (named Header (List.concat (List.concat answered)))

(* Every parameter the operations take that goes [in_]. *)
let taken in_ spec operations =
  named in_
    (List.concat_map
       (fun (_, _, _, (o : Openapi.operation)) ->
         List.filter_map
           (fun (p : Openapi.parameter) ->
             if p.in_ = in_ then Some p.name else None)
           (Operation_parameters.of_operation spec o))
       operations)

let members (spec : Spec.t) file =
  match List.assoc_opt file spec.schemas with
  | Some (Schema.Schema { properties = Some properties; _ }) ->
      Ok (List.map fst properties)
  | _ -> Error [ refusal file "/properties" "states no members" ]

(* The keywords a schema states beyond what it holds: what is said of it. *)
let described s = List.filter (fun k -> k <> "description") (Schema.keywords s)
let multipart = "multipart/form-data"

(* The schemas a form is stated by: the one its body names, or, where the body
   is told by a member to be one of several, each of those. *)
let forms (stated : Schema.schema) =
  let named = function
    | Schema.Schema ({ ref_ = Some reference; _ } as s)
      when Schema.keywords s = [ "$ref" ] ->
        Some reference
    | _ -> None
  in
  match (described stated, stated) with
  | [ "$ref" ], { ref_ = Some reference; _ } -> Some [ reference ]
  | [ "oneOf"; "discriminator" ], { one_of = Some members; _ } ->
      let references = List.filter_map named members in
      if List.length references = List.length members then Some references
      else None
  | _ -> None

let upload_of spec reference =
  let target, _ = Decode.resolve spec.Spec.ids reference in
  let schema = Definitions.stem target in
  match ((Typing.of_spec spec ~tables:[]).find schema).form with
  | Typing.Record { members; _ } ->
      let field (m : Typing.member) =
        { field = m.wire; required = m.required }
      in
      Ok { schema; fields = List.map field members }
  | _ -> Error [ refusal target "/" "is an upload's form, and no record" ]

let upload spec (file, _, method_, (operation : Openapi.operation)) =
  let sent =
    Option.bind operation.request_body (fun (body : Openapi.request_body) ->
        List.assoc_opt multipart body.content)
  in
  match sent with
  | None -> Ok []
  | Some { schema } -> (
      let stated =
        match schema with
        | Schema.Schema stated -> forms stated
        | Boolean_schema _ -> None
      in
      match stated with
      | Some references -> each (upload_of spec) references
      | None ->
          Error
            [
              refusal file
                ("/" ^ String.lowercase_ascii method_ ^ "/requestBody")
                "states its form in place, or states more of it than its \
                 schema's name, which is an upload's, or a choice of such \
                 names";
            ])

let uploads spec operations =
  let* found = each (upload spec) operations in
  Ok
    (List.fold_left
       (fun uploads u ->
         if List.exists (fun v -> v.schema = u.schema) uploads then uploads
         else uploads @ [ u ])
       [] (List.concat found))

let secret_form = "session/ClientSecretForm.json"

(* A member [name] of the client secret form: one the form fixes to the one
   word it states, or a string the account fills, whose bounds and pattern
   no reader reads. A fixed one is of the enumeration [declared] says
   [Typing] declares it as. *)
let form_member ~declared (name, schema) =
  let refused message =
    Error [ refusal secret_form ("/properties/" ^ Decode.escape name) message ]
  in
  match schema with
  | Schema.Schema
      ({ type_ = Some [ String ]; enum = Some [ String_literal value ]; _ } as l)
    when described l = [ "type"; "enum" ] -> (
      match declared name with
      | Some type_ -> Ok (Fixed { name; value; type_ })
      | None -> refused "is no enumeration in place Typing declares")
  | Schema.Schema ({ type_ = Some [ String ]; enum = None; _ } as l)
    when List.for_all
           (fun k -> List.mem k [ "type"; "minLength"; "maxLength"; "pattern" ])
           (described l) ->
      Ok (Filled name)
  | _ -> refused "is neither one word nor a string"

(* The client secret form's members, in order. A keyword the reader does
   not know is refused. *)
let client_secret_form (spec : Spec.t) =
  let members =
    match
      ((Typing.of_spec spec ~tables:[]).find (Definitions.stem secret_form))
        .form
    with
    | Typing.Record { members; _ } -> members
    | _ -> []
  in
  let declared name =
    List.find_map
      (fun (m : Typing.member) ->
        match m.ty with
        | Typing.Inline { name = type_; form = Typing.Enum _; _ }
          when m.wire = name ->
            Some type_
        | _ -> None)
      members
  in
  match List.assoc_opt secret_form spec.schemas with
  | Some (Schema.Schema ({ properties = Some properties; _ } as s))
    when s.type_ = Some [ Object ]
         && (match s.additional_properties with
           | None | Some (Schema.Boolean_schema false) -> true
           | Some _ -> false)
         && List.for_all
              (fun k ->
                List.mem k
                  [
                    "title";
                    "type";
                    "properties";
                    "required";
                    "additionalProperties";
                  ])
              (described s) -> (
      match
        List.filter
          (fun r -> not (List.mem_assoc r properties))
          (Option.value s.required ~default:[])
      with
      | [] -> each (form_member ~declared) properties
      | unstated ->
          Error
            (List.map
               (fun r ->
                 refusal secret_form "/required"
                   ("requires " ^ r ^ ", which it has not"))
               unstated))
  | _ -> Error [ refusal secret_form "" "is no object of named members" ]

(* The media type of each kind of text a model is given, as the [cases] that
   keep one of that kind state it, which is one. *)
let given_text_formats
    (cases : Tables.Archivist_conversation_file_cases.given_item list) =
  let module T = Tables.Archivist_conversation_file_cases in
  each
    (fun kind ->
      let word = T.given_text_kind_value kind in
      let refused message =
        Error
          [
            refusal "archivist/conversation-file-cases.json" "/given"
              (Printf.sprintf "states %s of a text given as %s" message word);
          ]
      in
      match
        List.filter (fun (c : T.given_item) -> c.made_as = kind) cases
        |> List.map (fun (c : T.given_item) -> c.format)
        |> List.sort_uniq compare
      with
      | [ format ] -> Ok (word, format)
      | [] -> refused "no media type"
      | _ -> refused "more than one media type")
    T.given_text_kind_all

let derive (spec : Spec.t) =
  let* operations = operations spec in
  let* routes =
    each
      (fun (file, path, method_, operation) ->
        route spec file path method_ operation)
      operations
    |> Result.map List.concat
  in
  let* answered = answered spec operations in
  let* uploads = uploads spec operations in
  let* bus_frame = members spec "components/schemas/BusFrame.json" in
  let* client_secret_form = client_secret_form spec in
  let api_keys =
    List.filter_map
      (function
        | scheme, Openapi.Api_key { in_; name; _ } ->
            Some (scheme, { in_; name })
        | _, _ -> None)
      spec.gateway.components.security_schemes
  in
  let* given_text_formats =
    given_text_formats spec.tables.archivist_conversation_file_cases.given
  in
  Ok
    {
      routes;
      asked = taken Header spec operations;
      answered;
      queried = taken Query spec operations;
      uploads;
      client_secret_form;
      bus_frame;
      api_keys;
      given_text_formats;
    }
