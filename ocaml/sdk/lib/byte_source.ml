let of_string bytes : Records.Byte_source.t =
  Produced
    {
      open_ = (fun () -> Eio.Flow.string_source bytes);
      length = Some (String.length bytes);
    }
