let of_string bytes : Records.Byte_source.t =
  {
    open_ = (fun () -> Eio.Flow.string_source bytes);
    length = Some (String.length bytes);
  }
