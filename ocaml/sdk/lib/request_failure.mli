type t = {
  code : Error_codes.Request_failure_code.t;
  message : string;
  status : int option;
  cause : exn option;
}
(** What a request fails with: its code, what went wrong, in the failure's own
    words when the peer answered with one (contract/TRANSPORT-CONTRACT.md §
    Requests), the status the gateway answered with when it answered, and what
    it failed with when that was not a peer, as an upload's source. *)
