// Generated from protocol/specs/src/control/methods.json; do not edit.
// Regenerate: make generate (codegen/lib/rust_types/rust_types.ml)
/// `launcher.about`: What the launcher is: its version and the API versions it speaks. It reads none of the machine's state.
pub struct LauncherAbout;
impl ControlMethod for LauncherAbout {
    const NAME: &'static str = "launcher.about";
    const EXCLUSIVE: bool = false;
    const SENDS: &'static [&'static str] = &[];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/AboutParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/AboutResult.json";
    type Params = crate::types::AboutParams;
    type Result = crate::types::AboutResult;
}

/// `runtimes.status`: Each container runtime the launcher drives: whether this machine has it, and whether it answers, every one asked at once and each within 10 seconds; and the machine's choice. A start asks its runtime the same way before it reads a secret.
pub struct RuntimesStatus;
impl ControlMethod for RuntimesStatus {
    const NAME: &'static str = "runtimes.status";
    const EXCLUSIVE: bool = false;
    const SENDS: &'static [&'static str] = &[];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/RuntimesStatusParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/RuntimesStatusResult.json";
    type Params = crate::types::RuntimesStatusParams;
    type Result = crate::types::RuntimesStatusResult;
}

/// `runtime.start`: Start a container runtime this machine has, and answer once it answers, or fail after 120 seconds: xynolog runtime start. A runtime the launcher cannot start (another vendor's docker, a daemon the system's service manager runs) is refused with control.runtime-not-startable, and its message says how.
pub struct RuntimeStart;
impl ControlMethod for RuntimeStart {
    const NAME: &'static str = "runtime.start";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/RuntimeStartParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/RuntimeStartResult.json";
    type Params = crate::types::RuntimeStartParams;
    type Result = crate::types::RuntimeStartResult;
}

/// `roots.list`: Every knowledge base this machine knows: xynolog roots.
pub struct RootsList;
impl ControlMethod for RootsList {
    const NAME: &'static str = "roots.list";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/RootsListParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/RootsListResult.json";
    type Params = crate::types::RootsListParams;
    type Result = crate::types::RootsListResult;
}

/// `roots.init`: Create and register a new local knowledge base: xynolog init.
pub struct RootsInit;
impl ControlMethod for RootsInit {
    const NAME: &'static str = "roots.init";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/RootsInitParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/RootsInitResult.json";
    type Params = crate::types::RootsInitParams;
    type Result = crate::types::RootsInitResult;
}

/// `roots.forget`: Remove one registry row, and no file: xynolog forget.
pub struct RootsForget;
impl ControlMethod for RootsForget {
    const NAME: &'static str = "roots.forget";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/RootsForgetParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/RootsForgetResult.json";
    type Params = crate::types::RootsForgetParams;
    type Result = crate::types::RootsForgetResult;
}

/// `status.snapshot`: Each knowledge base's stack, and the services they share: xynolog status. A service under a runtime that does not answer reads unknown, and is not inspected.
pub struct StatusSnapshot;
impl ControlMethod for StatusSnapshot {
    const NAME: &'static str = "status.snapshot";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/StatusSnapshotParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/StatusSnapshotResult.json";
    type Params = crate::types::StatusSnapshotParams;
    type Result = crate::types::StatusSnapshotResult;
}

/// `stack.start`: Start a stack, or some of its services: xynolog start. Before it reads a secret, it asks its runtime as runtimes.status does, and refuses with control.runtime-not-running or control.runtime-not-answering when the runtime does not answer, and with control.image-missing when an image the stack's documents name as built on this machine is not here.
pub struct StackStart;
impl ControlMethod for StackStart {
    const NAME: &'static str = "stack.start";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/StackStartParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/StackStartResult.json";
    type Params = crate::types::StackStartParams;
    type Result = crate::types::StackStartResult;
}

/// `stack.stop`: Stop a stack, or some of its services: xynolog stop.
pub struct StackStop;
impl ControlMethod for StackStop {
    const NAME: &'static str = "stack.stop";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/StackStopParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/StackStopResult.json";
    type Params = crate::types::StackStopParams;
    type Result = crate::types::StackStopResult;
}

/// `auth.login`: Sign in at the issuer a stack's knowledge base trusts, by the device grant, and keep the session in the launcher's store: xynolog login. Exclusive until it has sent the device code; the wait for the person is not.
pub struct AuthLogin;
impl ControlMethod for AuthLogin {
    const NAME: &'static str = "auth.login";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress", "notifications/userAction"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/AuthLoginParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/AuthLoginResult.json";
    type Params = crate::types::AuthLoginParams;
    type Result = crate::types::AuthLoginResult;
}

/// `auth.logout`: End the launcher's session for a stack: xynolog logout.
pub struct AuthLogout;
impl ControlMethod for AuthLogout {
    const NAME: &'static str = "auth.logout";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/AuthLogoutParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/AuthLogoutResult.json";
    type Params = crate::types::AuthLogoutParams;
    type Result = crate::types::AuthLogoutResult;
}

/// `identity.useradd`: Create an account in a local knowledge base's launcher-managed Keycloak realm: xynolog useradd. A supplied password is secret request data and is never narrated or persisted; a generated password is returned once in the result.
pub struct IdentityUseradd;
impl ControlMethod for IdentityUseradd {
    const NAME: &'static str = "identity.useradd";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/IdentityUseraddParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/IdentityUseraddResult.json";
    type Params = crate::types::IdentityUseraddParams;
    type Result = crate::types::IdentityUseraddResult;
}

/// `identity.users.list`: List accounts in one local knowledge base's launcher-managed Keycloak realm. Passwords and tokens are never returned.
pub struct IdentityUsersList;
impl ControlMethod for IdentityUsersList {
    const NAME: &'static str = "identity.users.list";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/IdentityUsersListParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/IdentityUsersListResult.json";
    type Params = crate::types::IdentityUsersListParams;
    type Result = crate::types::IdentityUsersListResult;
}

/// `identity.workers.list`: List the workers other people run that one local knowledge base's launcher-managed Keycloak realm lets in: xynolog identity workers. A worker is not listed as a person, and no key is returned.
pub struct IdentityWorkersList;
impl ControlMethod for IdentityWorkersList {
    const NAME: &'static str = "identity.workers.list";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str =
        "https://xynolog.org/protocol/IdentityWorkersListParams.json";
    const RESULT_SCHEMA: &'static str =
        "https://xynolog.org/protocol/IdentityWorkersListResult.json";
    type Params = crate::types::IdentityWorkersListParams;
    type Result = crate::types::IdentityWorkersListResult;
}

/// `identity.workers.grant`: Let in a worker somebody else runs, by the public half of its key: xynolog identity grant. Granting a name again gives its account the key stated.
pub struct IdentityWorkersGrant;
impl ControlMethod for IdentityWorkersGrant {
    const NAME: &'static str = "identity.workers.grant";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str =
        "https://xynolog.org/protocol/IdentityWorkersGrantParams.json";
    const RESULT_SCHEMA: &'static str =
        "https://xynolog.org/protocol/IdentityWorkersGrantResult.json";
    type Params = crate::types::IdentityWorkersGrantParams;
    type Result = crate::types::IdentityWorkersGrantResult;
}

/// `identity.workers.revoke`: Take a worker somebody else runs out of the realm, account and all, and answer those that remain: xynolog identity revoke.
pub struct IdentityWorkersRevoke;
impl ControlMethod for IdentityWorkersRevoke {
    const NAME: &'static str = "identity.workers.revoke";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str =
        "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json";
    const RESULT_SCHEMA: &'static str =
        "https://xynolog.org/protocol/IdentityWorkersListResult.json";
    type Params = crate::types::IdentityWorkersRevokeParams;
    type Result = crate::types::IdentityWorkersListResult;
}

/// `workers.list`: The workers this machine can run, whoever defines each, with the knowledge bases each is switched on for: xynolog worker list.
pub struct WorkersList;
impl ControlMethod for WorkersList {
    const NAME: &'static str = "workers.list";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/WorkersListParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/WorkersListResult.json";
    type Params = crate::types::WorkersListParams;
    type Result = crate::types::WorkersListResult;
}

/// `workers.add`: Add a worker this machine provides, with a key of its own and the models it is given: xynolog worker add. It does not run yet, and is off at every knowledge base that has started before: xynolog worker kb add switches it on.
pub struct WorkersAdd;
impl ControlMethod for WorkersAdd {
    const NAME: &'static str = "workers.add";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/WorkersAddParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/MachineWorker.json";
    type Params = crate::types::WorkersAddParams;
    type Result = crate::types::MachineWorker;
}

/// `workers.remove`: Remove a worker this machine provides, and answer those that remain: xynolog worker remove. It is stopped, gives back what it holds wherever a stack runs, its accounts here are locked, and its key is destroyed. What it did stays in each record under its name.
pub struct WorkersRemove;
impl ControlMethod for WorkersRemove {
    const NAME: &'static str = "workers.remove";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/WorkersRemoveParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/WorkersListResult.json";
    type Params = crate::types::WorkersRemoveParams;
    type Result = crate::types::WorkersListResult;
}

/// `workers.give`: Switch a worker on for one local knowledge base: xynolog worker kb add. Where that stack runs, the worker has its account and works there when this is answered; where it does not, from its next start.
pub struct WorkersGive;
impl ControlMethod for WorkersGive {
    const NAME: &'static str = "workers.give";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/WorkersGiveParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/MachineWorker.json";
    type Params = crate::types::WorkersGiveParams;
    type Result = crate::types::MachineWorker;
}

/// `workers.withdraw`: Switch a worker off for one local knowledge base: xynolog worker kb remove. It gives back what it holds there and its account there is locked, at once where that stack runs, and otherwise when it next starts. At an issuer somebody else runs, its account is theirs to lock, and a warning in the progress says so. Switched on again, it is the same worker in the record.
pub struct WorkersWithdraw;
impl ControlMethod for WorkersWithdraw {
    const NAME: &'static str = "workers.withdraw";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/WorkersWithdrawParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/MachineWorker.json";
    type Params = crate::types::WorkersWithdrawParams;
    type Result = crate::types::MachineWorker;
}

/// `logs.follow`: Follow a stack's service logs until the client cancels or every source ends: xynolog logs. Exclusive while it finds the containers; the follow is not.
pub struct LogsFollow;
impl ControlMethod for LogsFollow {
    const NAME: &'static str = "logs.follow";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress", "notifications/log"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/LogsFollowParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/LogsFollowResult.json";
    type Params = crate::types::LogsFollowParams;
    type Result = crate::types::LogsFollowResult;
}

/// `settings.list`: Every setting the launcher keeps: xynolog settings.
pub struct SettingsList;
impl ControlMethod for SettingsList {
    const NAME: &'static str = "settings.list";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/SettingsListParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/SettingsListResult.json";
    type Params = crate::types::SettingsListParams;
    type Result = crate::types::SettingsListResult;
}

/// `settings.get`: One setting: xynolog settings \<name>.
pub struct SettingsGet;
impl ControlMethod for SettingsGet {
    const NAME: &'static str = "settings.get";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/SettingsGetParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/Setting.json";
    type Params = crate::types::SettingsGetParams;
    type Result = crate::types::Setting;
}

/// `settings.set`: Set a setting, checked as a start would check it: xynolog settings \<name> \<value>.
pub struct SettingsSet;
impl ControlMethod for SettingsSet {
    const NAME: &'static str = "settings.set";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/SettingsSetParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/Setting.json";
    type Params = crate::types::SettingsSetParams;
    type Result = crate::types::Setting;
}

/// `settings.unset`: Return a setting to its default: xynolog settings \<name> --unset.
pub struct SettingsUnset;
impl ControlMethod for SettingsUnset {
    const NAME: &'static str = "settings.unset";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/SettingsUnsetParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/Setting.json";
    type Params = crate::types::SettingsUnsetParams;
    type Result = crate::types::Setting;
}

/// `settings.path`: Where a machine document is: xynolog settings \<document> --path.
pub struct SettingsPath;
impl ControlMethod for SettingsPath {
    const NAME: &'static str = "settings.path";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &[];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/SettingsPathParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/SettingsPathResult.json";
    type Params = crate::types::SettingsPathParams;
    type Result = crate::types::SettingsPathResult;
}

/// `service.host`: Where this machine and a run's instance meet under a runtime: the host address an instance's ports are published on and its dials of this machine go to. A caller asks it before it writes an instance's document.
pub struct ServiceHost;
impl ControlMethod for ServiceHost {
    const NAME: &'static str = "service.host";
    const EXCLUSIVE: bool = false;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceHostParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceHostResult.json";
    type Params = crate::types::ServiceHostParams;
    type Result = crate::types::ServiceHostResult;
}

/// `service.run`: Run one instance of a knowledge base's own service once, from the image its stack documents name, unsupervised, on the caller's document, arguments, environment and mounts, and answer when it exits: xynolog run. Exclusive until its container runs; the wait for its exit is not.
pub struct ServiceRun;
impl ControlMethod for ServiceRun {
    const NAME: &'static str = "service.run";
    const EXCLUSIVE: bool = true;
    const SENDS: &'static [&'static str] = &[
        "notifications/progress",
        "notifications/serviceStarted",
        "notifications/serviceOutput",
    ];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceRunParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceRunResult.json";
    type Params = crate::types::ServiceRunParams;
    type Result = crate::types::ServiceRunResult;
}

/// `service.signal`: Send a run's instance SIGTERM, then SIGKILL if it outlives 30 seconds, or SIGKILL at once: xynolog signal.
pub struct ServiceSignal;
impl ControlMethod for ServiceSignal {
    const NAME: &'static str = "service.signal";
    const EXCLUSIVE: bool = false;
    const SENDS: &'static [&'static str] = &["notifications/progress"];
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceSignalParams.json";
    const RESULT_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceSignalResult.json";
    type Params = crate::types::ServiceSignalParams;
    type Result = crate::types::ServiceSignalResult;
}

/// `notifications/progress`: A line of what a request is doing.
pub struct NotificationsProgress;
impl ControlNotification for NotificationsProgress {
    const NAME: &'static str = "notifications/progress";
    const FROM: ControlSender = ControlSender::Launcher;
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/Progress.json";
    type Params = crate::types::Progress;
}

/// `notifications/userAction`: A sign-in waits for a person to enter a code.
pub struct NotificationsUserAction;
impl ControlNotification for NotificationsUserAction {
    const NAME: &'static str = "notifications/userAction";
    const FROM: ControlSender = ControlSender::Launcher;
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/UserAction.json";
    type Params = crate::types::UserAction;
}

/// `notifications/log`: A line a followed service wrote.
pub struct NotificationsLog;
impl ControlNotification for NotificationsLog {
    const NAME: &'static str = "notifications/log";
    const FROM: ControlSender = ControlSender::Launcher;
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/LogRecord.json";
    type Params = crate::types::LogRecord;
}

/// `notifications/serviceStarted`: A run's instance is running.
pub struct NotificationsServiceStarted;
impl ControlNotification for NotificationsServiceStarted {
    const NAME: &'static str = "notifications/serviceStarted";
    const FROM: ControlSender = ControlSender::Launcher;
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceStarted.json";
    type Params = crate::types::ServiceStarted;
}

/// `notifications/serviceOutput`: A line a run's instance wrote.
pub struct NotificationsServiceOutput;
impl ControlNotification for NotificationsServiceOutput {
    const NAME: &'static str = "notifications/serviceOutput";
    const FROM: ControlSender = ControlSender::Launcher;
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/ServiceOutput.json";
    type Params = crate::types::ServiceOutput;
}

/// `notifications/cancelled`: The client gives up on a request.
pub struct NotificationsCancelled;
impl ControlNotification for NotificationsCancelled {
    const NAME: &'static str = "notifications/cancelled";
    const FROM: ControlSender = ControlSender::Client;
    const PARAMS_SCHEMA: &'static str = "https://xynolog.org/protocol/Cancelled.json";
    type Params = crate::types::Cancelled;
}

pub const CONTROL_METHODS: &[ControlMethodRow] = &[
    ControlMethodRow {
        name: "launcher.about",
        exclusive: false,
        sends: &[],
        params_schema: "https://xynolog.org/protocol/AboutParams.json",
        result_schema: "https://xynolog.org/protocol/AboutResult.json",
    },
    ControlMethodRow {
        name: "runtimes.status",
        exclusive: false,
        sends: &[],
        params_schema: "https://xynolog.org/protocol/RuntimesStatusParams.json",
        result_schema: "https://xynolog.org/protocol/RuntimesStatusResult.json",
    },
    ControlMethodRow {
        name: "runtime.start",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/RuntimeStartParams.json",
        result_schema: "https://xynolog.org/protocol/RuntimeStartResult.json",
    },
    ControlMethodRow {
        name: "roots.list",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/RootsListParams.json",
        result_schema: "https://xynolog.org/protocol/RootsListResult.json",
    },
    ControlMethodRow {
        name: "roots.init",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/RootsInitParams.json",
        result_schema: "https://xynolog.org/protocol/RootsInitResult.json",
    },
    ControlMethodRow {
        name: "roots.forget",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/RootsForgetParams.json",
        result_schema: "https://xynolog.org/protocol/RootsForgetResult.json",
    },
    ControlMethodRow {
        name: "status.snapshot",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/StatusSnapshotParams.json",
        result_schema: "https://xynolog.org/protocol/StatusSnapshotResult.json",
    },
    ControlMethodRow {
        name: "stack.start",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/StackStartParams.json",
        result_schema: "https://xynolog.org/protocol/StackStartResult.json",
    },
    ControlMethodRow {
        name: "stack.stop",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/StackStopParams.json",
        result_schema: "https://xynolog.org/protocol/StackStopResult.json",
    },
    ControlMethodRow {
        name: "auth.login",
        exclusive: true,
        sends: &["notifications/progress", "notifications/userAction"],
        params_schema: "https://xynolog.org/protocol/AuthLoginParams.json",
        result_schema: "https://xynolog.org/protocol/AuthLoginResult.json",
    },
    ControlMethodRow {
        name: "auth.logout",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/AuthLogoutParams.json",
        result_schema: "https://xynolog.org/protocol/AuthLogoutResult.json",
    },
    ControlMethodRow {
        name: "identity.useradd",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/IdentityUseraddParams.json",
        result_schema: "https://xynolog.org/protocol/IdentityUseraddResult.json",
    },
    ControlMethodRow {
        name: "identity.users.list",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/IdentityUsersListParams.json",
        result_schema: "https://xynolog.org/protocol/IdentityUsersListResult.json",
    },
    ControlMethodRow {
        name: "identity.workers.list",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/IdentityWorkersListParams.json",
        result_schema: "https://xynolog.org/protocol/IdentityWorkersListResult.json",
    },
    ControlMethodRow {
        name: "identity.workers.grant",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/IdentityWorkersGrantParams.json",
        result_schema: "https://xynolog.org/protocol/IdentityWorkersGrantResult.json",
    },
    ControlMethodRow {
        name: "identity.workers.revoke",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json",
        result_schema: "https://xynolog.org/protocol/IdentityWorkersListResult.json",
    },
    ControlMethodRow {
        name: "workers.list",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/WorkersListParams.json",
        result_schema: "https://xynolog.org/protocol/WorkersListResult.json",
    },
    ControlMethodRow {
        name: "workers.add",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/WorkersAddParams.json",
        result_schema: "https://xynolog.org/protocol/MachineWorker.json",
    },
    ControlMethodRow {
        name: "workers.remove",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/WorkersRemoveParams.json",
        result_schema: "https://xynolog.org/protocol/WorkersListResult.json",
    },
    ControlMethodRow {
        name: "workers.give",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/WorkersGiveParams.json",
        result_schema: "https://xynolog.org/protocol/MachineWorker.json",
    },
    ControlMethodRow {
        name: "workers.withdraw",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/WorkersWithdrawParams.json",
        result_schema: "https://xynolog.org/protocol/MachineWorker.json",
    },
    ControlMethodRow {
        name: "logs.follow",
        exclusive: true,
        sends: &["notifications/progress", "notifications/log"],
        params_schema: "https://xynolog.org/protocol/LogsFollowParams.json",
        result_schema: "https://xynolog.org/protocol/LogsFollowResult.json",
    },
    ControlMethodRow {
        name: "settings.list",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/SettingsListParams.json",
        result_schema: "https://xynolog.org/protocol/SettingsListResult.json",
    },
    ControlMethodRow {
        name: "settings.get",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/SettingsGetParams.json",
        result_schema: "https://xynolog.org/protocol/Setting.json",
    },
    ControlMethodRow {
        name: "settings.set",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/SettingsSetParams.json",
        result_schema: "https://xynolog.org/protocol/Setting.json",
    },
    ControlMethodRow {
        name: "settings.unset",
        exclusive: true,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/SettingsUnsetParams.json",
        result_schema: "https://xynolog.org/protocol/Setting.json",
    },
    ControlMethodRow {
        name: "settings.path",
        exclusive: true,
        sends: &[],
        params_schema: "https://xynolog.org/protocol/SettingsPathParams.json",
        result_schema: "https://xynolog.org/protocol/SettingsPathResult.json",
    },
    ControlMethodRow {
        name: "service.host",
        exclusive: false,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/ServiceHostParams.json",
        result_schema: "https://xynolog.org/protocol/ServiceHostResult.json",
    },
    ControlMethodRow {
        name: "service.run",
        exclusive: true,
        sends: &[
            "notifications/progress",
            "notifications/serviceStarted",
            "notifications/serviceOutput",
        ],
        params_schema: "https://xynolog.org/protocol/ServiceRunParams.json",
        result_schema: "https://xynolog.org/protocol/ServiceRunResult.json",
    },
    ControlMethodRow {
        name: "service.signal",
        exclusive: false,
        sends: &["notifications/progress"],
        params_schema: "https://xynolog.org/protocol/ServiceSignalParams.json",
        result_schema: "https://xynolog.org/protocol/ServiceSignalResult.json",
    },
];

pub const CONTROL_NOTIFICATIONS: &[ControlNotificationRow] = &[
    ControlNotificationRow {
        name: "notifications/progress",
        from: ControlSender::Launcher,
        params_schema: "https://xynolog.org/protocol/Progress.json",
    },
    ControlNotificationRow {
        name: "notifications/userAction",
        from: ControlSender::Launcher,
        params_schema: "https://xynolog.org/protocol/UserAction.json",
    },
    ControlNotificationRow {
        name: "notifications/log",
        from: ControlSender::Launcher,
        params_schema: "https://xynolog.org/protocol/LogRecord.json",
    },
    ControlNotificationRow {
        name: "notifications/serviceStarted",
        from: ControlSender::Launcher,
        params_schema: "https://xynolog.org/protocol/ServiceStarted.json",
    },
    ControlNotificationRow {
        name: "notifications/serviceOutput",
        from: ControlSender::Launcher,
        params_schema: "https://xynolog.org/protocol/ServiceOutput.json",
    },
    ControlNotificationRow {
        name: "notifications/cancelled",
        from: ControlSender::Client,
        params_schema: "https://xynolog.org/protocol/Cancelled.json",
    },
];

/// The `$id` of the schema a failed request's error data is read against.
pub const CONTROL_ERROR_DATA_SCHEMA: &str = "https://xynolog.org/protocol/ErrorData.json";
