import Testing
import XynologProtocolData

@testable import Xynolog

@Test func workerJobFiltersRunTheSharedCases() throws {
  for row in try ProtocolData.jobsFilterCases(Checkout.tree).cases {
    #expect(try jobMatchesFilter(row.filter, job: encoded(row.job)) == row.matches, "\(row.why)")
  }
}
