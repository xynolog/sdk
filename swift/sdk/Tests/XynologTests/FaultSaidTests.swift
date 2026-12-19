import Testing
import Xynolog

// What is said of a fault, held to each row of Protocol's table
// (Generated/FaultSaidRows.swift).

@Test func eachFaultIsSaidInTheWordsOfProtocolsTable() {
  for (fault, said) in faultSaidRows {
    #expect(fault.said == said)
  }
}
