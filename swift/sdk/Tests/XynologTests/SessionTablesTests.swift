import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

func jwt(_ claims: JSONValue) throws -> String {
  let encoder = JSONEncoder()
  encoder.outputFormatting = [.sortedKeys]
  return "e30." + base64URL(try encoder.encode(claims)) + ".c2ln"
}
@Test func tokensRunEverySharedCase() throws {
  let table = try ProtocolData.sessionCases(Checkout.tree)
  for row in table.tokenExpiry {
    #expect(tokenExpiry(row.token) == row.exp.map(Double.init), "\(row.why)")
  }
  for row in table.refreshSchedule {
    let token =
      if let token = row.token { token } else { try jwt(encoded(#require(row.claims))) }
    #expect(refreshDelay(token, now: Double(row.now)) == row.delay.map(Double.init), "\(row.why)")
  }
}
func number(_ value: JSONValue) throws -> Double {
  guard case .number(let number) = value else { throw ShapeFailure.shape("Expected number") }
  return number
}
@Test func gatewayOriginsRunEverySharedCase() throws {
  for row in try ProtocolData.sessionGatewayUrlCases(Checkout.tree).cases {
    let endpoint = try decoded(HttpEndpoint.self, row.endpoint)
    #expect((try? gatewayUrl(endpoint)) == row.origin, "\(row.why)")
  }
}
@Test func identityRunsEverySharedCase() throws {
  for row in try ProtocolData.kbIdentityCases(Checkout.tree).cases {
    guard let domain = row.domain else { continue }
    #expect(try kbDid(domain).value == row.did)
    #expect(kbResource(domain) == row.resource)
  }
  let principals = try ProtocolData.principalsCases(Checkout.tree)
  for (rows, make) in [(principals.people, personDid), (principals.agents, agentDid)] {
    for row in rows {
      #expect(try make(row.domain, row.subject).value == row.did)
    }
  }
}
