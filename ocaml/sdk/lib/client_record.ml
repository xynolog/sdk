(* A client's representation, apart from Client_core so that Testing can say on
   a client's errors with no public member. *)
type session_error = { code : Error_codes.Session.t; message : string }
type said = Own of session_error | Transport_failure of Http_wire.failure

type t = {
  links : Links.t;
  roster : Roster.t;
  cache : (Live_query.key, Yojson.Safe.t) Live_query.t;
  flush_cache : unit -> unit;
  keep : Storage_persister.persistence -> unit;
      (** Has the client keep for a person from now on, when it keeps for none
          yet: each query not yet asked begins from what was kept, and each
          scope the stream holds no place in from its kept place. *)
  session : Session.t;
  deliveries : Deliveries.t;
  tell : (Wire_stream.frame, Wire_stream.refusal) result -> unit;
  said : said Kept_for_first_reader.t;
  listeners :
    ((Wire_stream.frame, Wire_stream.refusal) result -> unit) ref list ref;
}
