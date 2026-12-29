type t = {
  client : Client.t;
  locale : string;
  delegated : bool Delegated.t;
  mutable disposed : bool;
}

let make client ~locale =
  { client; locale; delegated = Delegated.make false; disposed = false }

let is_generating t = Delegated.under_way t.delegated
let job t = Delegated.job t.delegated
let failure t = Delegated.failure t.delegated

let generate t ?asked_of (params : Records.Generation_job_params.t) =
  if not t.disposed then
    let params =
      match params.language with
      | None | Some "" -> { params with language = Some t.locale }
      | Some _ -> params
    in
    Delegated.show t.delegated true
      (Client.Yield.delegate t.client ?asked_of params)

let dismiss_job t = if not t.disposed then Delegated.dismiss t.delegated

let dispose t =
  if not t.disposed then (
    t.disposed <- true;
    Delegated.dispose t.delegated)
