import Testing

@testable import Xynolog

@Test func workerJobFiltersRunTheSharedCases() throws {
  for row in try ProtocolData.jobsFilterCases(Checkout.tree).cases {
    #expect(try jobMatchesFilter(row.filter, job: encoded(row.job)) == row.matches, "\(row.why)")
  }
}

@Test func workerJobRetriesRunTheSharedCases() throws {
  for row in try ProtocolData.jobsRetryCases(Checkout.tree).cases {
    let retries = willRetryAfter(
      retryCount: row.retryCount, maxRetries: row.maxRetries,
      failureClass: try row.failureClass.map { try decoded(FailureClass.self, encoded($0)) })
    #expect(retries == row.retries, "\(row.why)")
  }
}
