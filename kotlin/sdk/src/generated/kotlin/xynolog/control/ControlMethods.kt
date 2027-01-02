// Generated from protocol/specs/src/control/methods.json; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/control.ml)

package xynolog.control

import xynolog.Generated
import xynolog.types.AboutParams
import xynolog.types.AboutResult
import xynolog.types.AuthLoginParams
import xynolog.types.AuthLoginResult
import xynolog.types.AuthLogoutParams
import xynolog.types.AuthLogoutResult
import xynolog.types.Cancelled
import xynolog.types.ControlSender
import xynolog.types.IdentityUseraddParams
import xynolog.types.IdentityUseraddResult
import xynolog.types.IdentityUsersListParams
import xynolog.types.IdentityUsersListResult
import xynolog.types.IdentityWorkersGrantParams
import xynolog.types.IdentityWorkersGrantResult
import xynolog.types.IdentityWorkersListParams
import xynolog.types.IdentityWorkersListResult
import xynolog.types.IdentityWorkersRevokeParams
import xynolog.types.LogRecord
import xynolog.types.LogsFollowParams
import xynolog.types.LogsFollowResult
import xynolog.types.MachineWorker
import xynolog.types.Progress
import xynolog.types.RootsForgetParams
import xynolog.types.RootsForgetResult
import xynolog.types.RootsInitParams
import xynolog.types.RootsInitResult
import xynolog.types.RootsListParams
import xynolog.types.RootsListResult
import xynolog.types.RuntimeStartParams
import xynolog.types.RuntimeStartResult
import xynolog.types.RuntimesStatusParams
import xynolog.types.RuntimesStatusResult
import xynolog.types.ServiceHostParams
import xynolog.types.ServiceHostResult
import xynolog.types.ServiceOutput
import xynolog.types.ServiceRunParams
import xynolog.types.ServiceRunResult
import xynolog.types.ServiceSignalParams
import xynolog.types.ServiceSignalResult
import xynolog.types.ServiceStarted
import xynolog.types.Setting
import xynolog.types.SettingsGetParams
import xynolog.types.SettingsListParams
import xynolog.types.SettingsListResult
import xynolog.types.SettingsPathParams
import xynolog.types.SettingsPathResult
import xynolog.types.SettingsSetParams
import xynolog.types.SettingsUnsetParams
import xynolog.types.StackStartParams
import xynolog.types.StackStartResult
import xynolog.types.StackStopParams
import xynolog.types.StackStopResult
import xynolog.types.StatusSnapshotParams
import xynolog.types.StatusSnapshotResult
import xynolog.types.UserAction
import xynolog.types.WorkersAddParams
import xynolog.types.WorkersGiveParams
import xynolog.types.WorkersListParams
import xynolog.types.WorkersListResult
import xynolog.types.WorkersRemoveParams
import xynolog.types.WorkersWithdrawParams

/** The launcher's control API: each of its notifications, and each of its methods, with the serializers of what each carries. A request that fails carries a `ErrorData` as its error's data, and every request's params state its `ApiVersion`. */
@Generated
public object ControlMethods {
    /**
     * A line of what a request is doing.
     */
    @Generated
    @JvmField
    public val NOTIFICATIONS_PROGRESS: ControlNotification<Progress> =
        ControlNotification(
            "notifications/progress",
            ControlSender.Launcher,
            Progress.serializer(),
            "https://xynolog.org/protocol/Progress.json",
        )

    /**
     * A sign-in waits for a person to enter a code.
     */
    @Generated
    @JvmField
    public val NOTIFICATIONS_USERACTION: ControlNotification<UserAction> =
        ControlNotification(
            "notifications/userAction",
            ControlSender.Launcher,
            UserAction.serializer(),
            "https://xynolog.org/protocol/UserAction.json",
        )

    /**
     * A line a followed service wrote.
     */
    @Generated
    @JvmField
    public val NOTIFICATIONS_LOG: ControlNotification<LogRecord> =
        ControlNotification(
            "notifications/log",
            ControlSender.Launcher,
            LogRecord.serializer(),
            "https://xynolog.org/protocol/LogRecord.json",
        )

    /**
     * A run's instance is running.
     */
    @Generated
    @JvmField
    public val NOTIFICATIONS_SERVICESTARTED: ControlNotification<ServiceStarted> =
        ControlNotification(
            "notifications/serviceStarted",
            ControlSender.Launcher,
            ServiceStarted.serializer(),
            "https://xynolog.org/protocol/ServiceStarted.json",
        )

    /**
     * A line a run's instance wrote.
     */
    @Generated
    @JvmField
    public val NOTIFICATIONS_SERVICEOUTPUT: ControlNotification<ServiceOutput> =
        ControlNotification(
            "notifications/serviceOutput",
            ControlSender.Launcher,
            ServiceOutput.serializer(),
            "https://xynolog.org/protocol/ServiceOutput.json",
        )

    /**
     * The client gives up on a request.
     */
    @Generated
    @JvmField
    public val NOTIFICATIONS_CANCELLED: ControlNotification<Cancelled> =
        ControlNotification(
            "notifications/cancelled",
            ControlSender.Client,
            Cancelled.serializer(),
            "https://xynolog.org/protocol/Cancelled.json",
        )

    /**
     * What the launcher is: its version and the API versions it speaks. It reads none of the machine's state.
     */
    @Generated
    @JvmField
    public val LAUNCHER_ABOUT: ControlMethod<AboutParams, AboutResult> =
        ControlMethod(
            name = "launcher.about",
            params = AboutParams.serializer(),
            result = AboutResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/AboutParams.json",
            resultSchema = "https://xynolog.org/protocol/AboutResult.json",
            exclusive = false,
            sends = emptyList(),
        )

    /**
     * Each container runtime the launcher drives: whether this machine has it, and whether it answers, every one asked at once and each within 10 seconds; and the machine's choice. A start asks its runtime the same way before it reads a secret.
     */
    @Generated
    @JvmField
    public val RUNTIMES_STATUS: ControlMethod<RuntimesStatusParams, RuntimesStatusResult> =
        ControlMethod(
            name = "runtimes.status",
            params = RuntimesStatusParams.serializer(),
            result = RuntimesStatusResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/RuntimesStatusParams.json",
            resultSchema = "https://xynolog.org/protocol/RuntimesStatusResult.json",
            exclusive = false,
            sends = emptyList(),
        )

    /**
     * Start a container runtime this machine has, and answer once it answers, or fail after 120 seconds: xynolog runtime start. A runtime the launcher cannot start (another vendor's docker, a daemon the system's service manager runs) is refused with control.runtime-not-startable, and its message says how.
     */
    @Generated
    @JvmField
    public val RUNTIME_START: ControlMethod<RuntimeStartParams, RuntimeStartResult> =
        ControlMethod(
            name = "runtime.start",
            params = RuntimeStartParams.serializer(),
            result = RuntimeStartResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/RuntimeStartParams.json",
            resultSchema = "https://xynolog.org/protocol/RuntimeStartResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Every knowledge base this machine knows: xynolog roots.
     */
    @Generated
    @JvmField
    public val ROOTS_LIST: ControlMethod<RootsListParams, RootsListResult> =
        ControlMethod(
            name = "roots.list",
            params = RootsListParams.serializer(),
            result = RootsListResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/RootsListParams.json",
            resultSchema = "https://xynolog.org/protocol/RootsListResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Create and register a new local knowledge base: xynolog init.
     */
    @Generated
    @JvmField
    public val ROOTS_INIT: ControlMethod<RootsInitParams, RootsInitResult> =
        ControlMethod(
            name = "roots.init",
            params = RootsInitParams.serializer(),
            result = RootsInitResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/RootsInitParams.json",
            resultSchema = "https://xynolog.org/protocol/RootsInitResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Remove one registry row, and no file: xynolog forget.
     */
    @Generated
    @JvmField
    public val ROOTS_FORGET: ControlMethod<RootsForgetParams, RootsForgetResult> =
        ControlMethod(
            name = "roots.forget",
            params = RootsForgetParams.serializer(),
            result = RootsForgetResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/RootsForgetParams.json",
            resultSchema = "https://xynolog.org/protocol/RootsForgetResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Each knowledge base's stack, and the services they share: xynolog status. A service under a runtime that does not answer reads unknown, and is not inspected.
     */
    @Generated
    @JvmField
    public val STATUS_SNAPSHOT: ControlMethod<StatusSnapshotParams, StatusSnapshotResult> =
        ControlMethod(
            name = "status.snapshot",
            params = StatusSnapshotParams.serializer(),
            result = StatusSnapshotResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/StatusSnapshotParams.json",
            resultSchema = "https://xynolog.org/protocol/StatusSnapshotResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Start a stack, or some of its services: xynolog start. Before it reads a secret, it asks its runtime as runtimes.status does, and refuses with control.runtime-not-running or control.runtime-not-answering when the runtime does not answer, and with control.image-missing when an image the stack's documents name as built on this machine is not here.
     */
    @Generated
    @JvmField
    public val STACK_START: ControlMethod<StackStartParams, StackStartResult> =
        ControlMethod(
            name = "stack.start",
            params = StackStartParams.serializer(),
            result = StackStartResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/StackStartParams.json",
            resultSchema = "https://xynolog.org/protocol/StackStartResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Stop a stack, or some of its services: xynolog stop.
     */
    @Generated
    @JvmField
    public val STACK_STOP: ControlMethod<StackStopParams, StackStopResult> =
        ControlMethod(
            name = "stack.stop",
            params = StackStopParams.serializer(),
            result = StackStopResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/StackStopParams.json",
            resultSchema = "https://xynolog.org/protocol/StackStopResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Sign in at the issuer a stack's knowledge base trusts, by the device grant, and keep the session in the launcher's store: xynolog login. Exclusive until it has sent the device code; the wait for the person is not.
     */
    @Generated
    @JvmField
    public val AUTH_LOGIN: ControlMethod<AuthLoginParams, AuthLoginResult> =
        ControlMethod(
            name = "auth.login",
            params = AuthLoginParams.serializer(),
            result = AuthLoginResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/AuthLoginParams.json",
            resultSchema = "https://xynolog.org/protocol/AuthLoginResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS, NOTIFICATIONS_USERACTION),
        )

    /**
     * End the launcher's session for a stack: xynolog logout.
     */
    @Generated
    @JvmField
    public val AUTH_LOGOUT: ControlMethod<AuthLogoutParams, AuthLogoutResult> =
        ControlMethod(
            name = "auth.logout",
            params = AuthLogoutParams.serializer(),
            result = AuthLogoutResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/AuthLogoutParams.json",
            resultSchema = "https://xynolog.org/protocol/AuthLogoutResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Create an account in a local knowledge base's launcher-managed Keycloak realm: xynolog useradd. A supplied password is secret request data and is never narrated or persisted; a generated password is returned once in the result.
     */
    @Generated
    @JvmField
    public val IDENTITY_USERADD: ControlMethod<IdentityUseraddParams, IdentityUseraddResult> =
        ControlMethod(
            name = "identity.useradd",
            params = IdentityUseraddParams.serializer(),
            result = IdentityUseraddResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/IdentityUseraddParams.json",
            resultSchema = "https://xynolog.org/protocol/IdentityUseraddResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * List accounts in one local knowledge base's launcher-managed Keycloak realm. Passwords and tokens are never returned.
     */
    @Generated
    @JvmField
    public val IDENTITY_USERS_LIST: ControlMethod<IdentityUsersListParams, IdentityUsersListResult> =
        ControlMethod(
            name = "identity.users.list",
            params = IdentityUsersListParams.serializer(),
            result = IdentityUsersListResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/IdentityUsersListParams.json",
            resultSchema = "https://xynolog.org/protocol/IdentityUsersListResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * List the workers other people run that one local knowledge base's launcher-managed Keycloak realm lets in: xynolog identity workers. A worker is not listed as a person, and no key is returned.
     */
    @Generated
    @JvmField
    public val IDENTITY_WORKERS_LIST: ControlMethod<IdentityWorkersListParams, IdentityWorkersListResult> =
        ControlMethod(
            name = "identity.workers.list",
            params = IdentityWorkersListParams.serializer(),
            result = IdentityWorkersListResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/IdentityWorkersListParams.json",
            resultSchema = "https://xynolog.org/protocol/IdentityWorkersListResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Let in a worker somebody else runs, by the public half of its key: xynolog identity grant. Granting a name again gives its account the key stated.
     */
    @Generated
    @JvmField
    public val IDENTITY_WORKERS_GRANT: ControlMethod<IdentityWorkersGrantParams, IdentityWorkersGrantResult> =
        ControlMethod(
            name = "identity.workers.grant",
            params = IdentityWorkersGrantParams.serializer(),
            result = IdentityWorkersGrantResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/IdentityWorkersGrantParams.json",
            resultSchema = "https://xynolog.org/protocol/IdentityWorkersGrantResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Take a worker somebody else runs out of the realm, account and all, and answer those that remain: xynolog identity revoke.
     */
    @Generated
    @JvmField
    public val IDENTITY_WORKERS_REVOKE: ControlMethod<IdentityWorkersRevokeParams, IdentityWorkersListResult> =
        ControlMethod(
            name = "identity.workers.revoke",
            params = IdentityWorkersRevokeParams.serializer(),
            result = IdentityWorkersListResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json",
            resultSchema = "https://xynolog.org/protocol/IdentityWorkersListResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * The workers this machine can run, whoever defines each, with the knowledge bases each is switched on for: xynolog worker list.
     */
    @Generated
    @JvmField
    public val WORKERS_LIST: ControlMethod<WorkersListParams, WorkersListResult> =
        ControlMethod(
            name = "workers.list",
            params = WorkersListParams.serializer(),
            result = WorkersListResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/WorkersListParams.json",
            resultSchema = "https://xynolog.org/protocol/WorkersListResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Add a worker this machine provides, with a key of its own and the models it is given: xynolog worker add. It does not run yet, and is off at every knowledge base that has started before: xynolog worker kb add switches it on.
     */
    @Generated
    @JvmField
    public val WORKERS_ADD: ControlMethod<WorkersAddParams, MachineWorker> =
        ControlMethod(
            name = "workers.add",
            params = WorkersAddParams.serializer(),
            result = MachineWorker.serializer(),
            paramsSchema = "https://xynolog.org/protocol/WorkersAddParams.json",
            resultSchema = "https://xynolog.org/protocol/MachineWorker.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Remove a worker this machine provides, and answer those that remain: xynolog worker remove. It is stopped, gives back what it holds wherever a stack runs, its accounts here are locked, and its key is destroyed. What it did stays in each record under its name.
     */
    @Generated
    @JvmField
    public val WORKERS_REMOVE: ControlMethod<WorkersRemoveParams, WorkersListResult> =
        ControlMethod(
            name = "workers.remove",
            params = WorkersRemoveParams.serializer(),
            result = WorkersListResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/WorkersRemoveParams.json",
            resultSchema = "https://xynolog.org/protocol/WorkersListResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Switch a worker on for one local knowledge base: xynolog worker kb add. Where that stack runs, the worker has its account and works there when this is answered; where it does not, from its next start.
     */
    @Generated
    @JvmField
    public val WORKERS_GIVE: ControlMethod<WorkersGiveParams, MachineWorker> =
        ControlMethod(
            name = "workers.give",
            params = WorkersGiveParams.serializer(),
            result = MachineWorker.serializer(),
            paramsSchema = "https://xynolog.org/protocol/WorkersGiveParams.json",
            resultSchema = "https://xynolog.org/protocol/MachineWorker.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Switch a worker off for one local knowledge base: xynolog worker kb remove. It gives back what it holds there and its account there is locked, at once where that stack runs, and otherwise when it next starts. At an issuer somebody else runs, its account is theirs to lock, and a warning in the progress says so. Switched on again, it is the same worker in the record.
     */
    @Generated
    @JvmField
    public val WORKERS_WITHDRAW: ControlMethod<WorkersWithdrawParams, MachineWorker> =
        ControlMethod(
            name = "workers.withdraw",
            params = WorkersWithdrawParams.serializer(),
            result = MachineWorker.serializer(),
            paramsSchema = "https://xynolog.org/protocol/WorkersWithdrawParams.json",
            resultSchema = "https://xynolog.org/protocol/MachineWorker.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Follow a stack's service logs until the client cancels or every source ends: xynolog logs. Exclusive while it finds the containers; the follow is not.
     */
    @Generated
    @JvmField
    public val LOGS_FOLLOW: ControlMethod<LogsFollowParams, LogsFollowResult> =
        ControlMethod(
            name = "logs.follow",
            params = LogsFollowParams.serializer(),
            result = LogsFollowResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/LogsFollowParams.json",
            resultSchema = "https://xynolog.org/protocol/LogsFollowResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS, NOTIFICATIONS_LOG),
        )

    /**
     * Every setting the launcher keeps: xynolog settings.
     */
    @Generated
    @JvmField
    public val SETTINGS_LIST: ControlMethod<SettingsListParams, SettingsListResult> =
        ControlMethod(
            name = "settings.list",
            params = SettingsListParams.serializer(),
            result = SettingsListResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/SettingsListParams.json",
            resultSchema = "https://xynolog.org/protocol/SettingsListResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * One setting: xynolog settings <name>.
     */
    @Generated
    @JvmField
    public val SETTINGS_GET: ControlMethod<SettingsGetParams, Setting> =
        ControlMethod(
            name = "settings.get",
            params = SettingsGetParams.serializer(),
            result = Setting.serializer(),
            paramsSchema = "https://xynolog.org/protocol/SettingsGetParams.json",
            resultSchema = "https://xynolog.org/protocol/Setting.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Set a setting, checked as a start would check it: xynolog settings <name> <value>.
     */
    @Generated
    @JvmField
    public val SETTINGS_SET: ControlMethod<SettingsSetParams, Setting> =
        ControlMethod(
            name = "settings.set",
            params = SettingsSetParams.serializer(),
            result = Setting.serializer(),
            paramsSchema = "https://xynolog.org/protocol/SettingsSetParams.json",
            resultSchema = "https://xynolog.org/protocol/Setting.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Return a setting to its default: xynolog settings <name> --unset.
     */
    @Generated
    @JvmField
    public val SETTINGS_UNSET: ControlMethod<SettingsUnsetParams, Setting> =
        ControlMethod(
            name = "settings.unset",
            params = SettingsUnsetParams.serializer(),
            result = Setting.serializer(),
            paramsSchema = "https://xynolog.org/protocol/SettingsUnsetParams.json",
            resultSchema = "https://xynolog.org/protocol/Setting.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Where a machine document is: xynolog settings <document> --path.
     */
    @Generated
    @JvmField
    public val SETTINGS_PATH: ControlMethod<SettingsPathParams, SettingsPathResult> =
        ControlMethod(
            name = "settings.path",
            params = SettingsPathParams.serializer(),
            result = SettingsPathResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/SettingsPathParams.json",
            resultSchema = "https://xynolog.org/protocol/SettingsPathResult.json",
            exclusive = true,
            sends = emptyList(),
        )

    /**
     * Where this machine and a run's instance meet under a runtime: the host address an instance's ports are published on and its dials of this machine go to. A caller asks it before it writes an instance's document.
     */
    @Generated
    @JvmField
    public val SERVICE_HOST: ControlMethod<ServiceHostParams, ServiceHostResult> =
        ControlMethod(
            name = "service.host",
            params = ServiceHostParams.serializer(),
            result = ServiceHostResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/ServiceHostParams.json",
            resultSchema = "https://xynolog.org/protocol/ServiceHostResult.json",
            exclusive = false,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Run one instance of a knowledge base's own service once, from the image its stack documents name, unsupervised, on the caller's document, arguments, environment and mounts, and answer when it exits: xynolog run. Exclusive until its container runs; the wait for its exit is not.
     */
    @Generated
    @JvmField
    public val SERVICE_RUN: ControlMethod<ServiceRunParams, ServiceRunResult> =
        ControlMethod(
            name = "service.run",
            params = ServiceRunParams.serializer(),
            result = ServiceRunResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/ServiceRunParams.json",
            resultSchema = "https://xynolog.org/protocol/ServiceRunResult.json",
            exclusive = true,
            sends = listOf(NOTIFICATIONS_PROGRESS, NOTIFICATIONS_SERVICESTARTED, NOTIFICATIONS_SERVICEOUTPUT),
        )

    /**
     * Send a run's instance SIGTERM, then SIGKILL if it outlives 30 seconds, or SIGKILL at once: xynolog signal.
     */
    @Generated
    @JvmField
    public val SERVICE_SIGNAL: ControlMethod<ServiceSignalParams, ServiceSignalResult> =
        ControlMethod(
            name = "service.signal",
            params = ServiceSignalParams.serializer(),
            result = ServiceSignalResult.serializer(),
            paramsSchema = "https://xynolog.org/protocol/ServiceSignalParams.json",
            resultSchema = "https://xynolog.org/protocol/ServiceSignalResult.json",
            exclusive = false,
            sends = listOf(NOTIFICATIONS_PROGRESS),
        )

    /**
     * Every notification, by its name: for code that is given a name and not a constant.
     */
    @Generated
    @JvmField
    public val NOTIFICATIONS: Map<String, ControlNotification<*>> =
        mapOf(
            "notifications/progress" to NOTIFICATIONS_PROGRESS,
            "notifications/userAction" to NOTIFICATIONS_USERACTION,
            "notifications/log" to NOTIFICATIONS_LOG,
            "notifications/serviceStarted" to NOTIFICATIONS_SERVICESTARTED,
            "notifications/serviceOutput" to NOTIFICATIONS_SERVICEOUTPUT,
            "notifications/cancelled" to NOTIFICATIONS_CANCELLED,
        )

    /**
     * Every method, by its name: for code that is given a name and not a constant.
     */
    @Generated
    @JvmField
    public val METHODS: Map<String, ControlMethod<*, *>> =
        mapOf(
            "launcher.about" to LAUNCHER_ABOUT,
            "runtimes.status" to RUNTIMES_STATUS,
            "runtime.start" to RUNTIME_START,
            "roots.list" to ROOTS_LIST,
            "roots.init" to ROOTS_INIT,
            "roots.forget" to ROOTS_FORGET,
            "status.snapshot" to STATUS_SNAPSHOT,
            "stack.start" to STACK_START,
            "stack.stop" to STACK_STOP,
            "auth.login" to AUTH_LOGIN,
            "auth.logout" to AUTH_LOGOUT,
            "identity.useradd" to IDENTITY_USERADD,
            "identity.users.list" to IDENTITY_USERS_LIST,
            "identity.workers.list" to IDENTITY_WORKERS_LIST,
            "identity.workers.grant" to IDENTITY_WORKERS_GRANT,
            "identity.workers.revoke" to IDENTITY_WORKERS_REVOKE,
            "workers.list" to WORKERS_LIST,
            "workers.add" to WORKERS_ADD,
            "workers.remove" to WORKERS_REMOVE,
            "workers.give" to WORKERS_GIVE,
            "workers.withdraw" to WORKERS_WITHDRAW,
            "logs.follow" to LOGS_FOLLOW,
            "settings.list" to SETTINGS_LIST,
            "settings.get" to SETTINGS_GET,
            "settings.set" to SETTINGS_SET,
            "settings.unset" to SETTINGS_UNSET,
            "settings.path" to SETTINGS_PATH,
            "service.host" to SERVICE_HOST,
            "service.run" to SERVICE_RUN,
            "service.signal" to SERVICE_SIGNAL,
        )

    /** The `$id` of the schema a failed request's error data is read against. */
    public const val ERROR_DATA_SCHEMA: String = "https://xynolog.org/protocol/ErrorData.json"
}
