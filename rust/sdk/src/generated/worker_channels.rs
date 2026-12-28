// Generated from protocol/specs/src/client/surface.json and bus/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/worker_channels/rust.ml)
/// The channels a stream names for client/surface.json's jobClaimChannels: the replies of job:register-workers, job:claim, job:settle and job:status-requested, then job:announce.
pub const JOB_CLAIM_CHANNELS: [&str; 9] = [
    "job:register-workers-ok",
    "job:register-workers-failed",
    "job:claimed",
    "job:claim-failed",
    "job:settle-ok",
    "job:settle-failed",
    "job:status-result",
    "job:status-failed",
    "job:announce",
];
/// The channels a stream names for client/surface.json's jobCommitChannels: the replies of mark:commit.
pub const JOB_COMMIT_CHANNELS: [&str; 2] = ["mark:commit-ok", "mark:commit-failed"];
