//! What the SDK states of the control API: every method and notification of
//! it is a marker of what it carries.

use xynolog::control::{
    CONTROL_METHODS, ControlMethod, ControlNotification, LauncherAbout, NotificationsCancelled,
    RootsInit, control_method,
};
use xynolog::types::{AboutParams, ApiVersion, Cancelled, ControlSender, RootsInitResult};

fn carries<M: ControlMethod<Params = P, Result = R>, P, R>() {}
fn notifies<N: ControlNotification<Params = P>, P>() {}

#[test]
fn a_methods_marker_carries_its_params_and_result_types() {
    carries::<LauncherAbout, AboutParams, xynolog::types::AboutResult>();
    carries::<RootsInit, xynolog::types::RootsInitParams, RootsInitResult>();
    notifies::<NotificationsCancelled, Cancelled>();
    assert_eq!(RootsInit::SENDS, ["notifications/progress"]);
    assert_eq!(
        CONTROL_METHODS
            .iter()
            .find(|method| method.name == LauncherAbout::NAME)
            .map(|method| method.exclusive),
        Some(LauncherAbout::EXCLUSIVE)
    );
    assert_eq!(NotificationsCancelled::FROM, ControlSender::Client);
    assert_eq!(
        control_method("roots.init").map(|method| method.sends),
        Some(RootsInit::SENDS)
    );
    assert_eq!(control_method("roots.nothing"), None);
    let written = serde_json::to_value(AboutParams {
        api_version: ApiVersion::ControlXynologOrgV1alpha1,
    })
    .expect("params");
    assert_eq!(written["apiVersion"], "control.xynolog.org/v1alpha1");
}
