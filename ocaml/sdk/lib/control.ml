(* Generated from protocol/specs/src/control/methods.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/control.ml) *)

module Method = struct
  type ('params, 'result) t = {
    name : string;
    exclusive : bool;
    sends : string list;
    params : 'params Models.descriptor;
    result : 'result Models.descriptor;
    params_schema : string;
        [@ocaml.doc
          "The $id of the schema its params are read against: a key of \
           Schema_texts.control_schemas."]
    result_schema : string;
        [@ocaml.doc "The $id of the schema its result is read against."]
  }
end

module Notification = struct
  type 'params t = {
    name : string;
    from : Enums.Control_sender.t;
    params : 'params Models.descriptor;
    params_schema : string;
        [@ocaml.doc
          "The $id of the schema its params are read against: a key of \
           Schema_texts.control_schemas."]
  }
end

let launcher_about : ([ `AboutParams ], [ `AboutResult ]) Method.t =
  {
    Method.name = "launcher.about";
    exclusive = false;
    sends = [];
    params = Models.about_params;
    result = Models.about_result;
    params_schema = "https://xynolog.org/protocol/AboutParams.json";
    result_schema = "https://xynolog.org/protocol/AboutResult.json";
  }

let runtimes_status :
    ([ `RuntimesStatusParams ], [ `RuntimesStatusResult ]) Method.t =
  {
    Method.name = "runtimes.status";
    exclusive = false;
    sends = [];
    params = Models.runtimes_status_params;
    result = Models.runtimes_status_result;
    params_schema = "https://xynolog.org/protocol/RuntimesStatusParams.json";
    result_schema = "https://xynolog.org/protocol/RuntimesStatusResult.json";
  }

let runtime_start : ([ `RuntimeStartParams ], [ `RuntimeStartResult ]) Method.t
    =
  {
    Method.name = "runtime.start";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.runtime_start_params;
    result = Models.runtime_start_result;
    params_schema = "https://xynolog.org/protocol/RuntimeStartParams.json";
    result_schema = "https://xynolog.org/protocol/RuntimeStartResult.json";
  }

let roots_list : ([ `RootsListParams ], [ `RootsListResult ]) Method.t =
  {
    Method.name = "roots.list";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.roots_list_params;
    result = Models.roots_list_result;
    params_schema = "https://xynolog.org/protocol/RootsListParams.json";
    result_schema = "https://xynolog.org/protocol/RootsListResult.json";
  }

let roots_init : ([ `RootsInitParams ], [ `RootsInitResult ]) Method.t =
  {
    Method.name = "roots.init";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.roots_init_params;
    result = Models.roots_init_result;
    params_schema = "https://xynolog.org/protocol/RootsInitParams.json";
    result_schema = "https://xynolog.org/protocol/RootsInitResult.json";
  }

let roots_forget : ([ `RootsForgetParams ], [ `RootsForgetResult ]) Method.t =
  {
    Method.name = "roots.forget";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.roots_forget_params;
    result = Models.roots_forget_result;
    params_schema = "https://xynolog.org/protocol/RootsForgetParams.json";
    result_schema = "https://xynolog.org/protocol/RootsForgetResult.json";
  }

let status_snapshot :
    ([ `StatusSnapshotParams ], [ `StatusSnapshotResult ]) Method.t =
  {
    Method.name = "status.snapshot";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.status_snapshot_params;
    result = Models.status_snapshot_result;
    params_schema = "https://xynolog.org/protocol/StatusSnapshotParams.json";
    result_schema = "https://xynolog.org/protocol/StatusSnapshotResult.json";
  }

let stack_start : ([ `StackStartParams ], [ `StackStartResult ]) Method.t =
  {
    Method.name = "stack.start";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.stack_start_params;
    result = Models.stack_start_result;
    params_schema = "https://xynolog.org/protocol/StackStartParams.json";
    result_schema = "https://xynolog.org/protocol/StackStartResult.json";
  }

let stack_stop : ([ `StackStopParams ], [ `StackStopResult ]) Method.t =
  {
    Method.name = "stack.stop";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.stack_stop_params;
    result = Models.stack_stop_result;
    params_schema = "https://xynolog.org/protocol/StackStopParams.json";
    result_schema = "https://xynolog.org/protocol/StackStopResult.json";
  }

let auth_login : ([ `AuthLoginParams ], [ `AuthLoginResult ]) Method.t =
  {
    Method.name = "auth.login";
    exclusive = true;
    sends = [ "notifications/progress"; "notifications/userAction" ];
    params = Models.auth_login_params;
    result = Models.auth_login_result;
    params_schema = "https://xynolog.org/protocol/AuthLoginParams.json";
    result_schema = "https://xynolog.org/protocol/AuthLoginResult.json";
  }

let auth_logout : ([ `AuthLogoutParams ], [ `AuthLogoutResult ]) Method.t =
  {
    Method.name = "auth.logout";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.auth_logout_params;
    result = Models.auth_logout_result;
    params_schema = "https://xynolog.org/protocol/AuthLogoutParams.json";
    result_schema = "https://xynolog.org/protocol/AuthLogoutResult.json";
  }

let identity_useradd :
    ([ `IdentityUseraddParams ], [ `IdentityUseraddResult ]) Method.t =
  {
    Method.name = "identity.useradd";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.identity_useradd_params;
    result = Models.identity_useradd_result;
    params_schema = "https://xynolog.org/protocol/IdentityUseraddParams.json";
    result_schema = "https://xynolog.org/protocol/IdentityUseraddResult.json";
  }

let identity_users_list :
    ([ `IdentityUsersListParams ], [ `IdentityUsersListResult ]) Method.t =
  {
    Method.name = "identity.users.list";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.identity_users_list_params;
    result = Models.identity_users_list_result;
    params_schema = "https://xynolog.org/protocol/IdentityUsersListParams.json";
    result_schema = "https://xynolog.org/protocol/IdentityUsersListResult.json";
  }

let identity_workers_list :
    ([ `IdentityWorkersListParams ], [ `IdentityWorkersListResult ]) Method.t =
  {
    Method.name = "identity.workers.list";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.identity_workers_list_params;
    result = Models.identity_workers_list_result;
    params_schema =
      "https://xynolog.org/protocol/IdentityWorkersListParams.json";
    result_schema =
      "https://xynolog.org/protocol/IdentityWorkersListResult.json";
  }

let identity_workers_grant :
    ([ `IdentityWorkersGrantParams ], [ `IdentityWorkersGrantResult ]) Method.t
    =
  {
    Method.name = "identity.workers.grant";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.identity_workers_grant_params;
    result = Models.identity_workers_grant_result;
    params_schema =
      "https://xynolog.org/protocol/IdentityWorkersGrantParams.json";
    result_schema =
      "https://xynolog.org/protocol/IdentityWorkersGrantResult.json";
  }

let identity_workers_revoke :
    ([ `IdentityWorkersRevokeParams ], [ `IdentityWorkersListResult ]) Method.t
    =
  {
    Method.name = "identity.workers.revoke";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.identity_workers_revoke_params;
    result = Models.identity_workers_list_result;
    params_schema =
      "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json";
    result_schema =
      "https://xynolog.org/protocol/IdentityWorkersListResult.json";
  }

let workers_list : ([ `WorkersListParams ], [ `WorkersListResult ]) Method.t =
  {
    Method.name = "workers.list";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.workers_list_params;
    result = Models.workers_list_result;
    params_schema = "https://xynolog.org/protocol/WorkersListParams.json";
    result_schema = "https://xynolog.org/protocol/WorkersListResult.json";
  }

let workers_add : ([ `WorkersAddParams ], [ `MachineWorker ]) Method.t =
  {
    Method.name = "workers.add";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.workers_add_params;
    result = Models.machine_worker;
    params_schema = "https://xynolog.org/protocol/WorkersAddParams.json";
    result_schema = "https://xynolog.org/protocol/MachineWorker.json";
  }

let workers_remove : ([ `WorkersRemoveParams ], [ `WorkersListResult ]) Method.t
    =
  {
    Method.name = "workers.remove";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.workers_remove_params;
    result = Models.workers_list_result;
    params_schema = "https://xynolog.org/protocol/WorkersRemoveParams.json";
    result_schema = "https://xynolog.org/protocol/WorkersListResult.json";
  }

let workers_give : ([ `WorkersGiveParams ], [ `MachineWorker ]) Method.t =
  {
    Method.name = "workers.give";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.workers_give_params;
    result = Models.machine_worker;
    params_schema = "https://xynolog.org/protocol/WorkersGiveParams.json";
    result_schema = "https://xynolog.org/protocol/MachineWorker.json";
  }

let workers_withdraw : ([ `WorkersWithdrawParams ], [ `MachineWorker ]) Method.t
    =
  {
    Method.name = "workers.withdraw";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.workers_withdraw_params;
    result = Models.machine_worker;
    params_schema = "https://xynolog.org/protocol/WorkersWithdrawParams.json";
    result_schema = "https://xynolog.org/protocol/MachineWorker.json";
  }

let logs_follow : ([ `LogsFollowParams ], [ `LogsFollowResult ]) Method.t =
  {
    Method.name = "logs.follow";
    exclusive = true;
    sends = [ "notifications/progress"; "notifications/log" ];
    params = Models.logs_follow_params;
    result = Models.logs_follow_result;
    params_schema = "https://xynolog.org/protocol/LogsFollowParams.json";
    result_schema = "https://xynolog.org/protocol/LogsFollowResult.json";
  }

let settings_list : ([ `SettingsListParams ], [ `SettingsListResult ]) Method.t
    =
  {
    Method.name = "settings.list";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.settings_list_params;
    result = Models.settings_list_result;
    params_schema = "https://xynolog.org/protocol/SettingsListParams.json";
    result_schema = "https://xynolog.org/protocol/SettingsListResult.json";
  }

let settings_get : ([ `SettingsGetParams ], [ `Setting ]) Method.t =
  {
    Method.name = "settings.get";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.settings_get_params;
    result = Models.setting;
    params_schema = "https://xynolog.org/protocol/SettingsGetParams.json";
    result_schema = "https://xynolog.org/protocol/Setting.json";
  }

let settings_set : ([ `SettingsSetParams ], [ `Setting ]) Method.t =
  {
    Method.name = "settings.set";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.settings_set_params;
    result = Models.setting;
    params_schema = "https://xynolog.org/protocol/SettingsSetParams.json";
    result_schema = "https://xynolog.org/protocol/Setting.json";
  }

let settings_unset : ([ `SettingsUnsetParams ], [ `Setting ]) Method.t =
  {
    Method.name = "settings.unset";
    exclusive = true;
    sends = [ "notifications/progress" ];
    params = Models.settings_unset_params;
    result = Models.setting;
    params_schema = "https://xynolog.org/protocol/SettingsUnsetParams.json";
    result_schema = "https://xynolog.org/protocol/Setting.json";
  }

let settings_path : ([ `SettingsPathParams ], [ `SettingsPathResult ]) Method.t
    =
  {
    Method.name = "settings.path";
    exclusive = true;
    sends = [];
    params = Models.settings_path_params;
    result = Models.settings_path_result;
    params_schema = "https://xynolog.org/protocol/SettingsPathParams.json";
    result_schema = "https://xynolog.org/protocol/SettingsPathResult.json";
  }

let service_host : ([ `ServiceHostParams ], [ `ServiceHostResult ]) Method.t =
  {
    Method.name = "service.host";
    exclusive = false;
    sends = [ "notifications/progress" ];
    params = Models.service_host_params;
    result = Models.service_host_result;
    params_schema = "https://xynolog.org/protocol/ServiceHostParams.json";
    result_schema = "https://xynolog.org/protocol/ServiceHostResult.json";
  }

let service_run : ([ `ServiceRunParams ], [ `ServiceRunResult ]) Method.t =
  {
    Method.name = "service.run";
    exclusive = true;
    sends =
      [
        "notifications/progress";
        "notifications/serviceStarted";
        "notifications/serviceOutput";
      ];
    params = Models.service_run_params;
    result = Models.service_run_result;
    params_schema = "https://xynolog.org/protocol/ServiceRunParams.json";
    result_schema = "https://xynolog.org/protocol/ServiceRunResult.json";
  }

let service_signal :
    ([ `ServiceSignalParams ], [ `ServiceSignalResult ]) Method.t =
  {
    Method.name = "service.signal";
    exclusive = false;
    sends = [ "notifications/progress" ];
    params = Models.service_signal_params;
    result = Models.service_signal_result;
    params_schema = "https://xynolog.org/protocol/ServiceSignalParams.json";
    result_schema = "https://xynolog.org/protocol/ServiceSignalResult.json";
  }

let notifications_progress : [ `Progress ] Notification.t =
  {
    Notification.name = "notifications/progress";
    from = Enums.Control_sender.Launcher;
    params = Models.progress;
    params_schema = "https://xynolog.org/protocol/Progress.json";
  }

let notifications_user_action : [ `UserAction ] Notification.t =
  {
    Notification.name = "notifications/userAction";
    from = Enums.Control_sender.Launcher;
    params = Models.user_action;
    params_schema = "https://xynolog.org/protocol/UserAction.json";
  }

let notifications_log : [ `LogRecord ] Notification.t =
  {
    Notification.name = "notifications/log";
    from = Enums.Control_sender.Launcher;
    params = Models.log_record;
    params_schema = "https://xynolog.org/protocol/LogRecord.json";
  }

let notifications_service_started : [ `ServiceStarted ] Notification.t =
  {
    Notification.name = "notifications/serviceStarted";
    from = Enums.Control_sender.Launcher;
    params = Models.service_started;
    params_schema = "https://xynolog.org/protocol/ServiceStarted.json";
  }

let notifications_service_output : [ `ServiceOutput ] Notification.t =
  {
    Notification.name = "notifications/serviceOutput";
    from = Enums.Control_sender.Launcher;
    params = Models.service_output;
    params_schema = "https://xynolog.org/protocol/ServiceOutput.json";
  }

let notifications_cancelled : [ `Cancelled ] Notification.t =
  {
    Notification.name = "notifications/cancelled";
    from = Enums.Control_sender.Client;
    params = Models.cancelled;
    params_schema = "https://xynolog.org/protocol/Cancelled.json";
  }

let error_data_schema = "https://xynolog.org/protocol/ErrorData.json"
[@@ocaml.doc
  "The $id of the schema a failed request's error data is read against."]
