(* Generated from protocol/specs/src/client/surface.json and bus/registry.json; do not edit.
   Regenerate: make generate (codegen/lib/worker_channels/ocaml.ml) *)

let job_claim_channels =
  [
    Bus_registry.Channel Bus_registry.Channels.job_register_workers_ok;
    Bus_registry.Channel Bus_registry.Channels.job_register_workers_failed;
    Bus_registry.Channel Bus_registry.Channels.job_claimed;
    Bus_registry.Channel Bus_registry.Channels.job_claim_failed;
    Bus_registry.Channel Bus_registry.Channels.job_settle_ok;
    Bus_registry.Channel Bus_registry.Channels.job_settle_failed;
    Bus_registry.Channel Bus_registry.Channels.job_status_result;
    Bus_registry.Channel Bus_registry.Channels.job_status_failed;
    Bus_registry.Channel Bus_registry.Channels.job_announce;
  ]

let job_commit_channels =
  [
    Bus_registry.Channel Bus_registry.Channels.mark_commit_ok;
    Bus_registry.Channel Bus_registry.Channels.mark_commit_failed;
  ]
