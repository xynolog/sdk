let representations (descriptor : Records.Resource_descriptor.t) =
  match descriptor.representations with
  | Representation one -> [ one ]
  | List several -> several

let primary_representation descriptor =
  List.find_opt
    (fun (representation : Records.Representation.t) ->
      representation.rel = Some Display)
    (representations descriptor)

let primary_media_type descriptor =
  Option.map
    (fun (r : Records.Representation.t) -> r.media_type)
    (primary_representation descriptor)

let entity_types (descriptor : Records.Resource_descriptor.t) =
  Option.value descriptor.entity_types ~default:[]

let anchored_text_checksum descriptor =
  let absent kind = Error { Records.Anchored_text_absent.kind } in
  match primary_representation descriptor with
  | Some display when Media_types.derives_text display.media_type -> (
      let read_from_it (representation : Records.Representation.t) =
        if
          representation.rel = Some Anchored_text
          && Option.is_some display.checksum
          && representation.content_checksum = display.checksum
        then representation.checksum
        else None
      in
      match List.find_map read_from_it (representations descriptor) with
      | Some checksum -> Ok checksum
      | None -> absent Not_yet)
  | Some _ | None -> absent No_map

let no_anchored_text why =
  Error
    {
      Request_failure.code = `Transport Error_codes.Transport.Error;
      message = "The file is not an anchored text: " ^ why;
      status = None;
      cause = None;
    }

(* What [read] makes of each of [values], given its place, or the first
   failure. *)
let each read values =
  let rec from at made = function
    | [] -> Ok (List.rev made)
    | value :: rest -> (
        match read at value with
        | Ok one -> from (at + 1) (one :: made) rest
        | Error _ as failed -> failed)
  in
  from 0 [] values

let items (extracted : Records.Page_anchored_text_extracted.t) =
  let length =
    Uutf.String.fold_utf_8 (fun count _ _ -> count + 1) 0 extracted.text
    |> Float.of_int
  in
  let item at (line : Records.Page_anchored_text_extracted_lines_item.t) place =
    function
    | [ x; width; start; end_ ]
      when Float.is_integer start && Float.is_integer end_ && 0. <= start
           && start < end_ && end_ <= length ->
        Ok
          {
            Records.Pdf_text_item.start = Float.to_int start;
            end_ = Float.to_int end_;
            page = line.p;
            x;
            y = line.y;
            width;
            height = line.h;
          }
    | _ ->
        no_anchored_text
          (Printf.sprintf "its `lines[%d].words[%d]` is no stretch of its text"
             at place)
  in
  each (fun at line -> each (item at line) line.words) extracted.lines
  |> Result.map List.concat

let unpack_anchored_text data =
  match Models.decode Models.page_anchored_text data with
  | Error (Invalid_json _) -> no_anchored_text "it is no JSON"
  | Error (Invalid_payload fault) -> no_anchored_text (Refusals.said fault)
  | Ok model -> (
      match Records.Page_anchored_text.of_model model with
      | PageAnchoredTextDeclined { declined } ->
          Ok
            (Records.Extraction_outcome.ExtractionDeclined
               { kind = Declined; declined })
      | PageAnchoredTextExtracted extracted ->
          items extracted
          |> Result.map (fun items ->
              Records.Extraction_outcome.ExtractedText
                {
                  kind = Extracted;
                  text = extracted.text;
                  items;
                  method_ = extracted.method_;
                  pdf_class = extracted.pdf_class;
                  ocr_confidence = extracted.ocr_confidence;
                  unread_pages = extracted.unread_pages;
                }))
