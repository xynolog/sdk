(* A response body a test writes as it goes: each string added to the stream is
   read as the body's next bytes, and a read waits for the next string. *)

module Source = struct
  type t = string Eio.Stream.t * string ref

  let read_methods = []

  let single_read (stream, pending) buffer =
    if !pending = "" then pending := Eio.Stream.take stream;
    let length = min (Cstruct.length buffer) (String.length !pending) in
    Cstruct.blit_from_string !pending 0 buffer 0 length;
    pending := String.sub !pending length (String.length !pending - length);
    length
end

let create () : string Eio.Stream.t = Eio.Stream.create max_int

let source stream : Eio.Flow.source_ty Eio.Resource.t =
  Eio.Resource.T ((stream, ref ""), Eio.Flow.Pi.source (module Source))

(* A request body, read whole. *)
let text body = Eio.Buf_read.(take_all (of_flow ~max_size:max_int body))
