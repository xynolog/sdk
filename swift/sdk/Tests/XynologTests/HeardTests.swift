import Foundation
import Testing

@testable import Xynolog

/// What a typed read of the channel gives for each: a frame, a frame whose payload is not the
/// channel's, and a frame its transport refused.
private func carried(on channel: String) -> [Carried] {
  [
    .frame(
      ReceivedFrame(
        channel: channel,
        payload: ["resourceId": .string("res-1"), "annotationId": .string("ann-1")])),
    .frame(ReceivedFrame(channel: channel, payload: ["resourceId": .number(1998)])),
    .refused(
      FrameRefusal(
        channel: channel, member: "correlationId", reason: .malformed, payload: .object([:]))),
  ]
}

@Test func whatWasCarriedIsHeardAsATypedReadOfItsChannelGivesIt() throws {
  let channel = Channels.beckonFocus
  let read = try carried(on: channel.name).map { try heard(channel, $0) }
  guard read.count == 3, case .delivered(let frame) = read[0], case .refused(let unread) = read[1],
    case .refused(let refused) = read[2]
  else {
    Issue.record("heard \(read)")
    return
  }
  #expect(
    frame.payload
      == BeckonFocusEvent(
        annotationId: try AnnotationId("ann-1"), resourceId: try ResourceId("res-1")))
  #expect(
    unread
      == FrameRefusal(
        channel: channel.name, member: "payload.resourceId", reason: .malformed,
        payload: .object(["resourceId": .number(1998)])))
  #expect(
    refused
      == FrameRefusal(
        channel: channel.name, member: "correlationId", reason: .malformed, payload: .object([:])))
}

@Test func whatWasCarriedOnAnotherChannelIsNeverReadAsThisOnes() {
  for one in carried(on: Channels.beckonFocus.name) {
    do {
      _ = try heard(Channels.browseResourceFailed, one)
      Issue.record("heard \(one) as a frame of browse:resource-failed")
    } catch {
      #expect(error.reason == .error)
      #expect(error.description == "a frame on beckon:focus read as one on browse:resource-failed")
    }
  }
}
