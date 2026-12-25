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
