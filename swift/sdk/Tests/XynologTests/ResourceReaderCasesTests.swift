import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

// The readers of a resource's description, held to protocol/specs/src/resources/reader-cases.json,
// the table every SDK's readers run. Each resource is held to the table of what its schema
// requires before it is decoded: a refused case is refused there, for the fault it states.

/// The fault a refused case states.
private func statedFault(_ row: ProtocolData.ResourcesReaderCasesRefused) throws -> Fault {
  Fault(member: row.member, reason: try decoded(FrameRefusalReason.self, encoded(row.reason)))
}

@Test func everyReaderGivesWhatTheTableSaysAndEveryRefusedResourceHasItsStatedFault() throws {
  var one = 0
  var several = 0
  var none = 0
  var reasons: Set<FrameRefusalReason> = []
  for row in try ProtocolData.resourcesReaderCases(Checkout.tree).cases {
    switch row {
    case .refused(let row):
      let fault = try statedFault(row)
      reasons.insert(fault.reason)
      #expect(faultOf("ResourceDescriptor", row.resource) == fault, "\(row.why)")
    case .read(let row):
      #expect(faultOf("ResourceDescriptor", row.resource) == nil, "\(row.why)")
      let descriptor = try decoded(ResourceDescriptor.self, row.resource)
      switch descriptor.representations {
      case .representation: one += 1
      case .list(let listed): if listed.isEmpty { none += 1 } else { several += 1 }
      }
      #expect(
        try primaryRepresentation(descriptor).map(encoded) == row.primaryRepresentation,
        "\(row.why)")
      #expect(primaryMediaType(descriptor) == row.primaryMediaType, "\(row.why)")
      #expect(resourceEntityTypes(descriptor) == row.entityTypes, "\(row.why)")
    }
  }
  #expect(one > 0 && several > 0 && none > 0)
  #expect(reasons == [.lacks, .malformed])
}

@Test func aReplyWhoseResourceLacksAMemberIsRefusedForThatFaultInEverySDKsWords() async throws {
  // A member a resource lacks is one Swift's decoder cannot make a ResourceDescriptor without, so a
  // reply carrying it is refused as it is decoded, and named by the walk.
  for case .refused(let row) in try ProtocolData.resourcesReaderCases(Checkout.tree).cases {
    let fault = try statedFault(row)
    guard fault.reason == .lacks else { continue }
    let resource = row.resource
    let probe = ProbeTransport(channels: bridgedChannels)
    probe.handle { _, _ in
      ["response": .object(["resource": resource, "lastSequence": .number(1)])]
    }
    let said = Fault(member: "response.resource.\(fault.member)", reason: fault.reason).said
    do {
      _ = try await Bus(probe, timing: ClientTiming()).request(
        Operations.browseResourceRequested,
        BrowseResourceRequest(resourceId: ResourceId("res-refused")))
      Issue.record("\(row.why): the reply was read")
    } catch let error as TransportError {
      #expect(error.reason == .error)
      #expect(
        error.description
          == "a payload on browse:resource-result is not that channel's: \(said)")
    }
  }
}
