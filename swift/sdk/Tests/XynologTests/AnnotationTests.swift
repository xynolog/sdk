import Foundation
import Testing

@testable import Xynolog

@Test func reconcileRunsEverySharedCase() throws {
  for row in try ProtocolData.annotationsReconcileCases(Checkout.tree).cases {
    let actual = reconcile(text: row.text, quoted: try decoded(QuotedText.self, row.quoted))
    let answer = try actual.map(encoded) ?? .null
    #expect(answer == row.reconciled, "\(row.why)")
    if let actual {
      var span = try row.reconciled.object
      span.removeValue(forKey: "anchorMethod")
      span.removeValue(forKey: "matchQuality")
      #expect(try encoded(TextSpan(actual)) == .object(span), "\(row.why)")
    }
  }
}
@Test func annotationReadersRunEverySharedCase() throws {
  let table = try ProtocolData.annotationsReaderCases(Checkout.tree)
  for row in table.cases {
    let annotation = try decoded(Annotation.self, row.annotation)
    let selector = targetSelector(annotation.target)
    let answers: [String: JSONValue] = [
      "bodySource": bodySource(annotation.body).map { .string($0.value) } ?? .null,
      "isBodyResolved": .bool(isBodyResolved(annotation.body)),
      "targetSource": .string(targetSource(annotation.target).value),
      "targetSelector": try selector.map(encoded) ?? .null,
      "isHighlight": .bool(isHighlight(annotation)), "isReference": .bool(isReference(annotation)),
      "isAssessment": .bool(isAssessment(annotation)), "isComment": .bool(isComment(annotation)),
      "isTag": .bool(isTag(annotation)),
      "commentText": commentText(annotation).map(JSONValue.string) ?? .null,
      "isStubReference": .bool(isStubReference(annotation)),
      "isResolvedReference": .bool(isResolvedReference(annotation)),
      "exactText": .string(exactText(selector)),
      "annotationExactText": .string(annotationExactText(annotation)),
      "textQuoteSelector": try selector.flatMap(textQuoteSelector).map(encoded) ?? .null,
      "entityTypes": .array(entityTypes(annotation).map(JSONValue.string)),
      "tagCategory": tagCategory(annotation).map(JSONValue.string) ?? .null,
      "tagSchemaId": tagSchemaId(annotation).map(JSONValue.string) ?? .null,
    ]
    #expect(Set(answers.keys) == Set(table.readers))
    for (name, expected) in try encoded(row.reads).object {
      #expect(answers[name] == expected, "\(name)")
    }
  }
}
/// The id the derivation gives a case of the id table, its body as its text states it.
private func derivedID(
  resourceId: String, motivation: ProtocolData.AnnotationsIdCasesMotivation, anchor: String,
  body: StatedJSON?
) throws -> AnnotationId {
  try annotationID(
    resourceId: decoded(ResourceId.self, .string(resourceId)),
    motivation: decoded(Motivation.self, encoded(motivation)), anchor: anchor, body: body?.held())
}
@Test func annotationIDsRunEverySharedCase() throws {
  let files = try ProtocolData.tables.filter {
    try $0.load(Checkout.tree) is ProtocolData.AnnotationsIdCasesTable
  }.map(\.file)
  #expect(files.count == 1)
  let stated: StatedJSON = try readTable(Checkout.tree, try #require(files.first))
  let statedCases = try #require(try stated.member("cases")).items
  let rows = try ProtocolData.annotationsIdCases(Checkout.tree).cases
  #expect(rows.count == statedCases.count)
  var derived = 0
  var refused = 0
  for (row, statedCase) in zip(rows, statedCases) {
    switch row {
    case .derived(let row):
      #expect(try statedCase.member("why") == .string(row.why))
      let id = try derivedID(
        resourceId: row.resourceId, motivation: row.motivation, anchor: row.anchor,
        body: statedCase.member("body"))
      #expect(id.value == row.id, "\(row.why)")
      derived += 1
    case .refused(let row):
      #expect(try statedCase.member("why") == .string(row.why))
      let stated = try statedCase.member("body")
      let body = try #require(stated)
      do {
        let id = try derivedID(
          resourceId: row.resourceId, motivation: row.motivation, anchor: row.anchor, body: body)
        Issue.record("\(row.why): derived \(id.value)")
      } catch is UnheldNumber {
      } catch AnnotationIdentityError.wholeNumberPast2To53 {}
      refused += 1
    }
  }
  #expect(derived > 0 && refused > 0)
}
@Test func aWholeNumberACallerGivesPast2To53IsRefused() throws {
  for number in [0x1p53 + 2, -(0x1p53 + 2), 0x1p63, 1e21] {
    #expect(throws: AnnotationIdentityError.wholeNumberPast2To53) {
      try canonicalAnnotationJSON(.object(["n": .number(number)]))
    }
  }
  #expect(try canonicalAnnotationJSON(.number(0x1p53)) == "9007199254740992")
  #expect(try canonicalAnnotationJSON(.number(-0x1p53)) == "-9007199254740992")
}

/// What a builder makes of a case: the annotation it builds, as the wire writes it but for the
/// `created` the table leaves unstated, or the code it refuses with.
private enum Built: Equatable {
  case annotation(JSONValue)
  case refused(String)
}

/// A case of the builder table's `cases`, whichever of its kinds: what `annotationOfSpan` is
/// handed, its span as the case states it, and what the case says the builder makes.
private struct SpanCase {
  let why: String
  let resourceId: String
  let motivation: ProtocolData.AnnotationsBuilderCasesMotivation
  let generator: ProtocolData.AnnotationsBuilderCasesGenerator
  let span: JSONValue
  let body: JSONValue?
  let text: Spanned
  let makes: Built
}

private func spanCase(_ row: ProtocolData.AnnotationsBuilderCasesCasesItem) throws -> SpanCase {
  switch row {
  case .textBuilt(let row):
    SpanCase(
      why: row.why, resourceId: row.resourceId, motivation: row.motivation,
      generator: row.generator, span: row.span, body: row.body, text: .text(row.text),
      makes: .annotation(row.annotation))
  case .textRefused(let row):
    SpanCase(
      why: row.why, resourceId: row.resourceId, motivation: row.motivation,
      generator: row.generator, span: try encoded(row.span), body: row.body,
      text: .text(row.text), makes: .refused(row.refused))
  case .pdfBuilt(let row):
    SpanCase(
      why: row.why, resourceId: row.resourceId, motivation: row.motivation,
      generator: row.generator, span: row.span, body: row.body,
      text: .anchored(try decoded(AnchoredText.self, row.anchored)),
      makes: .annotation(row.annotation))
  case .pdfRefused(let row):
    SpanCase(
      why: row.why, resourceId: row.resourceId, motivation: row.motivation,
      generator: row.generator, span: try encoded(row.span), body: row.body,
      text: .anchored(try decoded(AnchoredText.self, row.anchored)), makes: .refused(row.refused))
  }
}

/// `annotation` as the wire writes it, but for its `created`, which it has.
private func withoutCreated(_ annotation: Annotation) throws -> JSONValue {
  var actual = try encoded(annotation).object
  #expect(actual.removeValue(forKey: "created") != nil)
  return .object(actual)
}

/// What `annotationOfSpan` makes of `stated`.
private func madeOfSpan(_ stated: SpanCase) throws -> Built {
  let span: TextSpan
  do {
    span = try decoded(TextSpan.self, stated.span)
  } catch is DecodingError {
    // An offset in fractions is no TextSpan's: the span type refuses it before any builder is
    // called, and that is the table's refusal of a span out of range.
    return .refused(SpanRefusal.spanOutOfRange.rawValue)
  }
  do {
    let annotation = try annotationOfSpan(
      OfSpan(
        resourceId: decoded(ResourceId.self, .string(stated.resourceId)),
        motivation: decoded(Motivation.self, encoded(stated.motivation)),
        generator: decoded(Agent.self, encoded(stated.generator)),
        span: span,
        body: stated.body.map { try decoded(AnnotationBodies.self, $0) },
        text: stated.text))
    return .annotation(try withoutCreated(annotation))
  } catch let error as SpanRefusedError {
    return .refused(error.code)
  }
}

@Test func annotationBuildersRunEverySharedCase() throws {
  let table = try ProtocolData.annotationsBuilderCases(Checkout.tree)
  for row in table.cases {
    let stated = try spanCase(row)
    do {
      #expect(try madeOfSpan(stated) == stated.makes, "\(stated.why)")
    } catch {
      throw ShapeFailure.shape("\(stated.why): \(error)")
    }
  }
  for row in table.resources {
    do {
      let annotation = try annotationOfResource(
        OfResource(
          resourceId: decoded(ResourceId.self, .string(row.resourceId)),
          motivation: decoded(Motivation.self, encoded(row.motivation)),
          generator: row.generator.map { try decoded(Agent.self, encoded($0)) },
          body: row.body.map { try decoded(AnnotationBodies.self, $0) }))
      #expect(try withoutCreated(annotation) == row.annotation, "\(row.why)")
    } catch {
      throw ShapeFailure.shape("\(row.why): \(error)")
    }
  }
}
@Test func pdfLocationRunsEverySDKCase() throws {
  for row in try ProtocolData.annotationsPdfLocateCases(Checkout.tree).cases {
    let result = try locate(
      decoded(AnchoredText.self, row.anchored), start: row.span.start, end: row.span.end)
    #expect(try encoded(result.0) == .array(row.overlapping))
    #expect(try encoded(result.1) == encoded(row.rects))
    #expect(result.1.map(fragmentOf) == row.fragments)
  }
}
@Test func textOffsetsRunEverySharedCase() throws {
  for row in try ProtocolData.textOffsetCases(Checkout.tree).cases {
    let text = ScalarText(row.text)
    #expect(text.count == row.codePoints)
    for span in row.spans {
      let places = text.places(ScalarText(span.exact))
      try #require(places.indices.contains(span.occurrence - 1))
      #expect(places[span.occurrence - 1] == span.start)
      #expect(
        text.text(span.start, span.end).unicodeScalars.elementsEqual(span.exact.unicodeScalars))
    }
  }
}
@Test func reconciliationVocabulariesAreInCensus() throws {
  let rows = try ProtocolData.annotationsReconcileCases(Checkout.tree).cases
  let answered = try rows.compactMap { row -> [String: JSONValue]? in
    row.reconciled == .null ? nil : try row.reconciled.object
  }
  #expect(
    Set(AnchorMethod.allCases.map(\.rawValue))
      == Set(try answered.map { try required($0, "anchorMethod").text }))
  #expect(
    Set(MatchQuality.allCases.map(\.rawValue))
      == Set(try answered.compactMap { try $0["matchQuality"]?.text }))
}

@Test func selectorReadersFindTheirOwnKindAndRefuseTheOthers() throws {
  let position = Selector.textPositionSelector(TextPositionSelector(start: 1, end: 3))
  let svg = Selector.svgSelector(SvgSelector(value: "<svg/>"))
  let fragment = Selector.fragmentSelector(FragmentSelector(value: "page=2"))
  let quote = Selector.textQuoteSelector(TextQuoteSelector(exact: "words"))
  let selectors = AnnotationSelector.list([position, svg, fragment, quote])
  #expect(textPositionSelector(selectors)?.start == 1)
  #expect(svgSelector(selectors)?.value == "<svg/>")
  #expect(fragmentSelector(selectors)?.value == "page=2")
  #expect(textQuoteSelector(selectors)?.exact == "words")
  #expect(textPositionSelector(.selector(quote)) == nil)
  #expect(svgSelector(.selector(quote)) == nil)
  #expect(fragmentSelector(.selector(quote)) == nil)
  #expect(textQuoteSelector(.selector(position)) == nil)
}
