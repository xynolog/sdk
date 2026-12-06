(* The names of the sign-in store's files, and where on its lock a Windows
   writer locks (sign-in-store/names.json). Every SDK's lock call locks one
   byte, so a table whose Windows writer locks any other count is refused. *)

module T = Tables.Sign_in_store_names

let file = "sign-in-store/names.json"

let derive (table : T.t) =
  match table.windows_lock_length.value with
  | 1 -> Ok table
  | length ->
      Error
        [
          {
            Decode.file;
            pointer = "/windowsLockLength/value";
            message =
              Printf.sprintf "is %d: every SDK's lock call locks one byte"
                length;
          };
        ]

(* The high word of the locked byte's offset, in hexadecimal digits. *)
let offset_high_hex (table : T.t) =
  Printf.sprintf "%x" table.windows_lock_offset_high.value
