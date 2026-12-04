// Code generated from protocol/specs/src/control/methods.json and the schemas it names — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/go_types/control.ml)

package control

import "github.com/xynolog/sdk/go/api"

var (
	// LauncherAbout: What the launcher is: its version, the API versions it
	// speaks, the runtimes it detects. It reads none of the machine's state.
	LauncherAbout = Method[api.AboutParams, api.AboutResult]{MethodRow: MethodRow{Name: "launcher.about", Exclusive: false, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/AboutParams.json", ResultSchema: "https://xynolog.org/protocol/AboutResult.json"}}

	// RootsList: Every knowledge base this machine knows: xynolog roots.
	RootsList = Method[api.RootsListParams, api.RootsListResult]{MethodRow: MethodRow{Name: "roots.list", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/RootsListParams.json", ResultSchema: "https://xynolog.org/protocol/RootsListResult.json"}}

	// RootsInit: Create and register a new local knowledge base: xynolog init.
	RootsInit = Method[api.RootsInitParams, api.RootsInitResult]{MethodRow: MethodRow{Name: "roots.init", Exclusive: true, Sends: []string{"notifications/progress"}, ParamsSchema: "https://xynolog.org/protocol/RootsInitParams.json", ResultSchema: "https://xynolog.org/protocol/RootsInitResult.json"}}

	// RootsForget: Remove one registry row, and no file: xynolog forget.
	RootsForget = Method[api.RootsForgetParams, api.RootsForgetResult]{MethodRow: MethodRow{Name: "roots.forget", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/RootsForgetParams.json", ResultSchema: "https://xynolog.org/protocol/RootsForgetResult.json"}}

	// StatusSnapshot: Each knowledge base's stack, and the services they share:
	// xynolog status.
	StatusSnapshot = Method[api.StatusSnapshotParams, api.StatusSnapshotResult]{MethodRow: MethodRow{Name: "status.snapshot", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/StatusSnapshotParams.json", ResultSchema: "https://xynolog.org/protocol/StatusSnapshotResult.json"}}

	// StackStart: Start a stack, or some of its services: xynolog start.
	StackStart = Method[api.StackStartParams, api.StackStartResult]{MethodRow: MethodRow{Name: "stack.start", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/StackStartParams.json", ResultSchema: "https://xynolog.org/protocol/StackStartResult.json"}}

	// StackStop: Stop a stack, or some of its services: xynolog stop.
	StackStop = Method[api.StackStopParams, api.StackStopResult]{MethodRow: MethodRow{Name: "stack.stop", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/StackStopParams.json", ResultSchema: "https://xynolog.org/protocol/StackStopResult.json"}}

	// AuthLogin: Sign in at the issuer a stack's knowledge base trusts, by the
	// device grant, and keep the session in the launcher's store: xynolog login.
	// Exclusive while it finds the stack; the wait for the person is not.
	AuthLogin = Method[api.AuthLoginParams, api.AuthLoginResult]{MethodRow: MethodRow{Name: "auth.login", Exclusive: true, Sends: []string{"notifications/userAction"}, ParamsSchema: "https://xynolog.org/protocol/AuthLoginParams.json", ResultSchema: "https://xynolog.org/protocol/AuthLoginResult.json"}}

	// AuthLogout: End the launcher's session for a stack: xynolog logout.
	AuthLogout = Method[api.AuthLogoutParams, api.AuthLogoutResult]{MethodRow: MethodRow{Name: "auth.logout", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/AuthLogoutParams.json", ResultSchema: "https://xynolog.org/protocol/AuthLogoutResult.json"}}

	// IdentityUseradd: Create an account in a local knowledge base's
	// launcher-managed Keycloak realm: xynolog useradd. A supplied password is
	// secret request data and is never narrated or persisted; a generated
	// password is returned once in the result.
	IdentityUseradd = Method[api.IdentityUseraddParams, api.IdentityUseraddResult]{MethodRow: MethodRow{Name: "identity.useradd", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/IdentityUseraddParams.json", ResultSchema: "https://xynolog.org/protocol/IdentityUseraddResult.json"}}

	// IdentityUsersList: List accounts in one local knowledge base's
	// launcher-managed Keycloak realm. Passwords and tokens are never returned.
	IdentityUsersList = Method[api.IdentityUsersListParams, api.IdentityUsersListResult]{MethodRow: MethodRow{Name: "identity.users.list", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/IdentityUsersListParams.json", ResultSchema: "https://xynolog.org/protocol/IdentityUsersListResult.json"}}

	// LogsFollow: Follow a stack's service logs until the client cancels or
	// every source ends: xynolog logs. Exclusive while it finds the containers;
	// the follow is not.
	LogsFollow = Method[api.LogsFollowParams, api.LogsFollowResult]{MethodRow: MethodRow{Name: "logs.follow", Exclusive: true, Sends: []string{"notifications/log"}, ParamsSchema: "https://xynolog.org/protocol/LogsFollowParams.json", ResultSchema: "https://xynolog.org/protocol/LogsFollowResult.json"}}

	// SettingsList: Every setting the launcher keeps: xynolog settings.
	SettingsList = Method[api.SettingsListParams, api.SettingsListResult]{MethodRow: MethodRow{Name: "settings.list", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/SettingsListParams.json", ResultSchema: "https://xynolog.org/protocol/SettingsListResult.json"}}

	// SettingsGet: One setting: xynolog settings <name>.
	SettingsGet = Method[api.SettingsGetParams, api.Setting]{MethodRow: MethodRow{Name: "settings.get", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/SettingsGetParams.json", ResultSchema: "https://xynolog.org/protocol/Setting.json"}}

	// SettingsSet: Set a setting, checked as a start would check it: xynolog
	// settings <name> <value>.
	SettingsSet = Method[api.SettingsSetParams, api.Setting]{MethodRow: MethodRow{Name: "settings.set", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/SettingsSetParams.json", ResultSchema: "https://xynolog.org/protocol/Setting.json"}}

	// SettingsUnset: Return a setting to its default: xynolog settings <name>
	// --unset.
	SettingsUnset = Method[api.SettingsUnsetParams, api.Setting]{MethodRow: MethodRow{Name: "settings.unset", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/SettingsUnsetParams.json", ResultSchema: "https://xynolog.org/protocol/Setting.json"}}

	// SettingsPath: Where a machine document is: xynolog settings <document>
	// --path.
	SettingsPath = Method[api.SettingsPathParams, api.SettingsPathResult]{MethodRow: MethodRow{Name: "settings.path", Exclusive: true, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/SettingsPathParams.json", ResultSchema: "https://xynolog.org/protocol/SettingsPathResult.json"}}

	// ServiceHost: Where this machine and a run's instance meet under a runtime:
	// the host address an instance's ports are published on and its dials of
	// this machine go to. A caller asks it before it writes an instance's
	// document.
	ServiceHost = Method[api.ServiceHostParams, api.ServiceHostResult]{MethodRow: MethodRow{Name: "service.host", Exclusive: false, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/ServiceHostParams.json", ResultSchema: "https://xynolog.org/protocol/ServiceHostResult.json"}}

	// ServiceRun: Run one instance of a knowledge base's own service once, from
	// the image its stack documents name, unsupervised, on the caller's
	// document, arguments, environment and mounts, and answer when it exits:
	// xynolog run. Exclusive until its container runs; the wait for its exit is
	// not.
	ServiceRun = Method[api.ServiceRunParams, api.ServiceRunResult]{MethodRow: MethodRow{Name: "service.run", Exclusive: true, Sends: []string{"notifications/serviceStarted", "notifications/serviceOutput"}, ParamsSchema: "https://xynolog.org/protocol/ServiceRunParams.json", ResultSchema: "https://xynolog.org/protocol/ServiceRunResult.json"}}

	// ServiceSignal: Send a run's instance SIGTERM, then SIGKILL if it outlives
	// 15 seconds, or SIGKILL at once: xynolog signal.
	ServiceSignal = Method[api.ServiceSignalParams, api.ServiceSignalResult]{MethodRow: MethodRow{Name: "service.signal", Exclusive: false, Sends: []string{}, ParamsSchema: "https://xynolog.org/protocol/ServiceSignalParams.json", ResultSchema: "https://xynolog.org/protocol/ServiceSignalResult.json"}}
)

var (
	// NotificationsProgress: A line of what a request is doing.
	NotificationsProgress = Notification[api.Progress]{NotificationRow: NotificationRow{Name: "notifications/progress", From: api.ControlSenderLauncher, ParamsSchema: "https://xynolog.org/protocol/Progress.json"}}

	// NotificationsUserAction: A sign-in waits for a person to enter a code.
	NotificationsUserAction = Notification[api.UserAction]{NotificationRow: NotificationRow{Name: "notifications/userAction", From: api.ControlSenderLauncher, ParamsSchema: "https://xynolog.org/protocol/UserAction.json"}}

	// NotificationsLog: A line a followed service wrote.
	NotificationsLog = Notification[api.LogRecord]{NotificationRow: NotificationRow{Name: "notifications/log", From: api.ControlSenderLauncher, ParamsSchema: "https://xynolog.org/protocol/LogRecord.json"}}

	// NotificationsServiceStarted: A run's instance is running.
	NotificationsServiceStarted = Notification[api.ServiceStarted]{NotificationRow: NotificationRow{Name: "notifications/serviceStarted", From: api.ControlSenderLauncher, ParamsSchema: "https://xynolog.org/protocol/ServiceStarted.json"}}

	// NotificationsServiceOutput: A line a run's instance wrote.
	NotificationsServiceOutput = Notification[api.ServiceOutput]{NotificationRow: NotificationRow{Name: "notifications/serviceOutput", From: api.ControlSenderLauncher, ParamsSchema: "https://xynolog.org/protocol/ServiceOutput.json"}}

	// NotificationsCancelled: The client gives up on a request.
	NotificationsCancelled = Notification[api.Cancelled]{NotificationRow: NotificationRow{Name: "notifications/cancelled", From: api.ControlSenderClient, ParamsSchema: "https://xynolog.org/protocol/Cancelled.json"}}
)

// ErrorDataSchema: the $id of the schema a failed request's error data is
// read against.
const ErrorDataSchema = "https://xynolog.org/protocol/ErrorData.json"

// Methods: every method's row, in the table's order.
var Methods = []MethodRow{
	LauncherAbout.MethodRow,
	RootsList.MethodRow,
	RootsInit.MethodRow,
	RootsForget.MethodRow,
	StatusSnapshot.MethodRow,
	StackStart.MethodRow,
	StackStop.MethodRow,
	AuthLogin.MethodRow,
	AuthLogout.MethodRow,
	IdentityUseradd.MethodRow,
	IdentityUsersList.MethodRow,
	LogsFollow.MethodRow,
	SettingsList.MethodRow,
	SettingsGet.MethodRow,
	SettingsSet.MethodRow,
	SettingsUnset.MethodRow,
	SettingsPath.MethodRow,
	ServiceHost.MethodRow,
	ServiceRun.MethodRow,
	ServiceSignal.MethodRow,
}

// Notifications: every notification's row, in the table's order.
var Notifications = []NotificationRow{
	NotificationsProgress.NotificationRow,
	NotificationsUserAction.NotificationRow,
	NotificationsLog.NotificationRow,
	NotificationsServiceStarted.NotificationRow,
	NotificationsServiceOutput.NotificationRow,
	NotificationsCancelled.NotificationRow,
}
