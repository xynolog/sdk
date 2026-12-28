// Generated from protocol/specs/src/client/surface.json and bus/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/worker_channels/swift.ml)
import Foundation

/// The channels a stream names for client/surface.json's jobClaimChannels: the replies of job:register-workers, job:claim, job:settle and job:status-requested, then job:announce.
public let jobClaimChannels: [String] = [
  "job:register-workers-ok",
  "job:register-workers-failed",
  "job:claimed",
  "job:claim-failed",
  "job:settle-ok",
  "job:settle-failed",
  "job:status-result",
  "job:status-failed",
  "job:announce",
]

/// The channels a stream names for client/surface.json's jobCommitChannels: the replies of mark:commit.
public let jobCommitChannels: [String] = [
  "mark:commit-ok",
  "mark:commit-failed",
]
