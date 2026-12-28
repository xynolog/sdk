import Testing
import XynologProtocolData

@testable import Xynolog

// The part of a recording a FragmentSelector finds, and the selector of a span of one, held to
// protocol/specs/src/annotations/media-fragment-cases.json. No JSON text is a NaN or an infinity, so
// what the writer does with one is held here, with what a written selector conforms to and the round
// trip.

private let mediaFragments = "http://www.w3.org/TR/media-frags/"

/// The part of a recording the table states.
private func part(_ stated: ProtocolData.AnnotationsMediaFragmentCasesFound) -> MediaPart {
  MediaPart(
    start: stated.start, end: stated.end,
    region: stated.region.map { region in
      let unit: MediaPart.Region.Unit =
        switch region.unit {
        case .pixel: .pixel
        case .percent: .percent
        }
      return MediaPart.Region(
        unit: unit, x: region.x, y: region.y, width: region.width, height: region.height)
    })
}

@Test func aSelectorFindsThePartOfARecordingTheTableSays() throws {
  let rows = try ProtocolData.annotationsMediaFragmentCases(Checkout.tree).read
  #expect(rows.contains { $0.found != nil })
  #expect(rows.contains { $0.found == nil })
  for row in rows {
    #expect(mediaPart(FragmentSelector(value: row.fragment)) == row.found.map(part), "\(row.why)")
  }
}

@Test func aSpanOfARecordingIsWrittenAsTheTableSays() throws {
  let rows = try ProtocolData.annotationsMediaFragmentCases(Checkout.tree).written
  #expect(rows.contains { $0.fragment != nil })
  #expect(rows.contains { $0.fragment == nil })
  for row in rows {
    let selector = row.fragment.map { FragmentSelector(value: $0, conformsTo: mediaFragments) }
    #expect(mediaFragment(start: row.start, end: row.end) == selector, "\(row.why)")
  }
}

@Test func whatASelectorConformsToIsNotRead() {
  let part = MediaPart(start: 3, end: 7)
  for conformsTo in [nil, mediaFragments, "http://tools.ietf.org/rfc/rfc3778"] {
    #expect(mediaPart(FragmentSelector(value: "t=3,7", conformsTo: conformsTo)) == part)
  }
}

@Test func aSpanWithATimeThatIsNotFiniteIsNotWritten() {
  for none in [Double.nan, .infinity, -.infinity] {
    #expect(mediaFragment(start: none, end: 7) == nil)
    #expect(mediaFragment(start: 3, end: none) == nil)
    #expect(mediaFragment(start: none, end: none) == nil)
  }
}

@Test func aSelectorFindsTheSpanItWasWrittenOf() throws {
  // Each whole number of milliseconds, near the start and on through the hours, is written and read
  // back as the double nearest it.
  for milliseconds in Array(0..<2000) + Array(stride(from: 3_599_001, to: 90_000_000, by: 86_137)) {
    let start = Double(milliseconds) / 1000
    let end = Double(milliseconds + 1) / 1000
    let selector = try #require(mediaFragment(start: start, end: end))
    #expect(mediaPart(selector) == MediaPart(start: start, end: end))
  }
}
