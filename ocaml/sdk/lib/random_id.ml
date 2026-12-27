(* [bytes] of the system's cryptographic source, in lower-case hexadecimal. *)
let hex bytes =
  Mirage_crypto_rng_unix.getrandom bytes
  |> String.to_seq
  |> Seq.map (fun byte -> Printf.sprintf "%02x" (Char.code byte))
  |> List.of_seq |> String.concat ""

(* An id nobody else has: of a worker, of a client's list of them, of an
   asking for a job. *)
let fresh () = hex 16
