(** What a request over the bus fails with: the bus request's code, or the
    transport's when the request never reached the bus. *)
type t =
  | Bus of Error_codes.Bus_request.t
  | Transport of Error_codes.Transport.t

val code : t -> string
(** The code, as protocol/specs/src/errors/codes.json states it. *)
