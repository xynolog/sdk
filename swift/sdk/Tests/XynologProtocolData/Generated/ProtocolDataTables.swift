// Generated from the models of Protocol's tables that the models do not type; do not edit.
// Regenerate: make generate (codegen/lib/loaders/swift.ml)
import Foundation

@testable import Xynolog

extension ProtocolData {
  /// `unstated` of the model `annotations_builder_cases`.
  public struct AnnotationsBuilderCasesUnstated: Codable, Sendable, Hashable {
    public let cases: [String]
    public let resources: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["cases", "resources"], in: "ProtocolData.AnnotationsBuilderCasesUnstated")
      self.cases = try c.value("cases")
      self.resources = try c.value("resources")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.cases, as: "cases")
      try c.encode(self.resources, as: "resources")
    }
  }
  /// `motivation` of the model `annotations_builder_cases`.
  public enum AnnotationsBuilderCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `text_built` of the model `annotations_builder_cases`.
  public struct AnnotationsBuilderCasesTextBuilt: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let resourceId: String
    public let motivation: AnnotationsBuilderCasesMotivation
    public let span: JSONValue
    public let body: JSONValue?
    public let annotation: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "text", "resourceId", "motivation", "span", "body", "annotation"],
        in: "ProtocolData.AnnotationsBuilderCasesTextBuilt")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.span = try c.value("span")
      self.body = try c.ifPresent("body")
      self.annotation = try c.value("annotation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.span, as: "span")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encode(self.annotation, as: "annotation")
    }
  }
  /// `span` of the model `annotations_builder_cases`.
  public struct AnnotationsBuilderCasesSpan: Codable, Sendable, Hashable {
    public let start: Double
    public let end: Double
    public let exact: String
    public let prefix: String?
    public let suffix: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["start", "end", "exact", "prefix", "suffix"],
        in: "ProtocolData.AnnotationsBuilderCasesSpan")
      self.start = try c.value("start")
      self.end = try c.value("end")
      self.exact = try c.value("exact")
      self.prefix = try c.ifPresent("prefix")
      self.suffix = try c.ifPresent("suffix")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.start, as: "start")
      try c.encode(self.end, as: "end")
      try c.encode(self.exact, as: "exact")
      try c.encodeIfPresent(self.prefix, as: "prefix")
      try c.encodeIfPresent(self.suffix, as: "suffix")
    }
  }
  /// `text_refused` of the model `annotations_builder_cases`.
  public struct AnnotationsBuilderCasesTextRefused: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let resourceId: String
    public let motivation: AnnotationsBuilderCasesMotivation
    public let span: AnnotationsBuilderCasesSpan
    public let body: JSONValue?
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "text", "resourceId", "motivation", "span", "body", "refused"],
        in: "ProtocolData.AnnotationsBuilderCasesTextRefused")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.span = try c.value("span")
      self.body = try c.ifPresent("body")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.span, as: "span")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `pdf_built` of the model `annotations_builder_cases`.
  public struct AnnotationsBuilderCasesPdfBuilt: Codable, Sendable, Hashable {
    public let why: String
    public let anchored: JSONValue
    public let resourceId: String
    public let motivation: AnnotationsBuilderCasesMotivation
    public let span: JSONValue
    public let body: JSONValue?
    public let annotation: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "anchored", "resourceId", "motivation", "span", "body", "annotation"],
        in: "ProtocolData.AnnotationsBuilderCasesPdfBuilt")
      self.why = try c.value("why")
      self.anchored = try c.value("anchored")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.span = try c.value("span")
      self.body = try c.ifPresent("body")
      self.annotation = try c.value("annotation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.anchored, as: "anchored")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.span, as: "span")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encode(self.annotation, as: "annotation")
    }
  }
  /// `pdf_refused` of the model `annotations_builder_cases`.
  public struct AnnotationsBuilderCasesPdfRefused: Codable, Sendable, Hashable {
    public let why: String
    public let anchored: JSONValue
    public let resourceId: String
    public let motivation: AnnotationsBuilderCasesMotivation
    public let span: AnnotationsBuilderCasesSpan
    public let body: JSONValue?
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "anchored", "resourceId", "motivation", "span", "body", "refused"],
        in: "ProtocolData.AnnotationsBuilderCasesPdfRefused")
      self.why = try c.value("why")
      self.anchored = try c.value("anchored")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.span = try c.value("span")
      self.body = try c.ifPresent("body")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.anchored, as: "anchored")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.span, as: "span")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `cases_item` of the model `annotations_builder_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum AnnotationsBuilderCasesCasesItem: Codable, Sendable, Hashable {
    case textBuilt(AnnotationsBuilderCasesTextBuilt)
    case textRefused(AnnotationsBuilderCasesTextRefused)
    case pdfBuilt(AnnotationsBuilderCasesPdfBuilt)
    case pdfRefused(AnnotationsBuilderCasesPdfRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: ["why", "text", "resourceId", "motivation", "span", "annotation"],
          allowed: ["why", "text", "resourceId", "motivation", "span", "body", "annotation"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "text", "resourceId", "motivation", "span", "refused"],
          allowed: ["why", "text", "resourceId", "motivation", "span", "body", "refused"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["why", "anchored", "resourceId", "motivation", "span", "annotation"],
          allowed: ["why", "anchored", "resourceId", "motivation", "span", "body", "annotation"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["why", "anchored", "resourceId", "motivation", "span", "refused"],
          allowed: ["why", "anchored", "resourceId", "motivation", "span", "body", "refused"],
          fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.AnnotationsBuilderCasesCasesItem",
        members: Self.members,
        variants: [
          (
            "textBuilt",
            { decoder in try Self.textBuilt(AnnotationsBuilderCasesTextBuilt(from: decoder)) }
          ),
          (
            "textRefused",
            { decoder in try Self.textRefused(AnnotationsBuilderCasesTextRefused(from: decoder)) }
          ),
          (
            "pdfBuilt",
            { decoder in try Self.pdfBuilt(AnnotationsBuilderCasesPdfBuilt(from: decoder)) }
          ),
          (
            "pdfRefused",
            { decoder in try Self.pdfRefused(AnnotationsBuilderCasesPdfRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .textBuilt(let value): try value.encode(to: encoder)
      case .textRefused(let value): try value.encode(to: encoder)
      case .pdfBuilt(let value): try value.encode(to: encoder)
      case .pdfRefused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `resources_item` of the model `annotations_builder_cases`.
  public struct AnnotationsBuilderCasesResourcesItem: Codable, Sendable, Hashable {
    public let why: String
    public let resourceId: String
    public let motivation: AnnotationsBuilderCasesMotivation
    public let body: JSONValue?
    public let annotation: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resourceId", "motivation", "body", "annotation"],
        in: "ProtocolData.AnnotationsBuilderCasesResourcesItem")
      self.why = try c.value("why")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.body = try c.ifPresent("body")
      self.annotation = try c.value("annotation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encode(self.annotation, as: "annotation")
    }
  }
  /// The table, as its schema's model `annotations_builder_cases` states it.
  public struct AnnotationsBuilderCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let unstated: AnnotationsBuilderCasesUnstated
    public let builders: [String]
    public let cases: [AnnotationsBuilderCasesCasesItem]
    public let resources: [AnnotationsBuilderCasesResourcesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "unstated", "builders", "cases", "resources"],
        in: "ProtocolData.AnnotationsBuilderCasesTable")
      self.comment = try c.value("$comment")
      self.unstated = try c.value("unstated")
      self.builders = try c.value("builders")
      self.cases = try c.value("cases")
      self.resources = try c.value("resources")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.unstated, as: "unstated")
      try c.encode(self.builders, as: "builders")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.resources, as: "resources")
    }
  }
  /// `motivation` of the model `annotations_id_cases`.
  public enum AnnotationsIdCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `derived` of the model `annotations_id_cases`.
  public struct AnnotationsIdCasesDerived: Codable, Sendable, Hashable {
    public let why: String
    public let resourceId: String
    public let motivation: AnnotationsIdCasesMotivation
    public let anchor: String
    public let body: JSONValue?
    public let id: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resourceId", "motivation", "anchor", "body", "id"],
        in: "ProtocolData.AnnotationsIdCasesDerived")
      self.why = try c.value("why")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.anchor = try c.value("anchor")
      self.body = try c.ifPresent("body")
      self.id = try c.value("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.anchor, as: "anchor")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encode(self.id, as: "id")
    }
  }
  /// `refused` of the model `annotations_id_cases`.
  public struct AnnotationsIdCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let resourceId: String
    public let motivation: AnnotationsIdCasesMotivation
    public let anchor: String
    public let body: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resourceId", "motivation", "anchor", "body", "refused"],
        in: "ProtocolData.AnnotationsIdCasesRefused")
      self.why = try c.value("why")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.anchor = try c.value("anchor")
      self.body = try c.value("body")
      try c.fixed("refused", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.anchor, as: "anchor")
      try c.encode(self.body, as: "body")
      try c.encode(true, as: "refused")
    }
  }
  /// `cases_item` of the model `annotations_id_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum AnnotationsIdCasesCasesItem: Codable, Sendable, Hashable {
    case derived(AnnotationsIdCasesDerived)
    case refused(AnnotationsIdCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "resourceId", "motivation", "anchor", "id"],
          allowed: ["why", "resourceId", "motivation", "anchor", "body", "id"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["why", "resourceId", "motivation", "anchor", "body", "refused"],
          allowed: ["why", "resourceId", "motivation", "anchor", "body", "refused"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.AnnotationsIdCasesCasesItem", members: Self.members,
        variants: [
          ("derived", { decoder in try Self.derived(AnnotationsIdCasesDerived(from: decoder)) }),
          ("refused", { decoder in try Self.refused(AnnotationsIdCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .derived(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `annotations_id_cases` states it.
  public struct AnnotationsIdCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [AnnotationsIdCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.AnnotationsIdCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `unit` of the model `annotations_media_fragment_cases`.
  public enum AnnotationsMediaFragmentCasesUnit: String, Codable, Sendable, CaseIterable {
    case pixel = "pixel"
    case percent = "percent"
  }
  /// `region` of the model `annotations_media_fragment_cases`.
  public struct AnnotationsMediaFragmentCasesRegion: Codable, Sendable, Hashable {
    public let unit: AnnotationsMediaFragmentCasesUnit
    public let x: Int
    public let y: Int
    public let width: Int
    public let height: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["unit", "x", "y", "width", "height"],
        in: "ProtocolData.AnnotationsMediaFragmentCasesRegion")
      self.unit = try c.value("unit")
      self.x = try c.value("x")
      self.y = try c.value("y")
      self.width = try c.value("width")
      self.height = try c.value("height")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.unit, as: "unit")
      try c.encode(self.x, as: "x")
      try c.encode(self.y, as: "y")
      try c.encode(self.width, as: "width")
      try c.encode(self.height, as: "height")
    }
  }
  /// `found` of the model `annotations_media_fragment_cases`.
  public struct AnnotationsMediaFragmentCasesFound: Codable, Sendable, Hashable {
    public let start: Double
    public let end: Double?
    public let region: AnnotationsMediaFragmentCasesRegion?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["start", "end", "region"], in: "ProtocolData.AnnotationsMediaFragmentCasesFound")
      self.start = try c.value("start")
      self.end = try c.value("end")
      self.region = try c.value("region")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.start, as: "start")
      try c.encode(self.end, as: "end")
      try c.encode(self.region, as: "region")
    }
  }
  /// `read_item` of the model `annotations_media_fragment_cases`.
  public struct AnnotationsMediaFragmentCasesReadItem: Codable, Sendable, Hashable {
    public let why: String
    public let fragment: String
    public let found: AnnotationsMediaFragmentCasesFound?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "fragment", "found"], in: "ProtocolData.AnnotationsMediaFragmentCasesReadItem")
      self.why = try c.value("why")
      self.fragment = try c.value("fragment")
      self.found = try c.value("found")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.fragment, as: "fragment")
      try c.encode(self.found, as: "found")
    }
  }
  /// `written_item` of the model `annotations_media_fragment_cases`.
  public struct AnnotationsMediaFragmentCasesWrittenItem: Codable, Sendable, Hashable {
    public let why: String
    public let start: Double
    public let end: Double
    public let fragment: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "start", "end", "fragment"],
        in: "ProtocolData.AnnotationsMediaFragmentCasesWrittenItem")
      self.why = try c.value("why")
      self.start = try c.value("start")
      self.end = try c.value("end")
      self.fragment = try c.value("fragment")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.start, as: "start")
      try c.encode(self.end, as: "end")
      try c.encode(self.fragment, as: "fragment")
    }
  }
  /// The table, as its schema's model `annotations_media_fragment_cases` states it.
  public struct AnnotationsMediaFragmentCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let read: [AnnotationsMediaFragmentCasesReadItem]
    public let written: [AnnotationsMediaFragmentCasesWrittenItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "read", "written"], in: "ProtocolData.AnnotationsMediaFragmentCasesTable")
      self.comment = try c.value("$comment")
      self.read = try c.value("read")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.read, as: "read")
      try c.encode(self.written, as: "written")
    }
  }
  /// `pdf_coordinate` of the model `annotations_pdf_fragment_cases`.
  public struct AnnotationsPdfFragmentCasesPdfCoordinate: Codable, Sendable, Hashable {
    public let page: Int
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["page", "x", "y", "width", "height"],
        in: "ProtocolData.AnnotationsPdfFragmentCasesPdfCoordinate")
      self.page = try c.value("page")
      self.x = try c.value("x")
      self.y = try c.value("y")
      self.width = try c.value("width")
      self.height = try c.value("height")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.page, as: "page")
      try c.encode(self.x, as: "x")
      try c.encode(self.y, as: "y")
      try c.encode(self.width, as: "width")
      try c.encode(self.height, as: "height")
    }
  }
  /// `read_item` of the model `annotations_pdf_fragment_cases`.
  public struct AnnotationsPdfFragmentCasesReadItem: Codable, Sendable, Hashable {
    public let why: String
    public let selector: JSONValue
    public let rectangle: AnnotationsPdfFragmentCasesPdfCoordinate?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "selector", "rectangle"], in: "ProtocolData.AnnotationsPdfFragmentCasesReadItem")
      self.why = try c.value("why")
      self.selector = try c.value("selector")
      self.rectangle = try c.value("rectangle")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.selector, as: "selector")
      try c.encode(self.rectangle, as: "rectangle")
    }
  }
  /// `written` of the model `annotations_pdf_fragment_cases`.
  public struct AnnotationsPdfFragmentCasesWritten: Codable, Sendable, Hashable {
    public let why: String
    public let rectangle: AnnotationsPdfFragmentCasesPdfCoordinate
    public let selector: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "rectangle", "selector"], in: "ProtocolData.AnnotationsPdfFragmentCasesWritten")
      self.why = try c.value("why")
      self.rectangle = try c.value("rectangle")
      self.selector = try c.value("selector")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.rectangle, as: "rectangle")
      try c.encode(self.selector, as: "selector")
    }
  }
  /// `refused` of the model `annotations_pdf_fragment_cases`.
  public struct AnnotationsPdfFragmentCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let rectangle: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "rectangle", "refused"], in: "ProtocolData.AnnotationsPdfFragmentCasesRefused")
      self.why = try c.value("why")
      self.rectangle = try c.value("rectangle")
      try c.fixed("refused", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.rectangle, as: "rectangle")
      try c.encode(true, as: "refused")
    }
  }
  /// `written_item` of the model `annotations_pdf_fragment_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum AnnotationsPdfFragmentCasesWrittenItem: Codable, Sendable, Hashable {
    case written(AnnotationsPdfFragmentCasesWritten)
    case refused(AnnotationsPdfFragmentCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "rectangle", "selector"],
          allowed: ["why", "rectangle", "selector"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "rectangle", "refused"],
          allowed: ["why", "rectangle", "refused"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.AnnotationsPdfFragmentCasesWrittenItem",
        members: Self.members,
        variants: [
          (
            "written",
            { decoder in try Self.written(AnnotationsPdfFragmentCasesWritten(from: decoder)) }
          ),
          (
            "refused",
            { decoder in try Self.refused(AnnotationsPdfFragmentCasesRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .written(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `annotations_pdf_fragment_cases` states it.
  public struct AnnotationsPdfFragmentCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let functions: [String]
    public let read: [AnnotationsPdfFragmentCasesReadItem]
    public let written: [AnnotationsPdfFragmentCasesWrittenItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "functions", "read", "written"],
        in: "ProtocolData.AnnotationsPdfFragmentCasesTable")
      self.comment = try c.value("$comment")
      self.functions = try c.value("functions")
      self.read = try c.value("read")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.functions, as: "functions")
      try c.encode(self.read, as: "read")
      try c.encode(self.written, as: "written")
    }
  }
  /// `span` of the model `annotations_pdf_locate_cases`.
  public struct AnnotationsPdfLocateCasesSpan: Codable, Sendable, Hashable {
    public let start: Int
    public let end: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["start", "end"], in: "ProtocolData.AnnotationsPdfLocateCasesSpan")
      self.start = try c.value("start")
      self.end = try c.value("end")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.start, as: "start")
      try c.encode(self.end, as: "end")
    }
  }
  /// `pdf_coordinate` of the model `annotations_pdf_locate_cases`.
  public struct AnnotationsPdfLocateCasesPdfCoordinate: Codable, Sendable, Hashable {
    public let page: Int
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["page", "x", "y", "width", "height"],
        in: "ProtocolData.AnnotationsPdfLocateCasesPdfCoordinate")
      self.page = try c.value("page")
      self.x = try c.value("x")
      self.y = try c.value("y")
      self.width = try c.value("width")
      self.height = try c.value("height")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.page, as: "page")
      try c.encode(self.x, as: "x")
      try c.encode(self.y, as: "y")
      try c.encode(self.width, as: "width")
      try c.encode(self.height, as: "height")
    }
  }
  /// `cases_item` of the model `annotations_pdf_locate_cases`.
  public struct AnnotationsPdfLocateCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let anchored: JSONValue
    public let span: AnnotationsPdfLocateCasesSpan
    public let overlapping: [JSONValue]
    public let rects: [AnnotationsPdfLocateCasesPdfCoordinate]
    public let fragments: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "anchored", "span", "overlapping", "rects", "fragments"],
        in: "ProtocolData.AnnotationsPdfLocateCasesCasesItem")
      self.why = try c.value("why")
      self.anchored = try c.value("anchored")
      self.span = try c.value("span")
      self.overlapping = try c.value("overlapping")
      self.rects = try c.value("rects")
      self.fragments = try c.value("fragments")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.anchored, as: "anchored")
      try c.encode(self.span, as: "span")
      try c.encode(self.overlapping, as: "overlapping")
      try c.encode(self.rects, as: "rects")
      try c.encode(self.fragments, as: "fragments")
    }
  }
  /// `claims_item` of the model `annotations_pdf_locate_cases`.
  public struct AnnotationsPdfLocateCasesClaimsItem: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let claim: String
    public let spans: [AnnotationsPdfLocateCasesSpan]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "text", "claim", "spans"], in: "ProtocolData.AnnotationsPdfLocateCasesClaimsItem")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.claim = try c.value("claim")
      self.spans = try c.value("spans")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.claim, as: "claim")
      try c.encode(self.spans, as: "spans")
    }
  }
  /// `landed` of the model `annotations_pdf_locate_cases`.
  public struct AnnotationsPdfLocateCasesLanded: Codable, Sendable, Hashable {
    public let page: Int
    public let x: Double
    public let y: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["page", "x", "y"], in: "ProtocolData.AnnotationsPdfLocateCasesLanded")
      self.page = try c.value("page")
      self.x = try c.value("x")
      self.y = try c.value("y")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.page, as: "page")
      try c.encode(self.x, as: "x")
      try c.encode(self.y, as: "y")
    }
  }
  /// `landing_item` of the model `annotations_pdf_locate_cases`.
  public struct AnnotationsPdfLocateCasesLandingItem: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let items: [JSONValue]
    public let claim: String
    public let landed: AnnotationsPdfLocateCasesLanded
    public let span: AnnotationsPdfLocateCasesSpan?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "text", "items", "claim", "landed", "span"],
        in: "ProtocolData.AnnotationsPdfLocateCasesLandingItem")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.items = try c.value("items")
      self.claim = try c.value("claim")
      self.landed = try c.value("landed")
      self.span = try c.value("span")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.items, as: "items")
      try c.encode(self.claim, as: "claim")
      try c.encode(self.landed, as: "landed")
      try c.encode(self.span, as: "span")
    }
  }
  /// The table, as its schema's model `annotations_pdf_locate_cases` states it.
  public struct AnnotationsPdfLocateCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [AnnotationsPdfLocateCasesCasesItem]
    public let claims: [AnnotationsPdfLocateCasesClaimsItem]
    public let landing: [AnnotationsPdfLocateCasesLandingItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cases", "claims", "landing"],
        in: "ProtocolData.AnnotationsPdfLocateCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
      self.claims = try c.value("claims")
      self.landing = try c.value("landing")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.claims, as: "claims")
      try c.encode(self.landing, as: "landing")
    }
  }
  /// `reads` of the model `annotations_reader_cases`.
  public struct AnnotationsReaderCasesReads: Codable, Sendable, Hashable {
    public let bodySource: String?
    public let isBodyResolved: Bool
    public let targetSource: String
    public let targetSelector: JSONValue
    public let isHighlight: Bool
    public let isReference: Bool
    public let isAssessment: Bool
    public let isComment: Bool
    public let isTag: Bool
    public let commentText: String?
    public let isStubReference: Bool
    public let isResolvedReference: Bool
    public let exactText: String
    public let annotationExactText: String
    public let textQuoteSelector: JSONValue
    public let entityTypes: [String]
    public let tagCategory: String?
    public let tagSchemaId: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "bodySource", "isBodyResolved", "targetSource", "targetSelector", "isHighlight",
          "isReference", "isAssessment", "isComment", "isTag", "commentText", "isStubReference",
          "isResolvedReference", "exactText", "annotationExactText", "textQuoteSelector",
          "entityTypes", "tagCategory", "tagSchemaId",
        ], in: "ProtocolData.AnnotationsReaderCasesReads")
      self.bodySource = try c.value("bodySource")
      self.isBodyResolved = try c.value("isBodyResolved")
      self.targetSource = try c.value("targetSource")
      self.targetSelector = try c.value("targetSelector")
      self.isHighlight = try c.value("isHighlight")
      self.isReference = try c.value("isReference")
      self.isAssessment = try c.value("isAssessment")
      self.isComment = try c.value("isComment")
      self.isTag = try c.value("isTag")
      self.commentText = try c.value("commentText")
      self.isStubReference = try c.value("isStubReference")
      self.isResolvedReference = try c.value("isResolvedReference")
      self.exactText = try c.value("exactText")
      self.annotationExactText = try c.value("annotationExactText")
      self.textQuoteSelector = try c.value("textQuoteSelector")
      self.entityTypes = try c.value("entityTypes")
      self.tagCategory = try c.value("tagCategory")
      self.tagSchemaId = try c.value("tagSchemaId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.bodySource, as: "bodySource")
      try c.encode(self.isBodyResolved, as: "isBodyResolved")
      try c.encode(self.targetSource, as: "targetSource")
      try c.encode(self.targetSelector, as: "targetSelector")
      try c.encode(self.isHighlight, as: "isHighlight")
      try c.encode(self.isReference, as: "isReference")
      try c.encode(self.isAssessment, as: "isAssessment")
      try c.encode(self.isComment, as: "isComment")
      try c.encode(self.isTag, as: "isTag")
      try c.encode(self.commentText, as: "commentText")
      try c.encode(self.isStubReference, as: "isStubReference")
      try c.encode(self.isResolvedReference, as: "isResolvedReference")
      try c.encode(self.exactText, as: "exactText")
      try c.encode(self.annotationExactText, as: "annotationExactText")
      try c.encode(self.textQuoteSelector, as: "textQuoteSelector")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.tagCategory, as: "tagCategory")
      try c.encode(self.tagSchemaId, as: "tagSchemaId")
    }
  }
  /// `cases_item` of the model `annotations_reader_cases`.
  public struct AnnotationsReaderCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let annotation: JSONValue
    public let reads: AnnotationsReaderCasesReads
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "annotation", "reads"], in: "ProtocolData.AnnotationsReaderCasesCasesItem")
      self.why = try c.value("why")
      self.annotation = try c.value("annotation")
      self.reads = try c.value("reads")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.annotation, as: "annotation")
      try c.encode(self.reads, as: "reads")
    }
  }
  /// The table, as its schema's model `annotations_reader_cases` states it.
  public struct AnnotationsReaderCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let readers: [String]
    public let cases: [AnnotationsReaderCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "readers", "cases"], in: "ProtocolData.AnnotationsReaderCasesTable")
      self.comment = try c.value("$comment")
      self.readers = try c.value("readers")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.readers, as: "readers")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `annotations_reconcile_cases`.
  public struct AnnotationsReconcileCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let quoted: JSONValue
    public let reconciled: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "text", "quoted", "reconciled"],
        in: "ProtocolData.AnnotationsReconcileCasesCasesItem")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.quoted = try c.value("quoted")
      self.reconciled = try c.value("reconciled")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.quoted, as: "quoted")
      try c.encode(self.reconciled, as: "reconciled")
    }
  }
  /// The table, as its schema's model `annotations_reconcile_cases` states it.
  public struct AnnotationsReconcileCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [AnnotationsReconcileCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.AnnotationsReconcileCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `rect` of the model `annotations_region_cases`.
  public struct AnnotationsRegionCasesRect: Codable, Sendable, Hashable {
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["x", "y", "width", "height"], in: "ProtocolData.AnnotationsRegionCasesRect")
      self.x = try c.value("x")
      self.y = try c.value("y")
      self.width = try c.value("width")
      self.height = try c.value("height")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.x, as: "x")
      try c.encode(self.y, as: "y")
      try c.encode(self.width, as: "width")
      try c.encode(self.height, as: "height")
    }
  }
  /// `circle` of the model `annotations_region_cases`.
  public struct AnnotationsRegionCasesCircle: Codable, Sendable, Hashable {
    public let cx: Double
    public let cy: Double
    public let r: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["cx", "cy", "r"], in: "ProtocolData.AnnotationsRegionCasesCircle")
      self.cx = try c.value("cx")
      self.cy = try c.value("cy")
      self.r = try c.value("r")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.cx, as: "cx")
      try c.encode(self.cy, as: "cy")
      try c.encode(self.r, as: "r")
    }
  }
  /// `points_item` of the model `annotations_region_cases`.
  public struct AnnotationsRegionCasesPointsItem: Codable, Sendable, Hashable {
    public let x: Double
    public let y: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["x", "y"], in: "ProtocolData.AnnotationsRegionCasesPointsItem")
      self.x = try c.value("x")
      self.y = try c.value("y")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.x, as: "x")
      try c.encode(self.y, as: "y")
    }
  }
  /// `polygon` of the model `annotations_region_cases`.
  public struct AnnotationsRegionCasesPolygon: Codable, Sendable, Hashable {
    public let points: [AnnotationsRegionCasesPointsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["points"], in: "ProtocolData.AnnotationsRegionCasesPolygon")
      self.points = try c.value("points")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.points, as: "points")
    }
  }
  /// `shape` of the model `annotations_region_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum AnnotationsRegionCasesShape: Codable, Sendable, Hashable {
    case rect(AnnotationsRegionCasesRect)
    case circle(AnnotationsRegionCasesCircle)
    case polygon(AnnotationsRegionCasesPolygon)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["x", "y", "width", "height"],
          allowed: ["x", "y", "width", "height"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["cx", "cy", "r"], allowed: ["cx", "cy", "r"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["points"], allowed: ["points"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.AnnotationsRegionCasesShape", members: Self.members,
        variants: [
          ("rect", { decoder in try Self.rect(AnnotationsRegionCasesRect(from: decoder)) }),
          ("circle", { decoder in try Self.circle(AnnotationsRegionCasesCircle(from: decoder)) }),
          (
            "polygon", { decoder in try Self.polygon(AnnotationsRegionCasesPolygon(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .rect(let value): try value.encode(to: encoder)
      case .circle(let value): try value.encode(to: encoder)
      case .polygon(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `shapes_item` of the model `annotations_region_cases`.
  public struct AnnotationsRegionCasesShapesItem: Codable, Sendable, Hashable {
    public let why: String
    public let svg: String
    public let shape: AnnotationsRegionCasesShape?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "svg", "shape"], in: "ProtocolData.AnnotationsRegionCasesShapesItem")
      self.why = try c.value("why")
      self.svg = try c.value("svg")
      self.shape = try c.value("shape")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.svg, as: "svg")
      try c.encode(self.shape, as: "shape")
    }
  }
  /// `written_item` of the model `annotations_region_cases`.
  public struct AnnotationsRegionCasesWrittenItem: Codable, Sendable, Hashable {
    public let why: String
    public let shape: AnnotationsRegionCasesShape
    public let svg: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "shape", "svg"], in: "ProtocolData.AnnotationsRegionCasesWrittenItem")
      self.why = try c.value("why")
      self.shape = try c.value("shape")
      self.svg = try c.value("svg")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.shape, as: "shape")
      try c.encode(self.svg, as: "svg")
    }
  }
  /// The table, as its schema's model `annotations_region_cases` states it.
  public struct AnnotationsRegionCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let shapes: [AnnotationsRegionCasesShapesItem]
    public let written: [AnnotationsRegionCasesWrittenItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "shapes", "written"], in: "ProtocolData.AnnotationsRegionCasesTable")
      self.comment = try c.value("$comment")
      self.shapes = try c.value("shapes")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.shapes, as: "shapes")
      try c.encode(self.written, as: "written")
    }
  }
  /// `size` of the model `annotations_svg_size_cases`.
  public struct AnnotationsSvgSizeCasesSize: Codable, Sendable, Hashable {
    public let width: Double
    public let height: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["width", "height"], in: "ProtocolData.AnnotationsSvgSizeCasesSize")
      self.width = try c.value("width")
      self.height = try c.value("height")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.width, as: "width")
      try c.encode(self.height, as: "height")
    }
  }
  /// `cases_item` of the model `annotations_svg_size_cases`.
  public struct AnnotationsSvgSizeCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let width: String?
    public let height: String?
    public let viewBox: String?
    public let size: AnnotationsSvgSizeCasesSize
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "width", "height", "viewBox", "size"],
        in: "ProtocolData.AnnotationsSvgSizeCasesCasesItem")
      self.why = try c.value("why")
      self.width = try c.value("width")
      self.height = try c.value("height")
      self.viewBox = try c.value("viewBox")
      self.size = try c.value("size")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.width, as: "width")
      try c.encode(self.height, as: "height")
      try c.encode(self.viewBox, as: "viewBox")
      try c.encode(self.size, as: "size")
    }
  }
  /// The table, as its schema's model `annotations_svg_size_cases` states it.
  public struct AnnotationsSvgSizeCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [AnnotationsSvgSizeCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.AnnotationsSvgSizeCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `pdf_coordinate` of the model `annotations_text_under_cases`.
  public struct AnnotationsTextUnderCasesPdfCoordinate: Codable, Sendable, Hashable {
    public let page: Int
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["page", "x", "y", "width", "height"],
        in: "ProtocolData.AnnotationsTextUnderCasesPdfCoordinate")
      self.page = try c.value("page")
      self.x = try c.value("x")
      self.y = try c.value("y")
      self.width = try c.value("width")
      self.height = try c.value("height")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.page, as: "page")
      try c.encode(self.x, as: "x")
      try c.encode(self.y, as: "y")
      try c.encode(self.width, as: "width")
      try c.encode(self.height, as: "height")
    }
  }
  /// `answered` of the model `annotations_text_under_cases`.
  public struct AnnotationsTextUnderCasesAnswered: Codable, Sendable, Hashable {
    public let why: String
    public let anchored: JSONValue
    public let rect: AnnotationsTextUnderCasesPdfCoordinate
    public let under: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "anchored", "rect", "under"], in: "ProtocolData.AnnotationsTextUnderCasesAnswered")
      self.why = try c.value("why")
      self.anchored = try c.value("anchored")
      self.rect = try c.value("rect")
      self.under = try c.value("under")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.anchored, as: "anchored")
      try c.encode(self.rect, as: "rect")
      try c.encode(self.under, as: "under")
    }
  }
  /// `refused` of the model `annotations_text_under_cases`.
  public struct AnnotationsTextUnderCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let anchored: JSONValue
    public let rect: AnnotationsTextUnderCasesPdfCoordinate
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "anchored", "rect", "refused"], in: "ProtocolData.AnnotationsTextUnderCasesRefused")
      self.why = try c.value("why")
      self.anchored = try c.value("anchored")
      self.rect = try c.value("rect")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.anchored, as: "anchored")
      try c.encode(self.rect, as: "rect")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `cases_item` of the model `annotations_text_under_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum AnnotationsTextUnderCasesCasesItem: Codable, Sendable, Hashable {
    case answered(AnnotationsTextUnderCasesAnswered)
    case refused(AnnotationsTextUnderCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "anchored", "rect", "under"],
          allowed: ["why", "anchored", "rect", "under"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "anchored", "rect", "refused"],
          allowed: ["why", "anchored", "rect", "refused"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.AnnotationsTextUnderCasesCasesItem",
        members: Self.members,
        variants: [
          (
            "answered",
            { decoder in try Self.answered(AnnotationsTextUnderCasesAnswered(from: decoder)) }
          ),
          (
            "refused",
            { decoder in try Self.refused(AnnotationsTextUnderCasesRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answered(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `annotations_text_under_cases` states it.
  public struct AnnotationsTextUnderCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [AnnotationsTextUnderCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.AnnotationsTextUnderCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `representation_rel` of the model `archivist_accept_cases`.
  public enum ArchivistAcceptCasesRepresentationRel: String, Codable, Sendable, CaseIterable {
    case display = "display"
    case source = "source"
    case thumbnail = "thumbnail"
    case preview = "preview"
    case optimized = "optimized"
    case anchoredText = "anchored-text"
    case other = "other"
  }
  /// `representations_item` of the model `archivist_accept_cases`.
  public struct ArchivistAcceptCasesRepresentationsItem: Codable, Sendable, Hashable {
    public let name: String
    public let rel: ArchivistAcceptCasesRepresentationRel
    public let mediaType: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "rel", "mediaType"], in: "ProtocolData.ArchivistAcceptCasesRepresentationsItem")
      self.name = try c.value("name")
      self.rel = try c.value("rel")
      self.mediaType = try c.value("mediaType")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.rel, as: "rel")
      try c.encode(self.mediaType, as: "mediaType")
    }
  }
  /// `given` of the model `archivist_accept_cases`.
  public struct ArchivistAcceptCasesGiven: Codable, Sendable, Hashable {
    public let given: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["given"], in: "ProtocolData.ArchivistAcceptCasesGiven")
      self.given = try c.value("given")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.given, as: "given")
    }
  }
  /// `described` of the model `archivist_accept_cases`.
  public struct ArchivistAcceptCasesDescribed: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["described"], in: "ProtocolData.ArchivistAcceptCasesDescribed")
      try c.fixed("described", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "described")
    }
  }
  /// `representation_not_acceptable_code` of the model `archivist_accept_cases`.
  public enum ArchivistAcceptCasesRepresentationNotAcceptableCode: String, Codable, Sendable,
    CaseIterable
  {
    case notYet = "not-yet"
    case noSuchType = "no-such-type"
  }
  /// `refused` of the model `archivist_accept_cases`.
  public struct ArchivistAcceptCasesRefused: Codable, Sendable, Hashable {
    public let refused: ArchivistAcceptCasesRepresentationNotAcceptableCode
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["refused"], in: "ProtocolData.ArchivistAcceptCasesRefused")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `answer` of the model `archivist_accept_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ArchivistAcceptCasesAnswer: Codable, Sendable, Hashable {
    case given(ArchivistAcceptCasesGiven)
    case described(ArchivistAcceptCasesDescribed)
    case refused(ArchivistAcceptCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["given"], allowed: ["given"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["described"], allowed: ["described"],
          fixed: [.init(property: "described", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["refused"], allowed: ["refused"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ArchivistAcceptCasesAnswer", members: Self.members,
        variants: [
          ("given", { decoder in try Self.given(ArchivistAcceptCasesGiven(from: decoder)) }),
          (
            "described",
            { decoder in try Self.described(ArchivistAcceptCasesDescribed(from: decoder)) }
          ),
          ("refused", { decoder in try Self.refused(ArchivistAcceptCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .given(let value): try value.encode(to: encoder)
      case .described(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `archivist_accept_cases`.
  public struct ArchivistAcceptCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let representations: [ArchivistAcceptCasesRepresentationsItem]
    public let accept: [String]
    public let answer: ArchivistAcceptCasesAnswer
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "representations", "accept", "answer"],
        in: "ProtocolData.ArchivistAcceptCasesCasesItem")
      self.why = try c.value("why")
      self.representations = try c.value("representations")
      self.accept = try c.value("accept")
      self.answer = try c.value("answer")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.representations, as: "representations")
      try c.encode(self.accept, as: "accept")
      try c.encode(self.answer, as: "answer")
    }
  }
  /// The table, as its schema's model `archivist_accept_cases` states it.
  public struct ArchivistAcceptCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ArchivistAcceptCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ArchivistAcceptCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `asked` of the model `archivist_ask_cases`.
  public struct ArchivistAskCasesAsked: Codable, Sendable, Hashable {
    public let operation: String
    public let userId: String
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["operation", "userId", "payload"], in: "ProtocolData.ArchivistAskCasesAsked")
      self.operation = try c.value("operation")
      self.userId = try c.value("userId")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.operation, as: "operation")
      try c.encode(self.userId, as: "userId")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `recorded_item` of the model `archivist_ask_cases`.
  public struct ArchivistAskCasesRecordedItem: Codable, Sendable, Hashable {
    public let type: String
    public let userId: String
    public let instrument: JSONValue?
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["type", "userId", "instrument", "payload"],
        in: "ProtocolData.ArchivistAskCasesRecordedItem")
      self.type = try c.value("type")
      self.userId = try c.value("userId")
      self.instrument = try c.ifPresent("instrument")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.type, as: "type")
      try c.encode(self.userId, as: "userId")
      try c.encodeIfPresent(self.instrument, as: "instrument")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `recorded` of the model `archivist_ask_cases`.
  public struct ArchivistAskCasesRecorded: Codable, Sendable, Hashable {
    public let recorded: [ArchivistAskCasesRecordedItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["recorded"], in: "ProtocolData.ArchivistAskCasesRecorded")
      self.recorded = try c.value("recorded")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.recorded, as: "recorded")
    }
  }
  /// `refused` of the model `archivist_ask_cases`.
  public struct ArchivistAskCasesRefused: Codable, Sendable, Hashable {
    public let refusal: String
    public let filled: [String: String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["refusal", "filled"], in: "ProtocolData.ArchivistAskCasesRefused")
      self.refusal = try c.value("refusal")
      self.filled = try c.value("filled")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.refusal, as: "refusal")
      try c.encode(self.filled, as: "filled")
    }
  }
  /// `comes_to` of the model `archivist_ask_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ArchivistAskCasesComesTo: Codable, Sendable, Hashable {
    case recorded(ArchivistAskCasesRecorded)
    case refused(ArchivistAskCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["recorded"], allowed: ["recorded"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["refusal", "filled"], allowed: ["refusal", "filled"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ArchivistAskCasesComesTo", members: Self.members,
        variants: [
          ("recorded", { decoder in try Self.recorded(ArchivistAskCasesRecorded(from: decoder)) }),
          ("refused", { decoder in try Self.refused(ArchivistAskCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .recorded(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `archivist_ask_cases`.
  public struct ArchivistAskCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let events: [JSONValue]
    public let asked: ArchivistAskCasesAsked
    public let comesTo: ArchivistAskCasesComesTo
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "events", "asked", "comesTo"], in: "ProtocolData.ArchivistAskCasesCasesItem")
      self.why = try c.value("why")
      self.events = try c.value("events")
      self.asked = try c.value("asked")
      self.comesTo = try c.value("comesTo")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.events, as: "events")
      try c.encode(self.asked, as: "asked")
      try c.encode(self.comesTo, as: "comesTo")
    }
  }
  /// The table, as its schema's model `archivist_ask_cases` states it.
  public struct ArchivistAskCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let resources: [JSONValue]
    public let cases: [ArchivistAskCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "resources", "cases"], in: "ProtocolData.ArchivistAskCasesTable")
      self.comment = try c.value("$comment")
      self.resources = try c.value("resources")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.resources, as: "resources")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `messages_item` of the model `archivist_conversation_file_cases`.
  public struct ArchivistConversationFileCasesMessagesItem: Codable, Sendable, Hashable {
    public let why: String
    public let conversationId: String
    public let turnId: String
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "conversationId", "turnId", "resourceId"],
        in: "ProtocolData.ArchivistConversationFileCasesMessagesItem")
      self.why = try c.value("why")
      self.conversationId = try c.value("conversationId")
      self.turnId = try c.value("turnId")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.turnId, as: "turnId")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// `given_text_kind` of the model `archivist_conversation_file_cases`.
  public enum ArchivistConversationFileCasesGivenTextKind: String, Codable, Sendable, CaseIterable {
    case instructions = "instructions"
    case toolDefinitions = "tool-definitions"
  }
  /// `given_item` of the model `archivist_conversation_file_cases`.
  public struct ArchivistConversationFileCasesGivenItem: Codable, Sendable, Hashable {
    public let why: String
    public let madeAs: ArchivistConversationFileCasesGivenTextKind
    public let sent: String
    public let kept: String
    public let name: String
    public let format: String
    public let contentChecksum: String
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "madeAs", "sent", "kept", "name", "format", "contentChecksum", "resourceId"],
        in: "ProtocolData.ArchivistConversationFileCasesGivenItem")
      self.why = try c.value("why")
      self.madeAs = try c.value("madeAs")
      self.sent = try c.value("sent")
      self.kept = try c.value("kept")
      self.name = try c.value("name")
      self.format = try c.value("format")
      self.contentChecksum = try c.value("contentChecksum")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.madeAs, as: "madeAs")
      try c.encode(self.sent, as: "sent")
      try c.encode(self.kept, as: "kept")
      try c.encode(self.name, as: "name")
      try c.encode(self.format, as: "format")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// The table, as its schema's model `archivist_conversation_file_cases` states it.
  public struct ArchivistConversationFileCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let messages: [ArchivistConversationFileCasesMessagesItem]
    public let given: [ArchivistConversationFileCasesGivenItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "messages", "given"], in: "ProtocolData.ArchivistConversationFileCasesTable")
      self.comment = try c.value("$comment")
      self.messages = try c.value("messages")
      self.given = try c.value("given")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.messages, as: "messages")
      try c.encode(self.given, as: "given")
    }
  }
  /// `view` of the model `archivist_event_rule_cases`.
  public struct ArchivistEventRuleCasesView: Codable, Sendable, Hashable {
    public let view: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["view"], in: "ProtocolData.ArchivistEventRuleCasesView")
      self.view = try c.value("view")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.view, as: "view")
    }
  }
  /// `vocabulary` of the model `archivist_event_rule_cases`.
  public struct ArchivistEventRuleCasesVocabulary: Codable, Sendable, Hashable {
    public let entityTypes: JSONValue
    public let tagSchemas: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["entityTypes", "tagSchemas"], in: "ProtocolData.ArchivistEventRuleCasesVocabulary")
      self.entityTypes = try c.value("entityTypes")
      self.tagSchemas = try c.value("tagSchemas")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.tagSchemas, as: "tagSchemas")
    }
  }
  /// `conversation` of the model `archivist_event_rule_cases`.
  public struct ArchivistEventRuleCasesConversation: Codable, Sendable, Hashable {
    public let conversation: JSONValue
    public let runs: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["conversation", "runs"], in: "ProtocolData.ArchivistEventRuleCasesConversation")
      self.conversation = try c.value("conversation")
      self.runs = try c.value("runs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.conversation, as: "conversation")
      try c.encode(self.runs, as: "runs")
    }
  }
  /// `misfit` of the model `archivist_event_rule_cases`.
  public struct ArchivistEventRuleCasesMisfit: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["doesNotFit"], in: "ProtocolData.ArchivistEventRuleCasesMisfit")
      try c.fixed("doesNotFit", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "doesNotFit")
    }
  }
  /// `comes_to` of the model `archivist_event_rule_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ArchivistEventRuleCasesComesTo: Codable, Sendable, Hashable {
    case view(ArchivistEventRuleCasesView)
    case vocabulary(ArchivistEventRuleCasesVocabulary)
    case conversation(ArchivistEventRuleCasesConversation)
    case misfit(ArchivistEventRuleCasesMisfit)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .object, required: ["view"], allowed: ["view"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["entityTypes", "tagSchemas"],
          allowed: ["entityTypes", "tagSchemas"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["conversation", "runs"], allowed: ["conversation", "runs"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["doesNotFit"], allowed: ["doesNotFit"],
          fixed: [.init(property: "doesNotFit", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ArchivistEventRuleCasesComesTo", members: Self.members,
        variants: [
          ("view", { decoder in try Self.view(ArchivistEventRuleCasesView(from: decoder)) }),
          (
            "vocabulary",
            { decoder in try Self.vocabulary(ArchivistEventRuleCasesVocabulary(from: decoder)) }
          ),
          (
            "conversation",
            { decoder in try Self.conversation(ArchivistEventRuleCasesConversation(from: decoder)) }
          ),
          ("misfit", { decoder in try Self.misfit(ArchivistEventRuleCasesMisfit(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .view(let value): try value.encode(to: encoder)
      case .vocabulary(let value): try value.encode(to: encoder)
      case .conversation(let value): try value.encode(to: encoder)
      case .misfit(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `archivist_event_rule_cases`.
  public struct ArchivistEventRuleCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let events: [JSONValue]
    public let comesTo: ArchivistEventRuleCasesComesTo
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "events", "comesTo"], in: "ProtocolData.ArchivistEventRuleCasesCasesItem")
      self.why = try c.value("why")
      self.events = try c.value("events")
      self.comesTo = try c.value("comesTo")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.events, as: "events")
      try c.encode(self.comesTo, as: "comesTo")
    }
  }
  /// The table, as its schema's model `archivist_event_rule_cases` states it.
  public struct ArchivistEventRuleCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ArchivistEventRuleCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ArchivistEventRuleCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `content_item` of the model `archivist_example_cases`.
  public struct ArchivistExampleCasesContentItem: Codable, Sendable, Hashable {
    public let path: String
    public let text: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["path", "text"], in: "ProtocolData.ArchivistExampleCasesContentItem")
      self.path = try c.value("path")
      self.text = try c.value("text")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.path, as: "path")
      try c.encode(self.text, as: "text")
    }
  }
  /// `files_item` of the model `archivist_example_cases`.
  public struct ArchivistExampleCasesFilesItem: Codable, Sendable, Hashable {
    public let path: String
    public let text: String
    public let value: JSONValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["path", "text", "value"], in: "ProtocolData.ArchivistExampleCasesFilesItem")
      self.path = try c.value("path")
      self.text = try c.value("text")
      self.value = try c.ifPresent("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.path, as: "path")
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.value, as: "value")
    }
  }
  /// `derived_item` of the model `archivist_example_cases`.
  public struct ArchivistExampleCasesDerivedItem: Codable, Sendable, Hashable {
    public let path: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["path", "value"], in: "ProtocolData.ArchivistExampleCasesDerivedItem")
      self.path = try c.value("path")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.path, as: "path")
      try c.encode(self.value, as: "value")
    }
  }
  /// `conversations_item` of the model `archivist_example_cases`.
  public struct ArchivistExampleCasesConversationsItem: Codable, Sendable, Hashable {
    public let conversation: JSONValue
    public let runs: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["conversation", "runs"], in: "ProtocolData.ArchivistExampleCasesConversationsItem")
      self.conversation = try c.value("conversation")
      self.runs = try c.value("runs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.conversation, as: "conversation")
      try c.encode(self.runs, as: "runs")
    }
  }
  /// `cases_item` of the model `archivist_example_cases`.
  public struct ArchivistExampleCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let content: [ArchivistExampleCasesContentItem]
    public let files: [ArchivistExampleCasesFilesItem]
    public let derived: [ArchivistExampleCasesDerivedItem]
    public let conversations: [ArchivistExampleCasesConversationsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "content", "files", "derived", "conversations"],
        in: "ProtocolData.ArchivistExampleCasesCasesItem")
      self.why = try c.value("why")
      self.content = try c.value("content")
      self.files = try c.value("files")
      self.derived = try c.value("derived")
      self.conversations = try c.value("conversations")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.content, as: "content")
      try c.encode(self.files, as: "files")
      try c.encode(self.derived, as: "derived")
      try c.encode(self.conversations, as: "conversations")
    }
  }
  /// The table, as its schema's model `archivist_example_cases` states it.
  public struct ArchivistExampleCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ArchivistExampleCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ArchivistExampleCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `archivist_ask_cases_asked` of the model `archivist_lean_ask_cases`.
  public struct ArchivistLeanAskCasesArchivistAskCasesAsked: Codable, Sendable, Hashable {
    public let operation: String
    public let userId: String
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["operation", "userId", "payload"],
        in: "ProtocolData.ArchivistLeanAskCasesArchivistAskCasesAsked")
      self.operation = try c.value("operation")
      self.userId = try c.value("userId")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.operation, as: "operation")
      try c.encode(self.userId, as: "userId")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `archivist_ask_cases_recorded_item` of the model `archivist_lean_ask_cases`.
  public struct ArchivistLeanAskCasesArchivistAskCasesRecordedItem: Codable, Sendable, Hashable {
    public let type: String
    public let userId: String
    public let instrument: JSONValue?
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["type", "userId", "instrument", "payload"],
        in: "ProtocolData.ArchivistLeanAskCasesArchivistAskCasesRecordedItem")
      self.type = try c.value("type")
      self.userId = try c.value("userId")
      self.instrument = try c.ifPresent("instrument")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.type, as: "type")
      try c.encode(self.userId, as: "userId")
      try c.encodeIfPresent(self.instrument, as: "instrument")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `recorded` of the model `archivist_lean_ask_cases`.
  public struct ArchivistLeanAskCasesRecorded: Codable, Sendable, Hashable {
    public let recorded: [ArchivistLeanAskCasesArchivistAskCasesRecordedItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["recorded"], in: "ProtocolData.ArchivistLeanAskCasesRecorded")
      self.recorded = try c.value("recorded")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.recorded, as: "recorded")
    }
  }
  /// `refused` of the model `archivist_lean_ask_cases`.
  public struct ArchivistLeanAskCasesRefused: Codable, Sendable, Hashable {
    public let refusal: String
    public let filled: [String: String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["refusal", "filled"], in: "ProtocolData.ArchivistLeanAskCasesRefused")
      self.refusal = try c.value("refusal")
      self.filled = try c.value("filled")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.refusal, as: "refusal")
      try c.encode(self.filled, as: "filled")
    }
  }
  /// `archivist_ask_cases_comes_to` of the model `archivist_lean_ask_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ArchivistLeanAskCasesArchivistAskCasesComesTo: Codable, Sendable, Hashable {
    case recorded(ArchivistLeanAskCasesRecorded)
    case refused(ArchivistLeanAskCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["recorded"], allowed: ["recorded"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["refusal", "filled"], allowed: ["refusal", "filled"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ArchivistLeanAskCasesArchivistAskCasesComesTo",
        members: Self.members,
        variants: [
          (
            "recorded",
            { decoder in try Self.recorded(ArchivistLeanAskCasesRecorded(from: decoder)) }
          ),
          ("refused", { decoder in try Self.refused(ArchivistLeanAskCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .recorded(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `archivist_lean_ask_cases`.
  public struct ArchivistLeanAskCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let axioms: [String]
    public let events: [JSONValue]
    public let asked: ArchivistLeanAskCasesArchivistAskCasesAsked
    public let comesTo: ArchivistLeanAskCasesArchivistAskCasesComesTo
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "axioms", "events", "asked", "comesTo"],
        in: "ProtocolData.ArchivistLeanAskCasesCasesItem")
      self.why = try c.value("why")
      self.axioms = try c.value("axioms")
      self.events = try c.value("events")
      self.asked = try c.value("asked")
      self.comesTo = try c.value("comesTo")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.axioms, as: "axioms")
      try c.encode(self.events, as: "events")
      try c.encode(self.asked, as: "asked")
      try c.encode(self.comesTo, as: "comesTo")
    }
  }
  /// The table, as its schema's model `archivist_lean_ask_cases` states it.
  public struct ArchivistLeanAskCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ArchivistLeanAskCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ArchivistLeanAskCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `view` of the model `archivist_lean_event_rule_cases`.
  public struct ArchivistLeanEventRuleCasesView: Codable, Sendable, Hashable {
    public let view: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["view"], in: "ProtocolData.ArchivistLeanEventRuleCasesView")
      self.view = try c.value("view")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.view, as: "view")
    }
  }
  /// `vocabulary` of the model `archivist_lean_event_rule_cases`.
  public struct ArchivistLeanEventRuleCasesVocabulary: Codable, Sendable, Hashable {
    public let entityTypes: JSONValue
    public let tagSchemas: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["entityTypes", "tagSchemas"], in: "ProtocolData.ArchivistLeanEventRuleCasesVocabulary")
      self.entityTypes = try c.value("entityTypes")
      self.tagSchemas = try c.value("tagSchemas")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.tagSchemas, as: "tagSchemas")
    }
  }
  /// `conversation` of the model `archivist_lean_event_rule_cases`.
  public struct ArchivistLeanEventRuleCasesConversation: Codable, Sendable, Hashable {
    public let conversation: JSONValue
    public let runs: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["conversation", "runs"], in: "ProtocolData.ArchivistLeanEventRuleCasesConversation")
      self.conversation = try c.value("conversation")
      self.runs = try c.value("runs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.conversation, as: "conversation")
      try c.encode(self.runs, as: "runs")
    }
  }
  /// `misfit` of the model `archivist_lean_event_rule_cases`.
  public struct ArchivistLeanEventRuleCasesMisfit: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["doesNotFit"], in: "ProtocolData.ArchivistLeanEventRuleCasesMisfit")
      try c.fixed("doesNotFit", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "doesNotFit")
    }
  }
  /// `archivist_event_rule_cases_comes_to` of the model `archivist_lean_event_rule_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo: Codable, Sendable,
    Hashable
  {
    case view(ArchivistLeanEventRuleCasesView)
    case vocabulary(ArchivistLeanEventRuleCasesVocabulary)
    case conversation(ArchivistLeanEventRuleCasesConversation)
    case misfit(ArchivistLeanEventRuleCasesMisfit)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .object, required: ["view"], allowed: ["view"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["entityTypes", "tagSchemas"],
          allowed: ["entityTypes", "tagSchemas"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["conversation", "runs"], allowed: ["conversation", "runs"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["doesNotFit"], allowed: ["doesNotFit"],
          fixed: [.init(property: "doesNotFit", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder,
        union: "ProtocolData.ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo",
        members: Self.members,
        variants: [
          ("view", { decoder in try Self.view(ArchivistLeanEventRuleCasesView(from: decoder)) }),
          (
            "vocabulary",
            { decoder in try Self.vocabulary(ArchivistLeanEventRuleCasesVocabulary(from: decoder)) }
          ),
          (
            "conversation",
            { decoder in
              try Self.conversation(ArchivistLeanEventRuleCasesConversation(from: decoder))
            }
          ),
          (
            "misfit",
            { decoder in try Self.misfit(ArchivistLeanEventRuleCasesMisfit(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .view(let value): try value.encode(to: encoder)
      case .vocabulary(let value): try value.encode(to: encoder)
      case .conversation(let value): try value.encode(to: encoder)
      case .misfit(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `archivist_lean_event_rule_cases`.
  public struct ArchivistLeanEventRuleCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let axioms: [String]
    public let events: [JSONValue]
    public let comesTo: ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "axioms", "events", "comesTo"],
        in: "ProtocolData.ArchivistLeanEventRuleCasesCasesItem")
      self.why = try c.value("why")
      self.axioms = try c.value("axioms")
      self.events = try c.value("events")
      self.comesTo = try c.value("comesTo")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.axioms, as: "axioms")
      try c.encode(self.events, as: "events")
      try c.encode(self.comesTo, as: "comesTo")
    }
  }
  /// The table, as its schema's model `archivist_lean_event_rule_cases` states it.
  public struct ArchivistLeanEventRuleCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ArchivistLeanEventRuleCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cases"], in: "ProtocolData.ArchivistLeanEventRuleCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `archivist_shard_cases`.
  public struct ArchivistShardCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let key: String
    public let shard: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "key", "shard"], in: "ProtocolData.ArchivistShardCasesCasesItem")
      self.why = try c.value("why")
      self.key = try c.value("key")
      self.shard = try c.value("shard")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.key, as: "key")
      try c.encode(self.shard, as: "shard")
    }
  }
  /// The table, as its schema's model `archivist_shard_cases` states it.
  public struct ArchivistShardCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ArchivistShardCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ArchivistShardCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `operation_name` of the model `bus_answer_cases`.
  public enum BusAnswerCasesOperationName: String, Codable, Sendable, CaseIterable {
    case bindUpdateBody = "bind:update-body"
    case browseResourceRequested = "browse:resource-requested"
    case browseResourcesRequested = "browse:resources-requested"
    case browseAnnotationRequested = "browse:annotation-requested"
    case browseAnnotationHistoryRequested = "browse:annotation-history-requested"
    case browseEventsRequested = "browse:events-requested"
    case browseEntityTypesRequested = "browse:entity-types-requested"
    case browseTagSchemasRequested = "browse:tag-schemas-requested"
    case browseEnginesRequested = "browse:engines-requested"
    case browseProfilesRequested = "browse:profiles-requested"
    case browseKbRequested = "browse:kb-requested"
    case browseDirectoryRequested = "browse:directory-requested"
    case browseConversationsRequested = "browse:conversations-requested"
    case frameAddEntityType = "frame:add-entity-type"
    case frameAddTagSchema = "frame:add-tag-schema"
    case gatherRequested = "gather:requested"
    case gatherResourceRequested = "gather:resource-requested"
    case gatherSummaryRequested = "gather:summary-requested"
    case gatherReferencedByRequested = "gather:referenced-by-requested"
    case gatherLimitsRequested = "gather:limits-requested"
    case jobCreate = "job:create"
    case jobAsk = "job:ask"
    case jobStatusRequested = "job:status-requested"
    case jobListRequested = "job:list-requested"
    case jobTake = "job:take"
    case jobClaim = "job:claim"
    case jobSettle = "job:settle"
    case jobCancelRequested = "job:cancel-requested"
    case jobRegisterWorkers = "job:register-workers"
    case jobWorkersRequested = "job:workers-requested"
    case jobAppend = "job:append"
    case conversationStartRun = "conversation:start-run"
    case conversationCallTools = "conversation:call-tools"
    case conversationReturnTool = "conversation:return-tool"
    case conversationEndRun = "conversation:end-run"
    case markCreateRequest = "mark:create-request"
    case markCommit = "mark:commit"
    case markDelete = "mark:delete"
    case markArchive = "mark:archive"
    case markUnarchive = "mark:unarchive"
    case markUpdateEntityTypes = "mark:update-entity-types"
    case markNameConversation = "mark:name-conversation"
    case matchSearchRequested = "match:search-requested"
    case matchResourcesRequested = "match:resources-requested"
    case matchLimitsRequested = "match:limits-requested"
    case weaveRebuild = "weave:rebuild"
    case yieldCreate = "yield:create"
    case yieldClonePersist = "yield:clone-persist"
    case yieldUpdate = "yield:update"
    case yieldCloneCreate = "yield:clone-create"
    case yieldCloneResourceRequested = "yield:clone-resource-requested"
    case yieldCloneTokenRequested = "yield:clone-token-requested"
    case yieldAddTurn = "yield:add-turn"
  }
  /// `bus_frame` of the model `bus_answer_cases`.
  public struct BusAnswerCasesBusFrame: Codable, Sendable, Hashable {
    public let channel: String
    public let correlationId: String?
    public let payload: JSONValue
    public let scope: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "correlationId", "payload", "scope"], in: "ProtocolData.BusAnswerCasesBusFrame")
      self.channel = try c.value("channel")
      self.correlationId = try c.ifPresent("correlationId")
      self.payload = try c.value("payload")
      self.scope = try c.ifPresent("scope")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encode(self.payload, as: "payload")
      try c.encodeIfPresent(self.scope, as: "scope")
    }
  }
  /// `answers` of the model `bus_answer_cases`.
  public struct BusAnswerCasesAnswers: Codable, Sendable, Hashable {
    public let answers: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["answers"], in: "ProtocolData.BusAnswerCasesAnswers")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `fails` of the model `bus_answer_cases`.
  public struct BusAnswerCasesFails: Codable, Sendable, Hashable {
    public let fails: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.BusAnswerCasesFails")
      self.fails = try c.value("fails")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.fails, as: "fails")
    }
  }
  /// `raises` of the model `bus_answer_cases`.
  public struct BusAnswerCasesRaises: Codable, Sendable, Hashable {
    public let raises: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["raises"], in: "ProtocolData.BusAnswerCasesRaises")
      self.raises = try c.value("raises")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.raises, as: "raises")
    }
  }
  /// `handled` of the model `bus_answer_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum BusAnswerCasesHandled: Codable, Sendable, Hashable {
    case answers(BusAnswerCasesAnswers)
    case fails(BusAnswerCasesFails)
    case raises(BusAnswerCasesRaises)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["answers"], allowed: ["answers"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["raises"], allowed: ["raises"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.BusAnswerCasesHandled", members: Self.members,
        variants: [
          ("answers", { decoder in try Self.answers(BusAnswerCasesAnswers(from: decoder)) }),
          ("fails", { decoder in try Self.fails(BusAnswerCasesFails(from: decoder)) }),
          ("raises", { decoder in try Self.raises(BusAnswerCasesRaises(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      case .raises(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `bus_answer_cases`.
  public struct BusAnswerCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let operation: BusAnswerCasesOperationName
    public let frame: BusAnswerCasesBusFrame
    public let handled: BusAnswerCasesHandled?
    public let sends: BusAnswerCasesBusFrame?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "operation", "frame", "handled", "sends"],
        in: "ProtocolData.BusAnswerCasesCasesItem")
      self.why = try c.value("why")
      self.operation = try c.value("operation")
      self.frame = try c.value("frame")
      self.handled = try c.ifPresent("handled")
      self.sends = try c.value("sends")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.operation, as: "operation")
      try c.encode(self.frame, as: "frame")
      try c.encodeIfPresent(self.handled, as: "handled")
      try c.encode(self.sends, as: "sends")
    }
  }
  /// The table, as its schema's model `bus_answer_cases` states it.
  public struct BusAnswerCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [BusAnswerCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.BusAnswerCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `bus_frame` of the model `bus_event_id_cases`.
  public struct BusEventIdCasesBusFrame: Codable, Sendable, Hashable {
    public let channel: String
    public let correlationId: String?
    public let payload: JSONValue
    public let scope: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "correlationId", "payload", "scope"], in: "ProtocolData.BusEventIdCasesBusFrame"
      )
      self.channel = try c.value("channel")
      self.correlationId = try c.ifPresent("correlationId")
      self.payload = try c.value("payload")
      self.scope = try c.ifPresent("scope")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encode(self.payload, as: "payload")
      try c.encodeIfPresent(self.scope, as: "scope")
    }
  }
  /// `persisted` of the model `bus_event_id_cases`.
  public struct BusEventIdCasesPersisted: Codable, Sendable, Hashable {
    public let persisted: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["persisted"], in: "ProtocolData.BusEventIdCasesPersisted")
      self.persisted = try c.value("persisted")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.persisted, as: "persisted")
    }
  }
  /// `reply` of the model `bus_event_id_cases`.
  public struct BusEventIdCasesReply: Codable, Sendable, Hashable {
    public let reply: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["reply"], in: "ProtocolData.BusEventIdCasesReply")
      self.reply = try c.value("reply")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.reply, as: "reply")
    }
  }
  /// `ephemeral` of the model `bus_event_id_cases`.
  public struct BusEventIdCasesEphemeral: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["ephemeral"], in: "ProtocolData.BusEventIdCasesEphemeral")
      try c.fixed("ephemeral", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "ephemeral")
    }
  }
  /// `id` of the model `bus_event_id_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum BusEventIdCasesId: Codable, Sendable, Hashable {
    case persisted(BusEventIdCasesPersisted)
    case reply(BusEventIdCasesReply)
    case ephemeral(BusEventIdCasesEphemeral)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["persisted"], allowed: ["persisted"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["reply"], allowed: ["reply"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["ephemeral"], allowed: ["ephemeral"],
          fixed: [.init(property: "ephemeral", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.BusEventIdCasesId", members: Self.members,
        variants: [
          ("persisted", { decoder in try Self.persisted(BusEventIdCasesPersisted(from: decoder)) }),
          ("reply", { decoder in try Self.reply(BusEventIdCasesReply(from: decoder)) }),
          ("ephemeral", { decoder in try Self.ephemeral(BusEventIdCasesEphemeral(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .persisted(let value): try value.encode(to: encoder)
      case .reply(let value): try value.encode(to: encoder)
      case .ephemeral(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `bus_event_id_cases`.
  public struct BusEventIdCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let frame: BusEventIdCasesBusFrame
    public let id: BusEventIdCasesId
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "frame", "id"], in: "ProtocolData.BusEventIdCasesCasesItem")
      self.why = try c.value("why")
      self.frame = try c.value("frame")
      self.id = try c.value("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.frame, as: "frame")
      try c.encode(self.id, as: "id")
    }
  }
  /// The table, as its schema's model `bus_event_id_cases` states it.
  public struct BusEventIdCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [BusEventIdCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.BusEventIdCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `bus_frame` of the model `bus_frame_cases`.
  public struct BusFrameCasesBusFrame: Codable, Sendable, Hashable {
    public let channel: String
    public let correlationId: String?
    public let payload: JSONValue
    public let scope: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "correlationId", "payload", "scope"], in: "ProtocolData.BusFrameCasesBusFrame")
      self.channel = try c.value("channel")
      self.correlationId = try c.ifPresent("correlationId")
      self.payload = try c.value("payload")
      self.scope = try c.ifPresent("scope")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encode(self.payload, as: "payload")
      try c.encodeIfPresent(self.scope, as: "scope")
    }
  }
  /// `delivered` of the model `bus_frame_cases`.
  public struct BusFrameCasesDelivered: Codable, Sendable, Hashable {
    public let why: String
    public let frame: BusFrameCasesBusFrame
    public let read: JSONValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "frame", "read"], in: "ProtocolData.BusFrameCasesDelivered")
      self.why = try c.value("why")
      self.frame = try c.value("frame")
      self.read = try c.ifPresent("read")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.frame, as: "frame")
      try c.encodeIfPresent(self.read, as: "read")
    }
  }
  /// `frame_refusal_reason` of the model `bus_frame_cases`.
  public enum BusFrameCasesFrameRefusalReason: String, Codable, Sendable, CaseIterable {
    case lacks = "lacks"
    case malformed = "malformed"
  }
  /// `told` of the model `bus_frame_cases`.
  public enum BusFrameCasesTold: String, Codable, Sendable, CaseIterable {
    case readers = "readers"
    case failureReport = "failure-report"
  }
  /// `payload` of the model `bus_frame_cases`.
  public enum BusFrameCasesPayload: String, Codable, Sendable, CaseIterable {
    case asItCame = "as it came"
    case none = "none"
  }
  /// `request` of the model `bus_frame_cases`.
  public enum BusFrameCasesRequest: String, Codable, Sendable, CaseIterable {
    case fails = "fails"
    case waits = "waits"
  }
  /// `frame_refused` of the model `bus_frame_cases`.
  public struct BusFrameCasesFrameRefused: Codable, Sendable, Hashable {
    public let why: String
    public let frame: JSONValue
    public let member: String
    public let reason: BusFrameCasesFrameRefusalReason
    public let told: BusFrameCasesTold
    public let payload: BusFrameCasesPayload
    public let correlationId: String?
    public let request: BusFrameCasesRequest?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "frame", "refused", "member", "reason", "told", "payload", "correlationId",
          "request",
        ], in: "ProtocolData.BusFrameCasesFrameRefused")
      self.why = try c.value("why")
      self.frame = try c.value("frame")
      try c.fixed("refused", true)
      self.member = try c.value("member")
      self.reason = try c.value("reason")
      self.told = try c.value("told")
      self.payload = try c.value("payload")
      self.correlationId = try c.ifPresent("correlationId")
      self.request = try c.ifPresent("request")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.frame, as: "frame")
      try c.encode(true, as: "refused")
      try c.encode(self.member, as: "member")
      try c.encode(self.reason, as: "reason")
      try c.encode(self.told, as: "told")
      try c.encode(self.payload, as: "payload")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encodeIfPresent(self.request, as: "request")
    }
  }
  /// `line_refused` of the model `bus_frame_cases`.
  public struct BusFrameCasesLineRefused: Codable, Sendable, Hashable {
    public let why: String
    public let data: String
    public let member: String
    public let reason: BusFrameCasesFrameRefusalReason
    public let told: BusFrameCasesTold
    public let correlationId: String?
    public let request: BusFrameCasesRequest?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "data", "refused", "member", "reason", "told", "payload", "correlationId",
          "request",
        ], in: "ProtocolData.BusFrameCasesLineRefused")
      self.why = try c.value("why")
      self.data = try c.value("data")
      try c.fixed("refused", true)
      self.member = try c.value("member")
      self.reason = try c.value("reason")
      self.told = try c.value("told")
      try c.fixed("payload", "none")
      self.correlationId = try c.ifPresent("correlationId")
      self.request = try c.ifPresent("request")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.data, as: "data")
      try c.encode(true, as: "refused")
      try c.encode(self.member, as: "member")
      try c.encode(self.reason, as: "reason")
      try c.encode(self.told, as: "told")
      try c.encode("none", as: "payload")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encodeIfPresent(self.request, as: "request")
    }
  }
  /// `cases_item` of the model `bus_frame_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum BusFrameCasesCasesItem: Codable, Sendable, Hashable {
    case delivered(BusFrameCasesDelivered)
    case frameRefused(BusFrameCasesFrameRefused)
    case lineRefused(BusFrameCasesLineRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "frame"], allowed: ["why", "frame", "read"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["why", "frame", "refused", "member", "reason", "told", "payload"],
          allowed: [
            "why", "frame", "refused", "member", "reason", "told", "payload", "correlationId",
            "request",
          ], fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["why", "data", "refused", "member", "reason", "told", "payload"],
          allowed: [
            "why", "data", "refused", "member", "reason", "told", "payload", "correlationId",
            "request",
          ],
          fixed: [
            .init(property: "refused", values: [.boolean(true)]),
            .init(property: "payload", values: [.text("none")]),
          ], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.BusFrameCasesCasesItem", members: Self.members,
        variants: [
          ("delivered", { decoder in try Self.delivered(BusFrameCasesDelivered(from: decoder)) }),
          (
            "frameRefused",
            { decoder in try Self.frameRefused(BusFrameCasesFrameRefused(from: decoder)) }
          ),
          (
            "lineRefused",
            { decoder in try Self.lineRefused(BusFrameCasesLineRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .delivered(let value): try value.encode(to: encoder)
      case .frameRefused(let value): try value.encode(to: encoder)
      case .lineRefused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `bus_frame_cases` states it.
  public struct BusFrameCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [BusFrameCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.BusFrameCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `bus_log_cases`.
  public struct BusLogCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let channel: String?
    public let payload: [String: JSONValue]
    public let shown: [String: JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "channel", "payload", "shown"], in: "ProtocolData.BusLogCasesCasesItem")
      self.why = try c.value("why")
      self.channel = try c.ifPresent("channel")
      self.payload = try c.value("payload")
      self.shown = try c.value("shown")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encodeIfPresent(self.channel, as: "channel")
      try c.encode(self.payload, as: "payload")
      try c.encode(self.shown, as: "shown")
    }
  }
  /// The table, as its schema's model `bus_log_cases` states it.
  public struct BusLogCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let names: [String]
    public let cases: [BusLogCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "names", "cases"], in: "ProtocolData.BusLogCasesTable")
      self.comment = try c.value("$comment")
      self.names = try c.value("names")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.names, as: "names")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `channel_order` of the model `bus_registry`.
  public struct BusRegistryChannelOrder: Codable, Sendable, Hashable {
    public let eventMap: [String]
    public let schemas: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["eventMap", "schemas"], in: "ProtocolData.BusRegistryChannelOrder")
      self.eventMap = try c.value("eventMap")
      self.schemas = try c.value("schemas")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.eventMap, as: "eventMap")
      try c.encode(self.schemas, as: "schemas")
    }
  }
  /// `section` of the model `bus_registry`.
  public struct BusRegistrySection: Codable, Sendable, Hashable {
    public let section: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["section"], in: "ProtocolData.BusRegistrySection")
      self.section = try c.value("section")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.section, as: "section")
    }
  }
  /// `object_` of the model `bus_registry`.
  public struct BusRegistryObject: Codable, Sendable, Hashable {
    public let items: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["items"], in: "ProtocolData.BusRegistryObject")
      self.items = try c.value("items")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.items, as: "items")
    }
  }
  /// `event_name_item` of the model `bus_registry`: one of its members, read as the one UnionSignature finds.
  public indirect enum BusRegistryEventNameItem: Codable, Sendable, Hashable {
    case string(String)
    case object(BusRegistryObject)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["items"], allowed: ["items"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.BusRegistryEventNameItem", members: Self.members,
        variants: [
          ("string", { decoder in try Self.string(String(from: decoder)) }),
          ("object", { decoder in try Self.object(BusRegistryObject(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .string(let value): try value.encode(to: encoder)
      case .object(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `comment` of the model `bus_registry`.
  public struct BusRegistryComment: Codable, Sendable, Hashable {
    public let comment: [BusRegistryEventNameItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["comment"], in: "ProtocolData.BusRegistryComment")
      self.comment = try c.value("comment")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "comment")
    }
  }
  /// `doc` of the model `bus_registry`.
  public struct BusRegistryDoc: Codable, Sendable, Hashable {
    public let doc: [BusRegistryEventNameItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["doc"], in: "ProtocolData.BusRegistryDoc")
      self.doc = try c.value("doc")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.doc, as: "doc")
    }
  }
  /// `lead_item` of the model `bus_registry`: one of its members, read as the one UnionSignature finds.
  public indirect enum BusRegistryLeadItem: Codable, Sendable, Hashable {
    case string
    case section(BusRegistrySection)
    case comment(BusRegistryComment)
    case doc(BusRegistryDoc)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: [.text("")])
      ],
      [
        UnionSignature(
          kind: .object, required: ["section"], allowed: ["section"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["comment"], allowed: ["comment"], fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .object, required: ["doc"], allowed: ["doc"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.BusRegistryLeadItem", members: Self.members,
        variants: [
          ("string", { _ in Self.string }),
          ("section", { decoder in try Self.section(BusRegistrySection(from: decoder)) }),
          ("comment", { decoder in try Self.comment(BusRegistryComment(from: decoder)) }),
          ("doc", { decoder in try Self.doc(BusRegistryDoc(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .string:
        var c = encoder.singleValueContainer()
        try c.encode("")
      case .section(let value): try value.encode(to: encoder)
      case .comment(let value): try value.encode(to: encoder)
      case .doc(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `docs` of the model `bus_registry`.
  public struct BusRegistryDocs: Codable, Sendable, Hashable {
    public let lead: [BusRegistryLeadItem]
    public let trailing: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["lead", "trailing"], in: "ProtocolData.BusRegistryDocs")
      self.lead = try c.value("lead")
      self.trailing = try c.value("trailing")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.lead, as: "lead")
      try c.encode(self.trailing, as: "trailing")
    }
  }
  /// `schema` of the model `bus_registry`.
  public struct BusRegistrySchema: Codable, Sendable, Hashable {
    public let channel: String
    public let schema: String
    public let validate: String?
    public let docs: BusRegistryDocs
    public let schemaDocs: BusRegistryDocs
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "shape", "schema", "validate", "docs", "schemaDocs"],
        in: "ProtocolData.BusRegistrySchema")
      self.channel = try c.value("channel")
      try c.fixed("shape", "schema")
      self.schema = try c.value("schema")
      self.validate = try c.value("validate")
      self.docs = try c.value("docs")
      self.schemaDocs = try c.value("schemaDocs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encode("schema", as: "shape")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.validate, as: "validate")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.schemaDocs, as: "schemaDocs")
    }
  }
  /// `envelope` of the model `bus_registry`.
  public struct BusRegistryEnvelope: Codable, Sendable, Hashable {
    public let channel: String
    public let schema: String
    public let validate: String?
    public let docs: BusRegistryDocs
    public let schemaDocs: BusRegistryDocs
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "shape", "schema", "validate", "docs", "schemaDocs"],
        in: "ProtocolData.BusRegistryEnvelope")
      self.channel = try c.value("channel")
      try c.fixed("shape", "envelope")
      self.schema = try c.value("schema")
      self.validate = try c.value("validate")
      self.docs = try c.value("docs")
      self.schemaDocs = try c.value("schemaDocs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encode("envelope", as: "shape")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.validate, as: "validate")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.schemaDocs, as: "schemaDocs")
    }
  }
  /// `kind` of the model `bus_registry`.
  public enum BusRegistryKind: String, Codable, Sendable, CaseIterable {
    case resource = "resource"
    case vocabulary = "vocabulary"
    case principal = "principal"
    case conversation = "conversation"
  }
  /// `stream` of the model `bus_registry`.
  public struct BusRegistryStream: Codable, Sendable, Hashable {
    public let kind: BusRegistryKind
    public let namedBy: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind", "namedBy"], in: "ProtocolData.BusRegistryStream")
      self.kind = try c.value("kind")
      self.namedBy = try c.ifPresent("namedBy")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.kind, as: "kind")
      try c.encodeIfPresent(self.namedBy, as: "namedBy")
    }
  }
  /// `stored_event` of the model `bus_registry`.
  public struct BusRegistryStoredEvent: Codable, Sendable, Hashable {
    public let channel: String
    public let event: String
    public let payload: String
    public let enriched: Bool
    public let stream: BusRegistryStream
    public let validate: String?
    public let docs: BusRegistryDocs
    public let schemaDocs: BusRegistryDocs
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "channel", "shape", "event", "payload", "enriched", "stream", "validate", "docs",
          "schemaDocs",
        ], in: "ProtocolData.BusRegistryStoredEvent")
      self.channel = try c.value("channel")
      try c.fixed("shape", "storedEvent")
      self.event = try c.value("event")
      self.payload = try c.value("payload")
      self.enriched = try c.statesFixed("enriched", true)
      self.stream = try c.value("stream")
      self.validate = try c.value("validate")
      self.docs = try c.value("docs")
      self.schemaDocs = try c.value("schemaDocs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encode("storedEvent", as: "shape")
      try c.encode(self.event, as: "event")
      try c.encode(self.payload, as: "payload")
      if self.enriched { try c.encode(true, as: "enriched") }
      try c.encode(self.stream, as: "stream")
      try c.encode(self.validate, as: "validate")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.schemaDocs, as: "schemaDocs")
    }
  }
  /// `void` of the model `bus_registry`.
  public struct BusRegistryVoid: Codable, Sendable, Hashable {
    public let channel: String
    public let validate: String?
    public let docs: BusRegistryDocs
    public let schemaDocs: BusRegistryDocs
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "shape", "validate", "docs", "schemaDocs"], in: "ProtocolData.BusRegistryVoid")
      self.channel = try c.value("channel")
      try c.fixed("shape", "void")
      self.validate = try c.value("validate")
      self.docs = try c.value("docs")
      self.schemaDocs = try c.value("schemaDocs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encode("void", as: "shape")
      try c.encode(self.validate, as: "validate")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.schemaDocs, as: "schemaDocs")
    }
  }
  /// `empty` of the model `bus_registry`.
  public struct BusRegistryEmpty: Codable, Sendable, Hashable {
    public let channel: String
    public let validate: String?
    public let docs: BusRegistryDocs
    public let schemaDocs: BusRegistryDocs
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "shape", "validate", "docs", "schemaDocs"], in: "ProtocolData.BusRegistryEmpty")
      self.channel = try c.value("channel")
      try c.fixed("shape", "empty")
      self.validate = try c.value("validate")
      self.docs = try c.value("docs")
      self.schemaDocs = try c.value("schemaDocs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encode("empty", as: "shape")
      try c.encode(self.validate, as: "validate")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.schemaDocs, as: "schemaDocs")
    }
  }
  /// `channels_item` of the model `bus_registry`: one of its members, read as the one UnionSignature finds.
  public indirect enum BusRegistryChannelsItem: Codable, Sendable, Hashable {
    case schema(BusRegistrySchema)
    case envelope(BusRegistryEnvelope)
    case storedEvent(BusRegistryStoredEvent)
    case void(BusRegistryVoid)
    case empty(BusRegistryEmpty)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: ["channel", "shape", "schema", "validate", "docs", "schemaDocs"],
          allowed: ["channel", "shape", "schema", "validate", "docs", "schemaDocs"],
          fixed: [.init(property: "shape", values: [.text("schema")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["channel", "shape", "schema", "validate", "docs", "schemaDocs"],
          allowed: ["channel", "shape", "schema", "validate", "docs", "schemaDocs"],
          fixed: [.init(property: "shape", values: [.text("envelope")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: [
            "channel", "shape", "event", "payload", "stream", "validate", "docs", "schemaDocs",
          ],
          allowed: [
            "channel", "shape", "event", "payload", "enriched", "stream", "validate", "docs",
            "schemaDocs",
          ],
          fixed: [
            .init(property: "shape", values: [.text("storedEvent")]),
            .init(property: "enriched", values: [.boolean(true)]),
          ], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["channel", "shape", "validate", "docs", "schemaDocs"],
          allowed: ["channel", "shape", "validate", "docs", "schemaDocs"],
          fixed: [.init(property: "shape", values: [.text("void")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["channel", "shape", "validate", "docs", "schemaDocs"],
          allowed: ["channel", "shape", "validate", "docs", "schemaDocs"],
          fixed: [.init(property: "shape", values: [.text("empty")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.BusRegistryChannelsItem", members: Self.members,
        variants: [
          ("schema", { decoder in try Self.schema(BusRegistrySchema(from: decoder)) }),
          ("envelope", { decoder in try Self.envelope(BusRegistryEnvelope(from: decoder)) }),
          (
            "storedEvent",
            { decoder in try Self.storedEvent(BusRegistryStoredEvent(from: decoder)) }
          ),
          ("void", { decoder in try Self.void(BusRegistryVoid(from: decoder)) }),
          ("empty", { decoder in try Self.empty(BusRegistryEmpty(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .schema(let value): try value.encode(to: encoder)
      case .envelope(let value): try value.encode(to: encoder)
      case .storedEvent(let value): try value.encode(to: encoder)
      case .void(let value): try value.encode(to: encoder)
      case .empty(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `service_telemetry_telemetry_services_item` of the model `bus_registry`.
  public enum BusRegistryServiceTelemetryTelemetryServicesItem: String, Codable, Sendable,
    CaseIterable
  {
    case archivist = "archivist"
    case dispatcher = "dispatcher"
    case gateway = "gateway"
    case librarian = "librarian"
    case smelter = "smelter"
    case weaver = "weaver"
    case worker = "worker"
  }
  /// `operations_item` of the model `bus_registry`.
  public struct BusRegistryOperationsItem: Codable, Sendable, Hashable {
    public let request: String
    public let result: String
    public let failure: String
    public let answeredBy: BusRegistryServiceTelemetryTelemetryServicesItem
    public let docs: BusRegistryDocs
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["request", "result", "failure", "answeredBy", "docs"],
        in: "ProtocolData.BusRegistryOperationsItem")
      self.request = try c.value("request")
      self.result = try c.value("result")
      self.failure = try c.value("failure")
      self.answeredBy = try c.value("answeredBy")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.request, as: "request")
      try c.encode(self.result, as: "result")
      try c.encode(self.failure, as: "failure")
      try c.encode(self.answeredBy, as: "answeredBy")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// `bus_registry_docs` of the model `bus_registry`.
  public struct BusRegistryBusRegistryDocs: Codable, Sendable, Hashable {
    public let eventName: [BusRegistryEventNameItem]
    public let enrichedEvents: [BusRegistryEventNameItem]
    public let channelSchemas: [BusRegistryEventNameItem]
    public let emittableChannel: [BusRegistryEventNameItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["eventName", "enrichedEvents", "channelSchemas", "emittableChannel"],
        in: "ProtocolData.BusRegistryBusRegistryDocs")
      self.eventName = try c.value("eventName")
      self.enrichedEvents = try c.value("enrichedEvents")
      self.channelSchemas = try c.value("channelSchemas")
      self.emittableChannel = try c.value("emittableChannel")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.eventName, as: "eventName")
      try c.encode(self.enrichedEvents, as: "enrichedEvents")
      try c.encode(self.channelSchemas, as: "channelSchemas")
      try c.encode(self.emittableChannel, as: "emittableChannel")
    }
  }
  /// `in_process` of the model `bus_registry`.
  public struct BusRegistryInProcess: Codable, Sendable, Hashable {
    public let doc: [BusRegistryEventNameItem]
    public let channels: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["doc", "channels"], in: "ProtocolData.BusRegistryInProcess")
      self.doc = try c.value("doc")
      self.channels = try c.value("channels")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.doc, as: "doc")
      try c.encode(self.channels, as: "channels")
    }
  }
  /// `bus_registry_kind` of the model `bus_registry`.
  public struct BusRegistryBusRegistryKind: Codable, Sendable, Hashable {
    public let doc: [BusRegistryEventNameItem]
    public let command: [String]
    public let event: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["doc", "command", "event"], in: "ProtocolData.BusRegistryBusRegistryKind")
      self.doc = try c.value("doc")
      self.command = try c.value("command")
      self.event = try c.value("event")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.doc, as: "doc")
      try c.encode(self.command, as: "command")
      try c.encode(self.event, as: "event")
    }
  }
  /// `audience` of the model `bus_registry`.
  public struct BusRegistryAudience: Codable, Sendable, Hashable {
    public let doc: [BusRegistryEventNameItem]
    public let everyone: [String]
    public let scoped: [String]
    public let declared: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["doc", "everyone", "scoped", "declared"], in: "ProtocolData.BusRegistryAudience")
      self.doc = try c.value("doc")
      self.everyone = try c.value("everyone")
      self.scoped = try c.value("scoped")
      self.declared = try c.value("declared")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.doc, as: "doc")
      try c.encode(self.everyone, as: "everyone")
      try c.encode(self.scoped, as: "scoped")
      try c.encode(self.declared, as: "declared")
    }
  }
  /// `effect_` of the model `bus_registry`.
  public struct BusRegistryEffect: Codable, Sendable, Hashable {
    public let doc: [BusRegistryEventNameItem]
    public let writes: [String]
    public let reads: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["doc", "writes", "reads"], in: "ProtocolData.BusRegistryEffect")
      self.doc = try c.value("doc")
      self.writes = try c.value("writes")
      self.reads = try c.value("reads")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.doc, as: "doc")
      try c.encode(self.writes, as: "writes")
      try c.encode(self.reads, as: "reads")
    }
  }
  /// `roles_item` of the model `bus_registry`.
  public struct BusRegistryRolesItem: Codable, Sendable, Hashable {
    public let role: String
    public let channels: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["role", "channels"], in: "ProtocolData.BusRegistryRolesItem")
      self.role = try c.value("role")
      self.channels = try c.value("channels")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.role, as: "role")
      try c.encode(self.channels, as: "channels")
    }
  }
  /// `may_emit` of the model `bus_registry`.
  public struct BusRegistryMayEmit: Codable, Sendable, Hashable {
    public let doc: [BusRegistryEventNameItem]
    public let anyone: [String]
    public let roles: [BusRegistryRolesItem]
    public let nobody: [String]
    public let replies: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["doc", "anyone", "roles", "nobody", "replies"], in: "ProtocolData.BusRegistryMayEmit")
      self.doc = try c.value("doc")
      self.anyone = try c.value("anyone")
      self.roles = try c.value("roles")
      self.nobody = try c.value("nobody")
      self.replies = try c.value("replies")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.doc, as: "doc")
      try c.encode(self.anyone, as: "anyone")
      try c.encode(self.roles, as: "roles")
      try c.encode(self.nobody, as: "nobody")
      try c.encode(self.replies, as: "replies")
    }
  }
  /// `takes_none_item` of the model `bus_registry`.
  public struct BusRegistryTakesNoneItem: Codable, Sendable, Hashable {
    public let why: String
    public let channels: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "channels"], in: "ProtocolData.BusRegistryTakesNoneItem")
      self.why = try c.value("why")
      self.channels = try c.value("channels")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.channels, as: "channels")
    }
  }
  /// `instrument` of the model `bus_registry`.
  public struct BusRegistryInstrument: Codable, Sendable, Hashable {
    public let doc: [BusRegistryEventNameItem]
    public let field: String
    public let takes: [String]
    public let takesNone: [BusRegistryTakesNoneItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["doc", "field", "takes", "takesNone"], in: "ProtocolData.BusRegistryInstrument")
      self.doc = try c.value("doc")
      self.field = try c.value("field")
      self.takes = try c.value("takes")
      self.takesNone = try c.value("takesNone")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.doc, as: "doc")
      try c.encode(self.field, as: "field")
      try c.encode(self.takes, as: "takes")
      try c.encode(self.takesNone, as: "takesNone")
    }
  }
  /// `trace` of the model `bus_registry`.
  public struct BusRegistryTrace: Codable, Sendable, Hashable {
    public let meaning: String
    public let field: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["meaning", "field"], in: "ProtocolData.BusRegistryTrace")
      self.meaning = try c.value("meaning")
      self.field = try c.value("field")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.meaning, as: "meaning")
      try c.encode(self.field, as: "field")
    }
  }
  /// `stamps` of the model `bus_registry`.
  public struct BusRegistryStamps: Codable, Sendable, Hashable {
    public let meaning: String
    public let emitter: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["meaning", "emitter"], in: "ProtocolData.BusRegistryStamps")
      self.meaning = try c.value("meaning")
      self.emitter = try c.value("emitter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.meaning, as: "meaning")
      try c.encode(self.emitter, as: "emitter")
    }
  }
  /// The table, as its schema's model `bus_registry` states it.
  public struct BusRegistryTable: Codable, Sendable, Hashable {
    public let comment: String
    public let channelOrder: BusRegistryChannelOrder
    public let channels: [BusRegistryChannelsItem]
    public let operations: [BusRegistryOperationsItem]
    public let docs: BusRegistryBusRegistryDocs
    public let inProcess: BusRegistryInProcess
    public let kind: BusRegistryBusRegistryKind
    public let audience: BusRegistryAudience
    public let effect: BusRegistryEffect
    public let mayEmit: BusRegistryMayEmit
    public let instrument: BusRegistryInstrument
    public let trace: BusRegistryTrace
    public let stamps: BusRegistryStamps
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "channelOrder", "channels", "operations", "docs", "inProcess", "kind",
          "audience", "effect", "mayEmit", "instrument", "trace", "stamps",
        ], in: "ProtocolData.BusRegistryTable")
      self.comment = try c.value("$comment")
      self.channelOrder = try c.value("channelOrder")
      self.channels = try c.value("channels")
      self.operations = try c.value("operations")
      self.docs = try c.value("docs")
      self.inProcess = try c.value("inProcess")
      self.kind = try c.value("kind")
      self.audience = try c.value("audience")
      self.effect = try c.value("effect")
      self.mayEmit = try c.value("mayEmit")
      self.instrument = try c.value("instrument")
      self.trace = try c.value("trace")
      self.stamps = try c.value("stamps")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.channelOrder, as: "channelOrder")
      try c.encode(self.channels, as: "channels")
      try c.encode(self.operations, as: "operations")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.inProcess, as: "inProcess")
      try c.encode(self.kind, as: "kind")
      try c.encode(self.audience, as: "audience")
      try c.encode(self.effect, as: "effect")
      try c.encode(self.mayEmit, as: "mayEmit")
      try c.encode(self.instrument, as: "instrument")
      try c.encode(self.trace, as: "trace")
      try c.encode(self.stamps, as: "stamps")
    }
  }
  /// `subject` of the model `client_clock_cases`.
  public enum ClientClockCasesSubject: String, Codable, Sendable, CaseIterable {
    case degradedStream = "degradedStream"
    case deviceGrant = "deviceGrant"
    case handoffLinger = "handoffLinger"
    case heldJobStall = "heldJobStall"
    case invalidationWindow = "invalidationWindow"
    case refusedAccountToken = "refusedAccountToken"
    case refusedAgentGrant = "refusedAgentGrant"
    case refusedAgentSignIn = "refusedAgentSignIn"
    case refusedBusRequest = "refusedBusRequest"
    case refusedStream = "refusedStream"
    case renewal = "renewal"
    case saveDebounce = "saveDebounce"
    case scopeLetGo = "scopeLetGo"
    case scopeTaken = "scopeTaken"
    case sharedAccountToken = "sharedAccountToken"
    case timedOutBusRequest = "timedOutBusRequest"
    case unansweredEmit = "unansweredEmit"
    case unansweredRequest = "unansweredRequest"
    case unansweredStream = "unansweredStream"
    case unreachableAgentSignIn = "unreachableAgentSignIn"
  }
  /// `counted` of the model `client_clock_cases`.
  public struct ClientClockCasesCounted: Codable, Sendable, Hashable {
    public let counted: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["counted"], in: "ProtocolData.ClientClockCasesCounted")
      self.counted = try c.value("counted")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.counted, as: "counted")
    }
  }
  /// `object_` of the model `client_clock_cases`.
  public struct ClientClockCasesObject: Codable, Sendable, Hashable {
    public let timing: String
    public let times: Double?
    public let plusMs: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["timing", "times", "plusMs"], in: "ProtocolData.ClientClockCasesObject")
      self.timing = try c.value("timing")
      self.times = try c.ifPresent("times")
      self.plusMs = try c.ifPresent("plusMs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.timing, as: "timing")
      try c.encodeIfPresent(self.times, as: "times")
      try c.encodeIfPresent(self.plusMs, as: "plusMs")
    }
  }
  /// `pass_pass` of the model `client_clock_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientClockCasesPassPass: Codable, Sendable, Hashable {
    case integer(Int)
    case object(ClientClockCasesObject)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .integer, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["timing"], allowed: ["timing", "times", "plusMs"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientClockCasesPassPass", members: Self.members,
        variants: [
          ("integer", { decoder in try Self.integer(Int(from: decoder)) }),
          ("object", { decoder in try Self.object(ClientClockCasesObject(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .integer(let value): try value.encode(to: encoder)
      case .object(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `pass` of the model `client_clock_cases`.
  public struct ClientClockCasesPass: Codable, Sendable, Hashable {
    public let pass: ClientClockCasesPassPass
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["pass"], in: "ProtocolData.ClientClockCasesPass")
      self.pass = try c.value("pass")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.pass, as: "pass")
    }
  }
  /// `item_steps_item` of the model `client_clock_cases`.
  public enum ClientClockCasesItemStepsItem: String, Codable, Sendable, CaseIterable {
    case settle = "settle"
    case act = "act"
  }
  /// `steps_item` of the model `client_clock_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientClockCasesStepsItem: Codable, Sendable, Hashable {
    case string(ClientClockCasesItemStepsItem)
    case counted(ClientClockCasesCounted)
    case pass(ClientClockCasesPass)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["counted"], allowed: ["counted"], fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .object, required: ["pass"], allowed: ["pass"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientClockCasesStepsItem", members: Self.members,
        variants: [
          ("string", { decoder in try Self.string(ClientClockCasesItemStepsItem(from: decoder)) }),
          ("counted", { decoder in try Self.counted(ClientClockCasesCounted(from: decoder)) }),
          ("pass", { decoder in try Self.pass(ClientClockCasesPass(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .string(let value): try value.encode(to: encoder)
      case .counted(let value): try value.encode(to: encoder)
      case .pass(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `given` of the model `client_clock_cases`.
  public struct ClientClockCasesGiven: Codable, Sendable, Hashable {
    public let retryAfterSeconds: Int?
    public let lifetimeSeconds: Int?
    public let intervalSeconds: Int?
    public let answers: [String]?
    public let status: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["retryAfterSeconds", "lifetimeSeconds", "intervalSeconds", "answers", "status"],
        in: "ProtocolData.ClientClockCasesGiven")
      self.retryAfterSeconds = try c.ifPresent("retryAfterSeconds")
      self.lifetimeSeconds = try c.ifPresent("lifetimeSeconds")
      self.intervalSeconds = try c.ifPresent("intervalSeconds")
      self.answers = try c.ifPresent("answers")
      self.status = try c.ifPresent("status")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.retryAfterSeconds, as: "retryAfterSeconds")
      try c.encodeIfPresent(self.lifetimeSeconds, as: "lifetimeSeconds")
      try c.encodeIfPresent(self.intervalSeconds, as: "intervalSeconds")
      try c.encodeIfPresent(self.answers, as: "answers")
      try c.encodeIfPresent(self.status, as: "status")
    }
  }
  /// `cases_item` of the model `client_clock_cases`.
  public struct ClientClockCasesCasesItem: Codable, Sendable, Hashable {
    public let subject: ClientClockCasesSubject
    public let `case`: String
    public let steps: [ClientClockCasesStepsItem]
    public let given: ClientClockCasesGiven?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["subject", "case", "steps", "given"], in: "ProtocolData.ClientClockCasesCasesItem")
      self.subject = try c.value("subject")
      self.`case` = try c.value("case")
      self.steps = try c.value("steps")
      self.given = try c.ifPresent("given")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.subject, as: "subject")
      try c.encode(self.`case`, as: "case")
      try c.encode(self.steps, as: "steps")
      try c.encodeIfPresent(self.given, as: "given")
    }
  }
  /// The table, as its schema's model `client_clock_cases` states it.
  public struct ClientClockCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ClientClockCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ClientClockCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// The table, as its schema's model `client_registry` states it.
  public struct ClientRegistryTable: Codable, Sendable, Hashable {
    public let comment: String
    public let types: [String: JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "types"], in: "ProtocolData.ClientRegistryTable")
      self.comment = try c.value("$comment")
      self.types = try c.value("types")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.types, as: "types")
    }
  }
  /// `shape_accepted` of the model `client_shape_cases`.
  public struct ClientShapeCasesShapeAccepted: Codable, Sendable, Hashable {
    public let why: String
    public let schema: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "schema", "value"], in: "ProtocolData.ClientShapeCasesShapeAccepted")
      self.why = try c.value("why")
      self.schema = try c.value("schema")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.value, as: "value")
    }
  }
  /// `frame_refusal_reason` of the model `client_shape_cases`.
  public enum ClientShapeCasesFrameRefusalReason: String, Codable, Sendable, CaseIterable {
    case lacks = "lacks"
    case malformed = "malformed"
  }
  /// `shape_refused` of the model `client_shape_cases`.
  public struct ClientShapeCasesShapeRefused: Codable, Sendable, Hashable {
    public let why: String
    public let schema: String
    public let value: JSONValue
    public let member: String
    public let reason: ClientShapeCasesFrameRefusalReason
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "schema", "value", "refused", "member", "reason"],
        in: "ProtocolData.ClientShapeCasesShapeRefused")
      self.why = try c.value("why")
      self.schema = try c.value("schema")
      self.value = try c.value("value")
      try c.fixed("refused", true)
      self.member = try c.value("member")
      self.reason = try c.value("reason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.value, as: "value")
      try c.encode(true, as: "refused")
      try c.encode(self.member, as: "member")
      try c.encode(self.reason, as: "reason")
    }
  }
  /// `cases_item` of the model `client_shape_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientShapeCasesCasesItem: Codable, Sendable, Hashable {
    case shapeAccepted(ClientShapeCasesShapeAccepted)
    case shapeRefused(ClientShapeCasesShapeRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "schema", "value"], allowed: ["why", "schema", "value"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "schema", "value", "refused", "member", "reason"],
          allowed: ["why", "schema", "value", "refused", "member", "reason"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientShapeCasesCasesItem", members: Self.members,
        variants: [
          (
            "shapeAccepted",
            { decoder in try Self.shapeAccepted(ClientShapeCasesShapeAccepted(from: decoder)) }
          ),
          (
            "shapeRefused",
            { decoder in try Self.shapeRefused(ClientShapeCasesShapeRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .shapeAccepted(let value): try value.encode(to: encoder)
      case .shapeRefused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `client_shape_cases` states it.
  public struct ClientShapeCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ClientShapeCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ClientShapeCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `fixtures` of the model `client_state_units`.
  public struct ClientStateUnitsFixtures: Codable, Sendable, Hashable {
    public let context: JSONValue
    public let generation: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["context", "generation"], in: "ProtocolData.ClientStateUnitsFixtures")
      self.context = try c.value("context")
      self.generation = try c.value("generation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.context, as: "context")
      try c.encode(self.generation, as: "generation")
    }
  }
  /// `answers` of the model `client_state_units`.
  public enum ClientStateUnitsAnswers: String, Codable, Sendable, CaseIterable {
    case refuses = "refuses"
    case never = "never"
  }
  /// `transport` of the model `client_state_units`.
  public struct ClientStateUnitsTransport: Codable, Sendable, Hashable {
    public let answers: ClientStateUnitsAnswers
    public let replies: [String: [JSONValue]]?
    public let delayMs: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["answers", "replies", "delayMs"], in: "ProtocolData.ClientStateUnitsTransport")
      self.answers = try c.value("answers")
      self.replies = try c.ifPresent("replies")
      self.delayMs = try c.ifPresent("delayMs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.answers, as: "answers")
      try c.encodeIfPresent(self.replies, as: "replies")
      try c.encodeIfPresent(self.delayMs, as: "delayMs")
    }
  }
  /// `object_` of the model `client_state_units`.
  public struct ClientStateUnitsObject: Codable, Sendable, Hashable {
    public let timing: String
    public let times: Double?
    public let plusMs: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["timing", "times", "plusMs"], in: "ProtocolData.ClientStateUnitsObject")
      self.timing = try c.value("timing")
      self.times = try c.ifPresent("times")
      self.plusMs = try c.ifPresent("plusMs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.timing, as: "timing")
      try c.encodeIfPresent(self.times, as: "times")
      try c.encodeIfPresent(self.plusMs, as: "plusMs")
    }
  }
  /// `pass` of the model `client_state_units`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientStateUnitsPass: Codable, Sendable, Hashable {
    case integer(Int)
    case object(ClientStateUnitsObject)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .integer, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["timing"], allowed: ["timing", "times", "plusMs"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientStateUnitsPass", members: Self.members,
        variants: [
          ("integer", { decoder in try Self.integer(Int(from: decoder)) }),
          ("object", { decoder in try Self.object(ClientStateUnitsObject(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .integer(let value): try value.encode(to: encoder)
      case .object(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `made_value` of the model `client_state_units`.
  public struct ClientStateUnitsMadeValue: Codable, Sendable, Hashable {
    public let resourceId: String?
    public let locale: String?
    public let delayMs: ClientStateUnitsPass?
    public let debounceMs: Int?
    public let initialQuery: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "locale", "delayMs", "debounceMs", "initialQuery"],
        in: "ProtocolData.ClientStateUnitsMadeValue")
      self.resourceId = try c.ifPresent("resourceId")
      self.locale = try c.ifPresent("locale")
      self.delayMs = try c.ifPresent("delayMs")
      self.debounceMs = try c.ifPresent("debounceMs")
      self.initialQuery = try c.ifPresent("initialQuery")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.locale, as: "locale")
      try c.encodeIfPresent(self.delayMs, as: "delayMs")
      try c.encodeIfPresent(self.debounceMs, as: "debounceMs")
      try c.encodeIfPresent(self.initialQuery, as: "initialQuery")
    }
  }
  /// `say` of the model `client_state_units`.
  public struct ClientStateUnitsSay: Codable, Sendable, Hashable {
    public let say: String
    public let correlationId: String?
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["say", "correlationId", "payload"], in: "ProtocolData.ClientStateUnitsSay")
      self.say = try c.value("say")
      self.correlationId = try c.ifPresent("correlationId")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.say, as: "say")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `deliver` of the model `client_state_units`.
  public struct ClientStateUnitsDeliver: Codable, Sendable, Hashable {
    public let deliver: String
    public let correlationId: String?
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["deliver", "correlationId", "payload"], in: "ProtocolData.ClientStateUnitsDeliver")
      self.deliver = try c.value("deliver")
      self.correlationId = try c.ifPresent("correlationId")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.deliver, as: "deliver")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `answer` of the model `client_state_units`.
  public struct ClientStateUnitsAnswer: Codable, Sendable, Hashable {
    public let answer: String
    public let nth: Int
    public let reply: String
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["answer", "nth", "reply", "payload"], in: "ProtocolData.ClientStateUnitsAnswer")
      self.answer = try c.value("answer")
      self.nth = try c.value("nth")
      self.reply = try c.value("reply")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.answer, as: "answer")
      try c.encode(self.nth, as: "nth")
      try c.encode(self.reply, as: "reply")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `invoke` of the model `client_state_units`.
  public struct ClientStateUnitsInvoke: Codable, Sendable, Hashable {
    public let invoke: String
    public let of: String
    public let args: [String: JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["invoke", "of", "args"], in: "ProtocolData.ClientStateUnitsInvoke")
      self.invoke = try c.value("invoke")
      self.of = try c.value("of")
      self.args = try c.value("args")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.invoke, as: "invoke")
      try c.encode(self.of, as: "of")
      try c.encode(self.args, as: "args")
    }
  }
  /// `steps_item_pass` of the model `client_state_units`.
  public struct ClientStateUnitsStepsItemPass: Codable, Sendable, Hashable {
    public let pass: ClientStateUnitsPass
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["pass"], in: "ProtocolData.ClientStateUnitsStepsItemPass")
      self.pass = try c.value("pass")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.pass, as: "pass")
    }
  }
  /// `dispose` of the model `client_state_units`.
  public struct ClientStateUnitsDispose: Codable, Sendable, Hashable {
    public let dispose: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["dispose"], in: "ProtocolData.ClientStateUnitsDispose")
      self.dispose = try c.value("dispose")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.dispose, as: "dispose")
    }
  }
  /// `answer_search` of the model `client_state_units`.
  public struct ClientStateUnitsAnswerSearch: Codable, Sendable, Hashable {
    public let answerSearch: Int
    public let results: [String]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["answerSearch", "results"], in: "ProtocolData.ClientStateUnitsAnswerSearch")
      self.answerSearch = try c.value("answerSearch")
      self.results = try c.value("results")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.answerSearch, as: "answerSearch")
      try c.encode(self.results, as: "results")
    }
  }
  /// `expect` of the model `client_state_units`.
  public struct ClientStateUnitsExpect: Codable, Sendable, Hashable {
    public let expect: [String: [String: JSONValue]]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["expect"], in: "ProtocolData.ClientStateUnitsExpect")
      self.expect = try c.value("expect")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.expect, as: "expect")
    }
  }
  /// `sent_payloads` of the model `client_state_units`.
  public struct ClientStateUnitsSentPayloads: Codable, Sendable, Hashable {
    public let sent: String
    public let payloads: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["sent", "payloads"], in: "ProtocolData.ClientStateUnitsSentPayloads")
      self.sent = try c.value("sent")
      self.payloads = try c.value("payloads")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.sent, as: "sent")
      try c.encode(self.payloads, as: "payloads")
    }
  }
  /// `sent_count` of the model `client_state_units`.
  public struct ClientStateUnitsSentCount: Codable, Sendable, Hashable {
    public let sent: String
    public let count: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["sent", "count"], in: "ProtocolData.ClientStateUnitsSentCount")
      self.sent = try c.value("sent")
      self.count = try c.value("count")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.sent, as: "sent")
      try c.encode(self.count, as: "count")
    }
  }
  /// `nothing_sent` of the model `client_state_units`.
  public struct ClientStateUnitsNothingSent: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["nothingSent"], in: "ProtocolData.ClientStateUnitsNothingSent")
      try c.fixed("nothingSent", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "nothingSent")
    }
  }
  /// `correlation_id_object` of the model `client_state_units`.
  public struct ClientStateUnitsCorrelationIdObject: Codable, Sendable, Hashable {
    public let sent: String
    public let nth: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["sent", "nth"], in: "ProtocolData.ClientStateUnitsCorrelationIdObject")
      self.sent = try c.value("sent")
      self.nth = try c.value("nth")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.sent, as: "sent")
      try c.encode(self.nth, as: "nth")
    }
  }
  /// `correlation_id` of the model `client_state_units`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientStateUnitsCorrelationId: Codable, Sendable, Hashable {
    case string(String)
    case object(ClientStateUnitsCorrelationIdObject)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["sent", "nth"], allowed: ["sent", "nth"], fixed: [], values: nil
        )
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientStateUnitsCorrelationId", members: Self.members,
        variants: [
          ("string", { decoder in try Self.string(String(from: decoder)) }),
          (
            "object",
            { decoder in try Self.object(ClientStateUnitsCorrelationIdObject(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .string(let value): try value.encode(to: encoder)
      case .object(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `heard_item` of the model `client_state_units`.
  public struct ClientStateUnitsHeardItem: Codable, Sendable, Hashable {
    public let channel: String
    public let correlationId: ClientStateUnitsCorrelationId?
    public let payload: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["channel", "correlationId", "payload"], in: "ProtocolData.ClientStateUnitsHeardItem")
      self.channel = try c.value("channel")
      self.correlationId = try c.ifPresent("correlationId")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.channel, as: "channel")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `heard` of the model `client_state_units`.
  public struct ClientStateUnitsHeard: Codable, Sendable, Hashable {
    public let heard: [ClientStateUnitsHeardItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["heard"], in: "ProtocolData.ClientStateUnitsHeard")
      self.heard = try c.value("heard")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.heard, as: "heard")
    }
  }
  /// `ended` of the model `client_state_units`.
  public struct ClientStateUnitsEnded: Codable, Sendable, Hashable {
    public let ended: [String: [String]]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["ended"], in: "ProtocolData.ClientStateUnitsEnded")
      self.ended = try c.value("ended")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.ended, as: "ended")
    }
  }
  /// `bus_destroyed` of the model `client_state_units`.
  public struct ClientStateUnitsBusDestroyed: Codable, Sendable, Hashable {
    public let busDestroyed: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["busDestroyed"], in: "ProtocolData.ClientStateUnitsBusDestroyed")
      self.busDestroyed = try c.value("busDestroyed")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.busDestroyed, as: "busDestroyed")
    }
  }
  /// `searched` of the model `client_state_units`.
  public struct ClientStateUnitsSearched: Codable, Sendable, Hashable {
    public let searched: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["searched"], in: "ProtocolData.ClientStateUnitsSearched")
      self.searched = try c.value("searched")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.searched, as: "searched")
    }
  }
  /// `reopen` of the model `client_state_units`.
  public struct ClientStateUnitsReopen: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["reopen"], in: "ProtocolData.ClientStateUnitsReopen")
      try c.fixed("reopen", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "reopen")
    }
  }
  /// `steps_item` of the model `client_state_units`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientStateUnitsStepsItem: Codable, Sendable, Hashable {
    case string
    case say(ClientStateUnitsSay)
    case deliver(ClientStateUnitsDeliver)
    case answer(ClientStateUnitsAnswer)
    case invoke(ClientStateUnitsInvoke)
    case pass(ClientStateUnitsStepsItemPass)
    case dispose(ClientStateUnitsDispose)
    case answerSearch(ClientStateUnitsAnswerSearch)
    case expect(ClientStateUnitsExpect)
    case sentPayloads(ClientStateUnitsSentPayloads)
    case sentCount(ClientStateUnitsSentCount)
    case nothingSent(ClientStateUnitsNothingSent)
    case heard(ClientStateUnitsHeard)
    case ended(ClientStateUnitsEnded)
    case busDestroyed(ClientStateUnitsBusDestroyed)
    case searched(ClientStateUnitsSearched)
    case reopen(ClientStateUnitsReopen)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .text, required: [], allowed: nil, fixed: [], values: [.text("settle")])
      ],
      [
        UnionSignature(
          kind: .object, required: ["say", "payload"],
          allowed: ["say", "correlationId", "payload"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["deliver", "payload"],
          allowed: ["deliver", "correlationId", "payload"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["answer", "nth", "reply", "payload"],
          allowed: ["answer", "nth", "reply", "payload"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["invoke", "of", "args"], allowed: ["invoke", "of", "args"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .object, required: ["pass"], allowed: ["pass"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["dispose"], allowed: ["dispose"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["answerSearch", "results"],
          allowed: ["answerSearch", "results"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["expect"], allowed: ["expect"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["sent", "payloads"], allowed: ["sent", "payloads"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["sent", "count"], allowed: ["sent", "count"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["nothingSent"], allowed: ["nothingSent"],
          fixed: [.init(property: "nothingSent", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["heard"], allowed: ["heard"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["ended"], allowed: ["ended"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["busDestroyed"], allowed: ["busDestroyed"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["searched"], allowed: ["searched"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["reopen"], allowed: ["reopen"],
          fixed: [.init(property: "reopen", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientStateUnitsStepsItem", members: Self.members,
        variants: [
          ("string", { _ in Self.string }),
          ("say", { decoder in try Self.say(ClientStateUnitsSay(from: decoder)) }),
          ("deliver", { decoder in try Self.deliver(ClientStateUnitsDeliver(from: decoder)) }),
          ("answer", { decoder in try Self.answer(ClientStateUnitsAnswer(from: decoder)) }),
          ("invoke", { decoder in try Self.invoke(ClientStateUnitsInvoke(from: decoder)) }),
          ("pass", { decoder in try Self.pass(ClientStateUnitsStepsItemPass(from: decoder)) }),
          ("dispose", { decoder in try Self.dispose(ClientStateUnitsDispose(from: decoder)) }),
          (
            "answerSearch",
            { decoder in try Self.answerSearch(ClientStateUnitsAnswerSearch(from: decoder)) }
          ),
          ("expect", { decoder in try Self.expect(ClientStateUnitsExpect(from: decoder)) }),
          (
            "sentPayloads",
            { decoder in try Self.sentPayloads(ClientStateUnitsSentPayloads(from: decoder)) }
          ),
          (
            "sentCount", { decoder in try Self.sentCount(ClientStateUnitsSentCount(from: decoder)) }
          ),
          (
            "nothingSent",
            { decoder in try Self.nothingSent(ClientStateUnitsNothingSent(from: decoder)) }
          ),
          ("heard", { decoder in try Self.heard(ClientStateUnitsHeard(from: decoder)) }),
          ("ended", { decoder in try Self.ended(ClientStateUnitsEnded(from: decoder)) }),
          (
            "busDestroyed",
            { decoder in try Self.busDestroyed(ClientStateUnitsBusDestroyed(from: decoder)) }
          ),
          ("searched", { decoder in try Self.searched(ClientStateUnitsSearched(from: decoder)) }),
          ("reopen", { decoder in try Self.reopen(ClientStateUnitsReopen(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .string:
        var c = encoder.singleValueContainer()
        try c.encode("settle")
      case .say(let value): try value.encode(to: encoder)
      case .deliver(let value): try value.encode(to: encoder)
      case .answer(let value): try value.encode(to: encoder)
      case .invoke(let value): try value.encode(to: encoder)
      case .pass(let value): try value.encode(to: encoder)
      case .dispose(let value): try value.encode(to: encoder)
      case .answerSearch(let value): try value.encode(to: encoder)
      case .expect(let value): try value.encode(to: encoder)
      case .sentPayloads(let value): try value.encode(to: encoder)
      case .sentCount(let value): try value.encode(to: encoder)
      case .nothingSent(let value): try value.encode(to: encoder)
      case .heard(let value): try value.encode(to: encoder)
      case .ended(let value): try value.encode(to: encoder)
      case .busDestroyed(let value): try value.encode(to: encoder)
      case .searched(let value): try value.encode(to: encoder)
      case .reopen(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `client_state_units`.
  public struct ClientStateUnitsCasesItem: Codable, Sendable, Hashable {
    public let unit: String
    public let `case`: String
    public let transport: ClientStateUnitsTransport
    public let made: [String: ClientStateUnitsMadeValue]
    public let listen: [String]?
    public let steps: [ClientStateUnitsStepsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["unit", "case", "transport", "made", "listen", "steps"],
        in: "ProtocolData.ClientStateUnitsCasesItem")
      self.unit = try c.value("unit")
      self.`case` = try c.value("case")
      self.transport = try c.value("transport")
      self.made = try c.value("made")
      self.listen = try c.ifPresent("listen")
      self.steps = try c.value("steps")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.unit, as: "unit")
      try c.encode(self.`case`, as: "case")
      try c.encode(self.transport, as: "transport")
      try c.encode(self.made, as: "made")
      try c.encodeIfPresent(self.listen, as: "listen")
      try c.encode(self.steps, as: "steps")
    }
  }
  /// The table, as its schema's model `client_state_units` states it.
  public struct ClientStateUnitsTable: Codable, Sendable, Hashable {
    public let comment: String
    public let fixtures: ClientStateUnitsFixtures
    public let cases: [ClientStateUnitsCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "fixtures", "cases"], in: "ProtocolData.ClientStateUnitsTable")
      self.comment = try c.value("$comment")
      self.fixtures = try c.value("fixtures")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.fixtures, as: "fixtures")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `shapes` of the model `client_surface`.
  public struct ClientSurfaceShapes: Codable, Sendable, Hashable {
    public let promise: String
    public let stream: String
    public let delegation: String
    public let upload: String
    public let cache: String
    public let signal: String
    public let count: String
    public let events: String
    public let claims: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "promise", "stream", "delegation", "upload", "cache", "signal", "count", "events",
          "claims",
        ], in: "ProtocolData.ClientSurfaceShapes")
      self.promise = try c.value("promise")
      self.stream = try c.value("stream")
      self.delegation = try c.value("delegation")
      self.upload = try c.value("upload")
      self.cache = try c.value("cache")
      self.signal = try c.value("signal")
      self.count = try c.value("count")
      self.events = try c.value("events")
      self.claims = try c.value("claims")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.promise, as: "promise")
      try c.encode(self.stream, as: "stream")
      try c.encode(self.delegation, as: "delegation")
      try c.encode(self.upload, as: "upload")
      try c.encode(self.cache, as: "cache")
      try c.encode(self.signal, as: "signal")
      try c.encode(self.count, as: "count")
      try c.encode(self.events, as: "events")
      try c.encode(self.claims, as: "claims")
    }
  }
  /// `via` of the model `client_surface`.
  public struct ClientSurfaceVia: Codable, Sendable, Hashable {
    public let request: String
    public let emit: String
    public let local: String
    public let content: String
    public let gateway: String
    public let observes: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["request", "emit", "local", "content", "gateway", "observes"],
        in: "ProtocolData.ClientSurfaceVia")
      self.request = try c.value("request")
      self.emit = try c.value("emit")
      self.local = try c.value("local")
      self.content = try c.value("content")
      self.gateway = try c.value("gateway")
      self.observes = try c.value("observes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.request, as: "request")
      try c.encode(self.emit, as: "emit")
      try c.encode(self.local, as: "local")
      try c.encode(self.content, as: "content")
      try c.encode(self.gateway, as: "gateway")
      try c.encode(self.observes, as: "observes")
    }
  }
  /// `fixtures` of the model `client_surface`.
  public struct ClientSurfaceFixtures: Codable, Sendable, Hashable {
    public let context: JSONValue
    public let selector: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["context", "selector"], in: "ProtocolData.ClientSurfaceFixtures")
      self.context = try c.value("context")
      self.selector = try c.value("selector")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.context, as: "context")
      try c.encode(self.selector, as: "selector")
    }
  }
  /// `shape` of the model `client_surface`.
  public enum ClientSurfaceShape: String, Codable, Sendable, CaseIterable {
    case promise = "promise"
    case stream = "stream"
    case delegation = "delegation"
    case upload = "upload"
    case cache = "cache"
    case signal = "signal"
    case count = "count"
    case events = "events"
    case claims = "claims"
  }
  /// `request` of the model `client_surface`.
  public struct ClientSurfaceRequest: Codable, Sendable, Hashable {
    public let request: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["request"], in: "ProtocolData.ClientSurfaceRequest")
      self.request = try c.value("request")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.request, as: "request")
    }
  }
  /// `emit` of the model `client_surface`.
  public struct ClientSurfaceEmit: Codable, Sendable, Hashable {
    public let emit: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["emit"], in: "ProtocolData.ClientSurfaceEmit")
      self.emit = try c.value("emit")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.emit, as: "emit")
    }
  }
  /// `local` of the model `client_surface`.
  public struct ClientSurfaceLocal: Codable, Sendable, Hashable {
    public let local: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["local"], in: "ProtocolData.ClientSurfaceLocal")
      self.local = try c.value("local")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.local, as: "local")
    }
  }
  /// `content` of the model `client_surface`.
  public struct ClientSurfaceContent: Codable, Sendable, Hashable {
    public let content: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["content"], in: "ProtocolData.ClientSurfaceContent")
      self.content = try c.value("content")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.content, as: "content")
    }
  }
  /// `gateway` of the model `client_surface`.
  public struct ClientSurfaceGateway: Codable, Sendable, Hashable {
    public let gateway: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["gateway"], in: "ProtocolData.ClientSurfaceGateway")
      self.gateway = try c.value("gateway")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.gateway, as: "gateway")
    }
  }
  /// `observes` of the model `client_surface`.
  public struct ClientSurfaceObserves: Codable, Sendable, Hashable {
    public let observes: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["observes"], in: "ProtocolData.ClientSurfaceObserves")
      self.observes = try c.value("observes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.observes, as: "observes")
    }
  }
  /// `item_via` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceItemVia: Codable, Sendable, Hashable {
    case request(ClientSurfaceRequest)
    case emit(ClientSurfaceEmit)
    case local(ClientSurfaceLocal)
    case content(ClientSurfaceContent)
    case gateway(ClientSurfaceGateway)
    case observes(ClientSurfaceObserves)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["request"], allowed: ["request"], fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .object, required: ["emit"], allowed: ["emit"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["local"], allowed: ["local"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["content"], allowed: ["content"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["gateway"], allowed: ["gateway"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["observes"], allowed: ["observes"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceItemVia", members: Self.members,
        variants: [
          ("request", { decoder in try Self.request(ClientSurfaceRequest(from: decoder)) }),
          ("emit", { decoder in try Self.emit(ClientSurfaceEmit(from: decoder)) }),
          ("local", { decoder in try Self.local(ClientSurfaceLocal(from: decoder)) }),
          ("content", { decoder in try Self.content(ClientSurfaceContent(from: decoder)) }),
          ("gateway", { decoder in try Self.gateway(ClientSurfaceGateway(from: decoder)) }),
          ("observes", { decoder in try Self.observes(ClientSurfaceObserves(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .request(let value): try value.encode(to: encoder)
      case .emit(let value): try value.encode(to: encoder)
      case .local(let value): try value.encode(to: encoder)
      case .content(let value): try value.encode(to: encoder)
      case .gateway(let value): try value.encode(to: encoder)
      case .observes(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `value_schema` of the model `client_surface`.
  public struct ClientSurfaceValueSchema: Codable, Sendable, Hashable {
    public let typeParameter: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["typeParameter"], in: "ProtocolData.ClientSurfaceValueSchema")
      self.typeParameter = try c.value("typeParameter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.typeParameter, as: "typeParameter")
    }
  }
  /// `by_member` of the model `client_surface`.
  public struct ClientSurfaceByMember: Codable, Sendable, Hashable {
    public let member: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["member"], in: "ProtocolData.ClientSurfaceByMember")
      self.member = try c.value("member")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
    }
  }
  /// `by_parameter` of the model `client_surface`.
  public struct ClientSurfaceByParameter: Codable, Sendable, Hashable {
    public let parameter: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["parameter"], in: "ProtocolData.ClientSurfaceByParameter")
      self.parameter = try c.value("parameter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.parameter, as: "parameter")
    }
  }
  /// `by` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceBy: Codable, Sendable, Hashable {
    case byMember(ClientSurfaceByMember)
    case byParameter(ClientSurfaceByParameter)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["member"], allowed: ["member"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["parameter"], allowed: ["parameter"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceBy", members: Self.members,
        variants: [
          ("byMember", { decoder in try Self.byMember(ClientSurfaceByMember(from: decoder)) }),
          (
            "byParameter",
            { decoder in try Self.byParameter(ClientSurfaceByParameter(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .byMember(let value): try value.encode(to: encoder)
      case .byParameter(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `in_` of the model `client_surface`.
  public enum ClientSurfaceIn: String, Codable, Sendable, CaseIterable {
    case takes = "takes"
    case channels = "channels"
    case request = "request"
    case result = "result"
  }
  /// `decided` of the model `client_surface`.
  public struct ClientSurfaceDecided: Codable, Sendable, Hashable {
    public let by: ClientSurfaceBy
    public let `in`: ClientSurfaceIn
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["by", "in"], in: "ProtocolData.ClientSurfaceDecided")
      self.by = try c.value("by")
      self.`in` = try c.value("in")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.by, as: "by")
      try c.encode(self.`in`, as: "in")
    }
  }
  /// `item_value_schema` of the model `client_surface`.
  public struct ClientSurfaceItemValueSchema: Codable, Sendable, Hashable {
    public let decided: ClientSurfaceDecided
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["decided"], in: "ProtocolData.ClientSurfaceItemValueSchema")
      self.decided = try c.value("decided")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.decided, as: "decided")
    }
  }
  /// `type_arguments_value` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceTypeArgumentsValue: Codable, Sendable, Hashable {
    case typeParameter(ClientSurfaceValueSchema)
    case decided(ClientSurfaceItemValueSchema)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["typeParameter"], allowed: ["typeParameter"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["decided"], allowed: ["decided"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceTypeArgumentsValue", members: Self.members,
        variants: [
          (
            "typeParameter",
            { decoder in try Self.typeParameter(ClientSurfaceValueSchema(from: decoder)) }
          ),
          ("decided", { decoder in try Self.decided(ClientSurfaceItemValueSchema(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .typeParameter(let value): try value.encode(to: encoder)
      case .decided(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `reference` of the model `client_surface`.
  public struct ClientSurfaceReference: Codable, Sendable, Hashable {
    public let ref: String
    public let typeArguments: [String: ClientSurfaceTypeArgumentsValue]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$ref", "typeArguments"], in: "ProtocolData.ClientSurfaceReference")
      self.ref = try c.value("$ref")
      self.typeArguments = try c.ifPresent("typeArguments")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.ref, as: "$ref")
      try c.encodeIfPresent(self.typeArguments, as: "typeArguments")
    }
  }
  /// `type_` of the model `client_surface`.
  public enum ClientSurfaceType: String, Codable, Sendable, CaseIterable {
    case integer = "integer"
    case string = "string"
    case boolean = "boolean"
  }
  /// `scalar` of the model `client_surface`.
  public struct ClientSurfaceScalar: Codable, Sendable, Hashable {
    public let type: ClientSurfaceType
    public let minimum: Int?
    public let maximum: Int?
    public let format: Bool
    public let description: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["type", "minimum", "maximum", "format", "description"],
        in: "ProtocolData.ClientSurfaceScalar")
      self.type = try c.value("type")
      self.minimum = try c.ifPresent("minimum")
      self.maximum = try c.ifPresent("maximum")
      self.format = try c.statesFixed("format", "date-time")
      self.description = try c.value("description")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.type, as: "type")
      try c.encodeIfPresent(self.minimum, as: "minimum")
      try c.encodeIfPresent(self.maximum, as: "maximum")
      if self.format { try c.encode("date-time", as: "format") }
      try c.encode(self.description, as: "description")
    }
  }
  /// `schema` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceSchema: Codable, Sendable, Hashable {
    case reference(ClientSurfaceReference)
    case scalar(ClientSurfaceScalar)
    case typeParameter(ClientSurfaceValueSchema)
    case decided(ClientSurfaceItemValueSchema)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["$ref"], allowed: ["$ref", "typeArguments"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["type", "description"],
          allowed: ["type", "minimum", "maximum", "format", "description"],
          fixed: [.init(property: "format", values: [.text("date-time")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["typeParameter"], allowed: ["typeParameter"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["decided"], allowed: ["decided"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceSchema", members: Self.members,
        variants: [
          ("reference", { decoder in try Self.reference(ClientSurfaceReference(from: decoder)) }),
          ("scalar", { decoder in try Self.scalar(ClientSurfaceScalar(from: decoder)) }),
          (
            "typeParameter",
            { decoder in try Self.typeParameter(ClientSurfaceValueSchema(from: decoder)) }
          ),
          ("decided", { decoder in try Self.decided(ClientSurfaceItemValueSchema(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .reference(let value): try value.encode(to: encoder)
      case .scalar(let value): try value.encode(to: encoder)
      case .typeParameter(let value): try value.encode(to: encoder)
      case .decided(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `value` of the model `client_surface`.
  public struct ClientSurfaceValue: Codable, Sendable, Hashable {
    public let parameter: String
    public let schema: ClientSurfaceSchema?
    public let required: Bool
    public let absent: Bool?
    public let refused: ClientSurfaceReference?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["parameter", "schema", "required", "absent", "refused"],
        in: "ProtocolData.ClientSurfaceValue")
      self.parameter = try c.value("parameter")
      self.schema = try c.ifPresent("schema")
      self.required = try c.value("required")
      self.absent = try c.ifPresent("absent")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.parameter, as: "parameter")
      try c.encodeIfPresent(self.schema, as: "schema")
      try c.encode(self.required, as: "required")
      try c.encodeIfPresent(self.absent, as: "absent")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `handed` of the model `client_surface`.
  public struct ClientSurfaceHanded: Codable, Sendable, Hashable {
    public let parameter: String
    public let handed: String
    public let schema: ClientSurfaceSchema
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["parameter", "handed", "schema"], in: "ProtocolData.ClientSurfaceHanded")
      self.parameter = try c.value("parameter")
      self.handed = try c.value("handed")
      self.schema = try c.value("schema")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.parameter, as: "parameter")
      try c.encode(self.handed, as: "handed")
      try c.encode(self.schema, as: "schema")
    }
  }
  /// `callback` of the model `client_surface`.
  public struct ClientSurfaceCallback: Codable, Sendable, Hashable {
    public let parameter: String
    public let calls: ClientSurfaceSchema
    public let required: Bool
    public let returns: ClientSurfaceSchema?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["parameter", "calls", "required", "returns"], in: "ProtocolData.ClientSurfaceCallback")
      self.parameter = try c.value("parameter")
      self.calls = try c.value("calls")
      self.required = try c.value("required")
      self.returns = try c.value("returns")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.parameter, as: "parameter")
      try c.encode(self.calls, as: "calls")
      try c.encode(self.required, as: "required")
      try c.encode(self.returns, as: "returns")
    }
  }
  /// `parameters_item` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceParametersItem: Codable, Sendable, Hashable {
    case value(ClientSurfaceValue)
    case handed(ClientSurfaceHanded)
    case callback(ClientSurfaceCallback)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["parameter", "required"],
          allowed: ["parameter", "schema", "required", "absent", "refused"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["parameter", "handed", "schema"],
          allowed: ["parameter", "handed", "schema"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["parameter", "calls", "returns", "required"],
          allowed: ["parameter", "calls", "required", "returns"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceParametersItem", members: Self.members,
        variants: [
          ("value", { decoder in try Self.value(ClientSurfaceValue(from: decoder)) }),
          ("handed", { decoder in try Self.handed(ClientSurfaceHanded(from: decoder)) }),
          ("callback", { decoder in try Self.callback(ClientSurfaceCallback(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .value(let value): try value.encode(to: encoder)
      case .handed(let value): try value.encode(to: encoder)
      case .callback(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `then_item_request` of the model `client_surface`.
  public struct ClientSurfaceThenItemRequest: Codable, Sendable, Hashable {
    public let request: String
    public let sends: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["request", "sends"], in: "ProtocolData.ClientSurfaceThenItemRequest")
      self.request = try c.value("request")
      self.sends = try c.value("sends")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.request, as: "request")
      try c.encode(self.sends, as: "sends")
    }
  }
  /// `then_item_content` of the model `client_surface`.
  public struct ClientSurfaceThenItemContent: Codable, Sendable, Hashable {
    public let content: String
    public let sends: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["content", "sends"], in: "ProtocolData.ClientSurfaceThenItemContent")
      self.content = try c.value("content")
      self.sends = try c.value("sends")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.content, as: "content")
      try c.encode(self.sends, as: "sends")
    }
  }
  /// `then_item` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceThenItem: Codable, Sendable, Hashable {
    case request(ClientSurfaceThenItemRequest)
    case content(ClientSurfaceThenItemContent)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["request", "sends"], allowed: ["request", "sends"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["content", "sends"], allowed: ["content", "sends"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceThenItem", members: Self.members,
        variants: [
          ("request", { decoder in try Self.request(ClientSurfaceThenItemRequest(from: decoder)) }),
          ("content", { decoder in try Self.content(ClientSurfaceThenItemContent(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .request(let value): try value.encode(to: encoder)
      case .content(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `client_surface`.
  public struct ClientSurfaceCasesItem: Codable, Sendable, Hashable {
    public let why: String?
    public let args: JSONValue
    public let sends: JSONValue
    public let answers: JSONValue?
    public let then: [ClientSurfaceThenItem]?
    public let correlationId: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "args", "sends", "answers", "then", "correlationId"],
        in: "ProtocolData.ClientSurfaceCasesItem")
      self.why = try c.ifPresent("why")
      self.args = try c.value("args")
      self.sends = try c.value("sends")
      self.answers = try c.ifPresent("answers")
      self.then = try c.ifPresent("then")
      self.correlationId = try c.ifPresent("correlationId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.why, as: "why")
      try c.encode(self.args, as: "args")
      try c.encode(self.sends, as: "sends")
      try c.encodeIfPresent(self.answers, as: "answers")
      try c.encodeIfPresent(self.then, as: "then")
      try c.encodeIfPresent(self.correlationId, as: "correlationId")
    }
  }
  /// `methods_item` of the model `client_surface`.
  public struct ClientSurfaceMethodsItem: Codable, Sendable, Hashable {
    public let method: String
    public let shape: ClientSurfaceShape
    public let via: ClientSurfaceItemVia
    public let parameters: [ClientSurfaceParametersItem]
    public let returns: ClientSurfaceSchema?
    public let cases: [ClientSurfaceCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["method", "shape", "via", "parameters", "returns", "cases"],
        in: "ProtocolData.ClientSurfaceMethodsItem")
      self.method = try c.value("method")
      self.shape = try c.value("shape")
      self.via = try c.value("via")
      self.parameters = try c.value("parameters")
      self.returns = try c.value("returns")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.method, as: "method")
      try c.encode(self.shape, as: "shape")
      try c.encode(self.via, as: "via")
      try c.encode(self.parameters, as: "parameters")
      try c.encode(self.returns, as: "returns")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `namespaces_item` of the model `client_surface`.
  public struct ClientSurfaceNamespacesItem: Codable, Sendable, Hashable {
    public let namespace: String
    public let docs: String
    public let methods: [ClientSurfaceMethodsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["namespace", "docs", "methods"], in: "ProtocolData.ClientSurfaceNamespacesItem")
      self.namespace = try c.value("namespace")
      self.docs = try c.value("docs")
      self.methods = try c.value("methods")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.namespace, as: "namespace")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.methods, as: "methods")
    }
  }
  /// `named_value` of the model `client_surface`.
  public struct ClientSurfaceNamedValue: Codable, Sendable, Hashable {
    public let name: String
    public let why: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["name", "why"], in: "ProtocolData.ClientSurfaceNamedValue")
      self.name = try c.value("name")
      self.why = try c.value("why")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.why, as: "why")
    }
  }
  /// `gives_value` of the model `client_surface`.
  public struct ClientSurfaceGivesValue: Codable, Sendable, Hashable {
    public let schema: ClientSurfaceSchema?
    public let absent: Bool?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["form", "schema", "absent"], in: "ProtocolData.ClientSurfaceGivesValue")
      try c.fixed("form", "value")
      self.schema = try c.ifPresent("schema")
      self.absent = try c.ifPresent("absent")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("value", as: "form")
      try c.encodeIfPresent(self.schema, as: "schema")
      try c.encodeIfPresent(self.absent, as: "absent")
    }
  }
  /// `watched` of the model `client_surface`.
  public struct ClientSurfaceWatched: Codable, Sendable, Hashable {
    public let schema: ClientSurfaceSchema?
    public let absent: Bool?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["form", "schema", "absent"], in: "ProtocolData.ClientSurfaceWatched")
      try c.fixed("form", "watched")
      self.schema = try c.ifPresent("schema")
      self.absent = try c.ifPresent("absent")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("watched", as: "form")
      try c.encodeIfPresent(self.schema, as: "schema")
      try c.encodeIfPresent(self.absent, as: "absent")
    }
  }
  /// `stream` of the model `client_surface`.
  public struct ClientSurfaceStream: Codable, Sendable, Hashable {
    public let schema: ClientSurfaceSchema?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["form", "schema"], in: "ProtocolData.ClientSurfaceStream")
      try c.fixed("form", "stream")
      self.schema = try c.ifPresent("schema")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("stream", as: "form")
      try c.encodeIfPresent(self.schema, as: "schema")
    }
  }
  /// `settles` of the model `client_surface`.
  public struct ClientSurfaceSettles: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["form"], in: "ProtocolData.ClientSurfaceSettles")
      try c.fixed("form", "settles")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("settles", as: "form")
    }
  }
  /// `cancels` of the model `client_surface`.
  public struct ClientSurfaceCancels: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["form"], in: "ProtocolData.ClientSurfaceCancels")
      try c.fixed("form", "cancels")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("cancels", as: "form")
    }
  }
  /// `returns_handed` of the model `client_surface`.
  public struct ClientSurfaceReturnsHanded: Codable, Sendable, Hashable {
    public let handed: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["handed"], in: "ProtocolData.ClientSurfaceReturnsHanded")
      self.handed = try c.value("handed")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.handed, as: "handed")
    }
  }
  /// `returns_function` of the model `client_surface`.
  public struct ClientSurfaceReturnsFunction: Codable, Sendable, Hashable {
    public let function: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["function"], in: "ProtocolData.ClientSurfaceReturnsFunction")
      self.function = try c.value("function")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.function, as: "function")
    }
  }
  /// `returns_stream` of the model `client_surface`.
  public struct ClientSurfaceReturnsStream: Codable, Sendable, Hashable {
    public let stream: ClientSurfaceSchema
    public let refused: ClientSurfaceReference?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["stream", "refused"], in: "ProtocolData.ClientSurfaceReturnsStream")
      self.stream = try c.value("stream")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.stream, as: "stream")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `items` of the model `client_surface`.
  public struct ClientSurfaceItems: Codable, Sendable, Hashable {
    public let list: ClientSurfaceSchema
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["list"], in: "ProtocolData.ClientSurfaceItems")
      self.list = try c.value("list")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.list, as: "list")
    }
  }
  /// `returns` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceReturns: Codable, Sendable, Hashable {
    case reference(ClientSurfaceReference)
    case scalar(ClientSurfaceScalar)
    case typeParameter(ClientSurfaceValueSchema)
    case decided(ClientSurfaceItemValueSchema)
    case handed(ClientSurfaceReturnsHanded)
    case function(ClientSurfaceReturnsFunction)
    case stream(ClientSurfaceReturnsStream)
    case items(ClientSurfaceItems)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["$ref"], allowed: ["$ref", "typeArguments"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["type", "description"],
          allowed: ["type", "minimum", "maximum", "format", "description"],
          fixed: [.init(property: "format", values: [.text("date-time")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["typeParameter"], allowed: ["typeParameter"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["decided"], allowed: ["decided"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["handed"], allowed: ["handed"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["function"], allowed: ["function"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["stream"], allowed: ["stream", "refused"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(kind: .object, required: ["list"], allowed: ["list"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceReturns", members: Self.members,
        variants: [
          ("reference", { decoder in try Self.reference(ClientSurfaceReference(from: decoder)) }),
          ("scalar", { decoder in try Self.scalar(ClientSurfaceScalar(from: decoder)) }),
          (
            "typeParameter",
            { decoder in try Self.typeParameter(ClientSurfaceValueSchema(from: decoder)) }
          ),
          ("decided", { decoder in try Self.decided(ClientSurfaceItemValueSchema(from: decoder)) }),
          ("handed", { decoder in try Self.handed(ClientSurfaceReturnsHanded(from: decoder)) }),
          (
            "function",
            { decoder in try Self.function(ClientSurfaceReturnsFunction(from: decoder)) }
          ),
          ("stream", { decoder in try Self.stream(ClientSurfaceReturnsStream(from: decoder)) }),
          ("items", { decoder in try Self.items(ClientSurfaceItems(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .reference(let value): try value.encode(to: encoder)
      case .scalar(let value): try value.encode(to: encoder)
      case .typeParameter(let value): try value.encode(to: encoder)
      case .decided(let value): try value.encode(to: encoder)
      case .handed(let value): try value.encode(to: encoder)
      case .function(let value): try value.encode(to: encoder)
      case .stream(let value): try value.encode(to: encoder)
      case .items(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `signature` of the model `client_surface`.
  public struct ClientSurfaceSignature: Codable, Sendable, Hashable {
    public let parameters: [ClientSurfaceParametersItem]
    public let returns: ClientSurfaceReturns?
    public let absent: Bool?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["parameters", "returns", "absent"], in: "ProtocolData.ClientSurfaceSignature")
      self.parameters = try c.value("parameters")
      self.returns = try c.value("returns")
      self.absent = try c.ifPresent("absent")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.parameters, as: "parameters")
      try c.encode(self.returns, as: "returns")
      try c.encodeIfPresent(self.absent, as: "absent")
    }
  }
  /// `function_` of the model `client_surface`.
  public struct ClientSurfaceFunction: Codable, Sendable, Hashable {
    public let signature: ClientSurfaceSignature?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["form", "signature"], in: "ProtocolData.ClientSurfaceFunction")
      try c.fixed("form", "function")
      self.signature = try c.ifPresent("signature")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("function", as: "form")
      try c.encodeIfPresent(self.signature, as: "signature")
    }
  }
  /// `gives` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceGives: Codable, Sendable, Hashable {
    case value(ClientSurfaceGivesValue)
    case watched(ClientSurfaceWatched)
    case stream(ClientSurfaceStream)
    case settles(ClientSurfaceSettles)
    case cancels(ClientSurfaceCancels)
    case function(ClientSurfaceFunction)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["form"], allowed: ["form", "schema", "absent"],
          fixed: [.init(property: "form", values: [.text("value")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["form"], allowed: ["form", "schema", "absent"],
          fixed: [.init(property: "form", values: [.text("watched")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["form"], allowed: ["form", "schema"],
          fixed: [.init(property: "form", values: [.text("stream")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["form"], allowed: ["form"],
          fixed: [.init(property: "form", values: [.text("settles")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["form"], allowed: ["form"],
          fixed: [.init(property: "form", values: [.text("cancels")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["form"], allowed: ["form", "signature"],
          fixed: [.init(property: "form", values: [.text("function")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceGives", members: Self.members,
        variants: [
          ("value", { decoder in try Self.value(ClientSurfaceGivesValue(from: decoder)) }),
          ("watched", { decoder in try Self.watched(ClientSurfaceWatched(from: decoder)) }),
          ("stream", { decoder in try Self.stream(ClientSurfaceStream(from: decoder)) }),
          ("settles", { decoder in try Self.settles(ClientSurfaceSettles(from: decoder)) }),
          ("cancels", { decoder in try Self.cancels(ClientSurfaceCancels(from: decoder)) }),
          ("function", { decoder in try Self.function(ClientSurfaceFunction(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .value(let value): try value.encode(to: encoder)
      case .watched(let value): try value.encode(to: encoder)
      case .stream(let value): try value.encode(to: encoder)
      case .settles(let value): try value.encode(to: encoder)
      case .cancels(let value): try value.encode(to: encoder)
      case .function(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `members_item` of the model `client_surface`.
  public struct ClientSurfaceMembersItem: Codable, Sendable, Hashable {
    public let member: String
    public let named: [String: ClientSurfaceNamedValue]?
    public let takes: [String: String]?
    public let gives: ClientSurfaceGives
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["member", "named", "takes", "gives"], in: "ProtocolData.ClientSurfaceMembersItem")
      self.member = try c.value("member")
      self.named = try c.ifPresent("named")
      self.takes = try c.ifPresent("takes")
      self.gives = try c.value("gives")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encodeIfPresent(self.named, as: "named")
      try c.encodeIfPresent(self.takes, as: "takes")
      try c.encode(self.gives, as: "gives")
    }
  }
  /// `worker_item` of the model `client_surface`.
  public struct ClientSurfaceWorkerItem: Codable, Sendable, Hashable {
    public let handed: String
    public let docs: String
    public let record: String?
    public let members: [ClientSurfaceMembersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["handed", "docs", "record", "members"], in: "ProtocolData.ClientSurfaceWorkerItem")
      self.handed = try c.value("handed")
      self.docs = try c.value("docs")
      self.record = try c.ifPresent("record")
      self.members = try c.value("members")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.handed, as: "handed")
      try c.encode(self.docs, as: "docs")
      try c.encodeIfPresent(self.record, as: "record")
      try c.encode(self.members, as: "members")
    }
  }
  /// `type_parameters_item` of the model `client_surface`.
  public struct ClientSurfaceTypeParametersItem: Codable, Sendable, Hashable {
    public let name: String
    public let docs: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["name", "docs"], in: "ProtocolData.ClientSurfaceTypeParametersItem")
      self.name = try c.value("name")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// `item_members_item` of the model `client_surface`.
  public struct ClientSurfaceItemMembersItem: Codable, Sendable, Hashable {
    public let member: String
    public let gives: ClientSurfaceGives
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["member", "gives"], in: "ProtocolData.ClientSurfaceItemMembersItem")
      self.member = try c.value("member")
      self.gives = try c.value("gives")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encode(self.gives, as: "gives")
    }
  }
  /// `state_units_item` of the model `client_surface`.
  public struct ClientSurfaceStateUnitsItem: Codable, Sendable, Hashable {
    public let unit: String
    public let docs: String
    public let made: [String: String]
    public let madeBy: [String: String]
    public let typeParameters: [ClientSurfaceTypeParametersItem]?
    public let members: [ClientSurfaceItemMembersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["unit", "docs", "made", "madeBy", "typeParameters", "members"],
        in: "ProtocolData.ClientSurfaceStateUnitsItem")
      self.unit = try c.value("unit")
      self.docs = try c.value("docs")
      self.made = try c.value("made")
      self.madeBy = try c.value("madeBy")
      self.typeParameters = try c.ifPresent("typeParameters")
      self.members = try c.value("members")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.unit, as: "unit")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.made, as: "made")
      try c.encode(self.madeBy, as: "madeBy")
      try c.encodeIfPresent(self.typeParameters, as: "typeParameters")
      try c.encode(self.members, as: "members")
    }
  }
  /// `wire_members_item` of the model `client_surface`.
  public struct ClientSurfaceWireMembersItem: Codable, Sendable, Hashable {
    public let member: String
    public let gives: ClientSurfaceGives
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["member", "gives"], in: "ProtocolData.ClientSurfaceWireMembersItem")
      self.member = try c.value("member")
      self.gives = try c.value("gives")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encode(self.gives, as: "gives")
    }
  }
  /// `wire` of the model `client_surface`.
  public struct ClientSurfaceWire: Codable, Sendable, Hashable {
    public let docs: String
    public let made: [String: String]
    public let members: [ClientSurfaceWireMembersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["docs", "made", "members"], in: "ProtocolData.ClientSurfaceWire")
      self.docs = try c.value("docs")
      self.made = try c.value("made")
      self.members = try c.value("members")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.docs, as: "docs")
      try c.encode(self.made, as: "made")
      try c.encode(self.members, as: "members")
    }
  }
  /// `storage_members_item` of the model `client_surface`.
  public struct ClientSurfaceStorageMembersItem: Codable, Sendable, Hashable {
    public let member: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["member"], in: "ProtocolData.ClientSurfaceStorageMembersItem")
      self.member = try c.value("member")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
    }
  }
  /// `storage` of the model `client_surface`.
  public struct ClientSurfaceStorage: Codable, Sendable, Hashable {
    public let docs: String
    public let made: [String: String]
    public let members: [ClientSurfaceStorageMembersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["docs", "made", "members"], in: "ProtocolData.ClientSurfaceStorage")
      self.docs = try c.value("docs")
      self.made = try c.value("made")
      self.members = try c.value("members")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.docs, as: "docs")
      try c.encode(self.made, as: "made")
      try c.encode(self.members, as: "members")
    }
  }
  /// `reader` of the model `client_surface`.
  public struct ClientSurfaceReader: Codable, Sendable, Hashable {
    public let member: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["member", "kind"], in: "ProtocolData.ClientSurfaceReader")
      self.member = try c.value("member")
      try c.fixed("kind", "reader")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encode("reader", as: "kind")
    }
  }
  /// `modules_item_members_item_function` of the model `client_surface`.
  public struct ClientSurfaceModulesItemMembersItemFunction: Codable, Sendable, Hashable {
    public let member: String
    public let named: [String: String]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["member", "kind", "named"], in: "ProtocolData.ClientSurfaceModulesItemMembersItemFunction")
      self.member = try c.value("member")
      try c.fixed("kind", "function")
      self.named = try c.ifPresent("named")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encode("function", as: "kind")
      try c.encodeIfPresent(self.named, as: "named")
    }
  }
  /// `modules_item_members_item_type` of the model `client_surface`.
  public struct ClientSurfaceModulesItemMembersItemType: Codable, Sendable, Hashable {
    public let member: String
    public let named: [String: String]?
    public let fieldsNamed: [String: [String: String]]?
    public let fields: [String]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["member", "kind", "named", "fieldsNamed", "fields"],
        in: "ProtocolData.ClientSurfaceModulesItemMembersItemType")
      self.member = try c.value("member")
      try c.fixed("kind", "type")
      self.named = try c.ifPresent("named")
      self.fieldsNamed = try c.ifPresent("fieldsNamed")
      self.fields = try c.ifPresent("fields")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encode("type", as: "kind")
      try c.encodeIfPresent(self.named, as: "named")
      try c.encodeIfPresent(self.fieldsNamed, as: "fieldsNamed")
      try c.encodeIfPresent(self.fields, as: "fields")
    }
  }
  /// `names` of the model `client_surface`.
  public struct ClientSurfaceNames: Codable, Sendable, Hashable {
    public let repliesOf: [String]
    public let channels: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["repliesOf", "channels"], in: "ProtocolData.ClientSurfaceNames")
      self.repliesOf = try c.value("repliesOf")
      self.channels = try c.value("channels")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.repliesOf, as: "repliesOf")
      try c.encode(self.channels, as: "channels")
    }
  }
  /// `constant` of the model `client_surface`.
  public struct ClientSurfaceConstant: Codable, Sendable, Hashable {
    public let member: String
    public let named: [String: String]?
    public let names: ClientSurfaceNames?
    public let value: JSONValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["member", "kind", "named", "names", "value"], in: "ProtocolData.ClientSurfaceConstant")
      self.member = try c.value("member")
      try c.fixed("kind", "constant")
      self.named = try c.ifPresent("named")
      self.names = try c.ifPresent("names")
      self.value = try c.ifPresent("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encode("constant", as: "kind")
      try c.encodeIfPresent(self.named, as: "named")
      try c.encodeIfPresent(self.names, as: "names")
      try c.encodeIfPresent(self.value, as: "value")
    }
  }
  /// `modules_item_members_item` of the model `client_surface`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientSurfaceModulesItemMembersItem: Codable, Sendable, Hashable {
    case reader(ClientSurfaceReader)
    case function(ClientSurfaceModulesItemMembersItemFunction)
    case type(ClientSurfaceModulesItemMembersItemType)
    case constant(ClientSurfaceConstant)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["member", "kind"], allowed: ["member", "kind"],
          fixed: [.init(property: "kind", values: [.text("reader")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["member", "kind"], allowed: ["member", "kind", "named"],
          fixed: [.init(property: "kind", values: [.text("function")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["member", "kind"],
          allowed: ["member", "kind", "named", "fieldsNamed", "fields"],
          fixed: [.init(property: "kind", values: [.text("type")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["member", "kind"],
          allowed: ["member", "kind", "named", "names", "value"],
          fixed: [.init(property: "kind", values: [.text("constant")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientSurfaceModulesItemMembersItem",
        members: Self.members,
        variants: [
          ("reader", { decoder in try Self.reader(ClientSurfaceReader(from: decoder)) }),
          (
            "function",
            { decoder in
              try Self.function(ClientSurfaceModulesItemMembersItemFunction(from: decoder))
            }
          ),
          (
            "type",
            { decoder in try Self.type(ClientSurfaceModulesItemMembersItemType(from: decoder)) }
          ),
          ("constant", { decoder in try Self.constant(ClientSurfaceConstant(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .reader(let value): try value.encode(to: encoder)
      case .function(let value): try value.encode(to: encoder)
      case .type(let value): try value.encode(to: encoder)
      case .constant(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `modules_item` of the model `client_surface`.
  public struct ClientSurfaceModulesItem: Codable, Sendable, Hashable {
    public let module: String
    public let docs: String
    public let members: [ClientSurfaceModulesItemMembersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["module", "docs", "members"], in: "ProtocolData.ClientSurfaceModulesItem")
      self.module = try c.value("module")
      self.docs = try c.value("docs")
      self.members = try c.value("members")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.module, as: "module")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.members, as: "members")
    }
  }
  /// `clock_item` of the model `client_surface`.
  public struct ClientSurfaceClockItem: Codable, Sendable, Hashable {
    public let source: String
    public let docs: String
    public let typeWords: [String]
    public let outside: [String: String]
    public let takes: [String: [String: [String]]]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["source", "docs", "typeWords", "outside", "takes"],
        in: "ProtocolData.ClientSurfaceClockItem")
      self.source = try c.value("source")
      self.docs = try c.value("docs")
      self.typeWords = try c.value("typeWords")
      self.outside = try c.value("outside")
      self.takes = try c.value("takes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.source, as: "source")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.typeWords, as: "typeWords")
      try c.encode(self.outside, as: "outside")
      try c.encode(self.takes, as: "takes")
    }
  }
  /// The table, as its schema's model `client_surface` states it.
  public struct ClientSurfaceTable: Codable, Sendable, Hashable {
    public let comment: String
    public let shapes: ClientSurfaceShapes
    public let via: ClientSurfaceVia
    public let fixtures: ClientSurfaceFixtures
    public let namespaces: [ClientSurfaceNamespacesItem]
    public let worker: [ClientSurfaceWorkerItem]
    public let stateUnits: [ClientSurfaceStateUnitsItem]
    public let wire: ClientSurfaceWire
    public let storage: ClientSurfaceStorage
    public let modules: [ClientSurfaceModulesItem]
    public let clock: [ClientSurfaceClockItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "shapes", "via", "fixtures", "namespaces", "worker", "stateUnits", "wire",
          "storage", "modules", "clock",
        ], in: "ProtocolData.ClientSurfaceTable")
      self.comment = try c.value("$comment")
      self.shapes = try c.value("shapes")
      self.via = try c.value("via")
      self.fixtures = try c.value("fixtures")
      self.namespaces = try c.value("namespaces")
      self.worker = try c.value("worker")
      self.stateUnits = try c.value("stateUnits")
      self.wire = try c.value("wire")
      self.storage = try c.value("storage")
      self.modules = try c.value("modules")
      self.clock = try c.value("clock")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.shapes, as: "shapes")
      try c.encode(self.via, as: "via")
      try c.encode(self.fixtures, as: "fixtures")
      try c.encode(self.namespaces, as: "namespaces")
      try c.encode(self.worker, as: "worker")
      try c.encode(self.stateUnits, as: "stateUnits")
      try c.encode(self.wire, as: "wire")
      try c.encode(self.storage, as: "storage")
      try c.encode(self.modules, as: "modules")
      try c.encode(self.clock, as: "clock")
    }
  }
  /// `retry_budget` of the model `client_timing`.
  public struct ClientTimingRetryBudget: Codable, Sendable, Hashable {
    public let attempts: Int
    public let initialDelayMs: Int
    public let maxDelayMs: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["attempts", "initialDelayMs", "maxDelayMs"], in: "ProtocolData.ClientTimingRetryBudget")
      self.attempts = try c.value("attempts")
      self.initialDelayMs = try c.value("initialDelayMs")
      self.maxDelayMs = try c.value("maxDelayMs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.attempts, as: "attempts")
      try c.encode(self.initialDelayMs, as: "initialDelayMs")
      try c.encode(self.maxDelayMs, as: "maxDelayMs")
    }
  }
  /// `item_value` of the model `client_timing`: one of its members, read as the one UnionSignature finds.
  public indirect enum ClientTimingItemValue: Codable, Sendable, Hashable {
    case integer(Int)
    case object(ClientTimingRetryBudget)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .integer, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["attempts", "initialDelayMs", "maxDelayMs"],
          allowed: ["attempts", "initialDelayMs", "maxDelayMs"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ClientTimingItemValue", members: Self.members,
        variants: [
          ("integer", { decoder in try Self.integer(Int(from: decoder)) }),
          ("object", { decoder in try Self.object(ClientTimingRetryBudget(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .integer(let value): try value.encode(to: encoder)
      case .object(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `record` of the model `client_timing`.
  public enum ClientTimingRecord: String, Codable, Sendable, CaseIterable {
    case client = "client"
    case transport = "transport"
  }
  /// `timing_item` of the model `client_timing`.
  public struct ClientTimingTimingItem: Codable, Sendable, Hashable {
    public let name: String
    public let value: ClientTimingItemValue
    public let record: ClientTimingRecord?
    public let member: String?
    public let docs: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "value", "record", "member", "docs"], in: "ProtocolData.ClientTimingTimingItem")
      self.name = try c.value("name")
      self.value = try c.value("value")
      self.record = try c.ifPresent("record")
      self.member = try c.ifPresent("member")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.value, as: "value")
      try c.encodeIfPresent(self.record, as: "record")
      try c.encodeIfPresent(self.member, as: "member")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// The table, as its schema's model `client_timing` states it.
  public struct ClientTimingTable: Codable, Sendable, Hashable {
    public let comment: String
    public let timing: [ClientTimingTimingItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "timing"], in: "ProtocolData.ClientTimingTable")
      self.comment = try c.value("$comment")
      self.timing = try c.value("timing")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.timing, as: "timing")
    }
  }
  /// `line` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesLine: Codable, Sendable, Hashable {
    public let line: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "line"], in: "ProtocolData.ControlLeanSequenceCasesLine")
      try c.fixed("what", "line")
      self.line = try c.value("line")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("line", as: "what")
      try c.encode(self.line, as: "line")
    }
  }
  /// `close` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesClose: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what"], in: "ProtocolData.ControlLeanSequenceCasesClose")
      try c.fixed("what", "close")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("close", as: "what")
    }
  }
  /// `tell` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesTell: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "operation"], in: "ProtocolData.ControlLeanSequenceCasesTell")
      try c.fixed("what", "tell")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("tell", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `give_up_turn` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesGiveUpTurn: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["what", "operation"], in: "ProtocolData.ControlLeanSequenceCasesGiveUpTurn")
      try c.fixed("what", "give-up-turn")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("give-up-turn", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `finish` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesFinish: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "operation"], in: "ProtocolData.ControlLeanSequenceCasesFinish")
      try c.fixed("what", "finish")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("finish", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `control_sequence_cases_does` of the model `control_lean_sequence_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ControlLeanSequenceCasesControlSequenceCasesDoes: Codable, Sendable, Hashable
  {
    case line(ControlLeanSequenceCasesLine)
    case close(ControlLeanSequenceCasesClose)
    case tell(ControlLeanSequenceCasesTell)
    case giveUpTurn(ControlLeanSequenceCasesGiveUpTurn)
    case finish(ControlLeanSequenceCasesFinish)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["what", "line"], allowed: ["what", "line"],
          fixed: [.init(property: "what", values: [.text("line")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what"], allowed: ["what"],
          fixed: [.init(property: "what", values: [.text("close")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("tell")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("give-up-turn")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("finish")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ControlLeanSequenceCasesControlSequenceCasesDoes",
        members: Self.members,
        variants: [
          ("line", { decoder in try Self.line(ControlLeanSequenceCasesLine(from: decoder)) }),
          ("close", { decoder in try Self.close(ControlLeanSequenceCasesClose(from: decoder)) }),
          ("tell", { decoder in try Self.tell(ControlLeanSequenceCasesTell(from: decoder)) }),
          (
            "giveUpTurn",
            { decoder in try Self.giveUpTurn(ControlLeanSequenceCasesGiveUpTurn(from: decoder)) }
          ),
          ("finish", { decoder in try Self.finish(ControlLeanSequenceCasesFinish(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .line(let value): try value.encode(to: encoder)
      case .close(let value): try value.encode(to: encoder)
      case .tell(let value): try value.encode(to: encoder)
      case .giveUpTurn(let value): try value.encode(to: encoder)
      case .finish(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `begins` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesBegins: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "operation"], in: "ProtocolData.ControlLeanSequenceCasesBegins")
      try c.fixed("what", "begins")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("begins", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `told` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesTold: Codable, Sendable, Hashable {
    public let id: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "id"], in: "ProtocolData.ControlLeanSequenceCasesTold")
      try c.fixed("what", "told")
      self.id = try c.value("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("told", as: "what")
      try c.encode(self.id, as: "id")
    }
  }
  /// `control_request_cases_answer` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesControlRequestCasesAnswer: Codable, Sendable, Hashable {
    public let id: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "result"], in: "ProtocolData.ControlLeanSequenceCasesControlRequestCasesAnswer")
      self.id = try c.value("id")
      try c.fixed("result", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(true, as: "result")
    }
  }
  /// `result` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesResult: Codable, Sendable, Hashable {
    public let answer: ControlLeanSequenceCasesControlRequestCasesAnswer
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "answer"], in: "ProtocolData.ControlLeanSequenceCasesResult")
      try c.fixed("what", "result")
      self.answer = try c.value("answer")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("result", as: "what")
      try c.encode(self.answer, as: "answer")
    }
  }
  /// `control_request_cases_data` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesControlRequestCasesData: Codable, Sendable, Hashable {
    public let code: String
    public let retryable: Bool
    public let fields: [String]?
    public let supported: [String]?
    public let mayStillRun: Bool?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["code", "retryable", "fields", "supported", "mayStillRun"],
        in: "ProtocolData.ControlLeanSequenceCasesControlRequestCasesData")
      self.code = try c.value("code")
      self.retryable = try c.value("retryable")
      self.fields = try c.ifPresent("fields")
      self.supported = try c.ifPresent("supported")
      self.mayStillRun = try c.ifPresent("mayStillRun")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.code, as: "code")
      try c.encode(self.retryable, as: "retryable")
      try c.encodeIfPresent(self.fields, as: "fields")
      try c.encodeIfPresent(self.supported, as: "supported")
      try c.encodeIfPresent(self.mayStillRun, as: "mayStillRun")
    }
  }
  /// `control_request_cases_error` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesControlRequestCasesError: Codable, Sendable, Hashable {
    public let code: Int
    public let data: ControlLeanSequenceCasesControlRequestCasesData?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["code", "data"], in: "ProtocolData.ControlLeanSequenceCasesControlRequestCasesError")
      self.code = try c.value("code")
      self.data = try c.ifPresent("data")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.code, as: "code")
      try c.encodeIfPresent(self.data, as: "data")
    }
  }
  /// `control_request_cases_item_answer` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesControlRequestCasesItemAnswer: Codable, Sendable, Hashable {
    public let id: JSONValue
    public let error: ControlLeanSequenceCasesControlRequestCasesError
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "error"], in: "ProtocolData.ControlLeanSequenceCasesControlRequestCasesItemAnswer")
      self.id = try c.value("id")
      self.error = try c.value("error")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.error, as: "error")
    }
  }
  /// `error` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesError: Codable, Sendable, Hashable {
    public let answer: ControlLeanSequenceCasesControlRequestCasesItemAnswer
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "answer"], in: "ProtocolData.ControlLeanSequenceCasesError")
      try c.fixed("what", "error")
      self.answer = try c.value("answer")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("error", as: "what")
      try c.encode(self.answer, as: "answer")
    }
  }
  /// `exits` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesExits: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what"], in: "ProtocolData.ControlLeanSequenceCasesExits")
      try c.fixed("what", "exits")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("exits", as: "what")
    }
  }
  /// `control_sequence_cases_seen_item` of the model `control_lean_sequence_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ControlLeanSequenceCasesControlSequenceCasesSeenItem: Codable, Sendable,
    Hashable
  {
    case begins(ControlLeanSequenceCasesBegins)
    case told(ControlLeanSequenceCasesTold)
    case result(ControlLeanSequenceCasesResult)
    case error(ControlLeanSequenceCasesError)
    case exits(ControlLeanSequenceCasesExits)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("begins")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "id"], allowed: ["what", "id"],
          fixed: [.init(property: "what", values: [.text("told")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "answer"], allowed: ["what", "answer"],
          fixed: [.init(property: "what", values: [.text("result")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "answer"], allowed: ["what", "answer"],
          fixed: [.init(property: "what", values: [.text("error")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what"], allowed: ["what"],
          fixed: [.init(property: "what", values: [.text("exits")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ControlLeanSequenceCasesControlSequenceCasesSeenItem",
        members: Self.members,
        variants: [
          ("begins", { decoder in try Self.begins(ControlLeanSequenceCasesBegins(from: decoder)) }),
          ("told", { decoder in try Self.told(ControlLeanSequenceCasesTold(from: decoder)) }),
          ("result", { decoder in try Self.result(ControlLeanSequenceCasesResult(from: decoder)) }),
          ("error", { decoder in try Self.error(ControlLeanSequenceCasesError(from: decoder)) }),
          ("exits", { decoder in try Self.exits(ControlLeanSequenceCasesExits(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .begins(let value): try value.encode(to: encoder)
      case .told(let value): try value.encode(to: encoder)
      case .result(let value): try value.encode(to: encoder)
      case .error(let value): try value.encode(to: encoder)
      case .exits(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `control_sequence_cases_steps_item` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesControlSequenceCasesStepsItem: Codable, Sendable, Hashable {
    public let does: ControlLeanSequenceCasesControlSequenceCasesDoes
    public let seen: [ControlLeanSequenceCasesControlSequenceCasesSeenItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["does", "seen"], in: "ProtocolData.ControlLeanSequenceCasesControlSequenceCasesStepsItem")
      self.does = try c.value("does")
      self.seen = try c.value("seen")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.does, as: "does")
      try c.encode(self.seen, as: "seen")
    }
  }
  /// `cases_item` of the model `control_lean_sequence_cases`.
  public struct ControlLeanSequenceCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let axioms: [String]
    public let steps: [ControlLeanSequenceCasesControlSequenceCasesStepsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "axioms", "steps"], in: "ProtocolData.ControlLeanSequenceCasesCasesItem")
      self.why = try c.value("why")
      self.axioms = try c.value("axioms")
      self.steps = try c.value("steps")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.axioms, as: "axioms")
      try c.encode(self.steps, as: "steps")
    }
  }
  /// The table, as its schema's model `control_lean_sequence_cases` states it.
  public struct ControlLeanSequenceCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ControlLeanSequenceCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ControlLeanSequenceCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `methods_item` of the model `control_methods`.
  public struct ControlMethodsMethodsItem: Codable, Sendable, Hashable {
    public let name: String
    public let params: String
    public let result: String
    public let exclusive: Bool
    public let givesUpTurn: Bool
    public let sends: [String]
    public let docs: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "params", "result", "exclusive", "givesUpTurn", "sends", "docs"],
        in: "ProtocolData.ControlMethodsMethodsItem")
      self.name = try c.value("name")
      self.params = try c.value("params")
      self.result = try c.value("result")
      self.exclusive = try c.value("exclusive")
      self.givesUpTurn = try c.value("givesUpTurn")
      self.sends = try c.value("sends")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.params, as: "params")
      try c.encode(self.result, as: "result")
      try c.encode(self.exclusive, as: "exclusive")
      try c.encode(self.givesUpTurn, as: "givesUpTurn")
      try c.encode(self.sends, as: "sends")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// `control_sender` of the model `control_methods`.
  public enum ControlMethodsControlSender: String, Codable, Sendable, CaseIterable {
    case client = "client"
    case launcher = "launcher"
  }
  /// `notifications_item` of the model `control_methods`.
  public struct ControlMethodsNotificationsItem: Codable, Sendable, Hashable {
    public let name: String
    public let from: ControlMethodsControlSender
    public let params: String
    public let docs: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "from", "params", "docs"], in: "ProtocolData.ControlMethodsNotificationsItem")
      self.name = try c.value("name")
      self.from = try c.value("from")
      self.params = try c.value("params")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.from, as: "from")
      try c.encode(self.params, as: "params")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// The table, as its schema's model `control_methods` states it.
  public struct ControlMethodsTable: Codable, Sendable, Hashable {
    public let comment: String
    public let apiVersion: String
    public let errorData: String
    public let methods: [ControlMethodsMethodsItem]
    public let notifications: [ControlMethodsNotificationsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "apiVersion", "errorData", "methods", "notifications"],
        in: "ProtocolData.ControlMethodsTable")
      self.comment = try c.value("$comment")
      self.apiVersion = try c.value("apiVersion")
      self.errorData = try c.value("errorData")
      self.methods = try c.value("methods")
      self.notifications = try c.value("notifications")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.apiVersion, as: "apiVersion")
      try c.encode(self.errorData, as: "errorData")
      try c.encode(self.methods, as: "methods")
      try c.encode(self.notifications, as: "notifications")
    }
  }
  /// `result` of the model `control_request_cases`.
  public struct ControlRequestCasesResult: Codable, Sendable, Hashable {
    public let id: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["id", "result"], in: "ProtocolData.ControlRequestCasesResult")
      self.id = try c.value("id")
      try c.fixed("result", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(true, as: "result")
    }
  }
  /// `data` of the model `control_request_cases`.
  public struct ControlRequestCasesData: Codable, Sendable, Hashable {
    public let code: String
    public let retryable: Bool
    public let fields: [String]?
    public let supported: [String]?
    public let mayStillRun: Bool?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["code", "retryable", "fields", "supported", "mayStillRun"],
        in: "ProtocolData.ControlRequestCasesData")
      self.code = try c.value("code")
      self.retryable = try c.value("retryable")
      self.fields = try c.ifPresent("fields")
      self.supported = try c.ifPresent("supported")
      self.mayStillRun = try c.ifPresent("mayStillRun")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.code, as: "code")
      try c.encode(self.retryable, as: "retryable")
      try c.encodeIfPresent(self.fields, as: "fields")
      try c.encodeIfPresent(self.supported, as: "supported")
      try c.encodeIfPresent(self.mayStillRun, as: "mayStillRun")
    }
  }
  /// `error_error` of the model `control_request_cases`.
  public struct ControlRequestCasesErrorError: Codable, Sendable, Hashable {
    public let code: Int
    public let data: ControlRequestCasesData?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["code", "data"], in: "ProtocolData.ControlRequestCasesErrorError")
      self.code = try c.value("code")
      self.data = try c.ifPresent("data")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.code, as: "code")
      try c.encodeIfPresent(self.data, as: "data")
    }
  }
  /// `error` of the model `control_request_cases`.
  public struct ControlRequestCasesError: Codable, Sendable, Hashable {
    public let id: JSONValue
    public let error: ControlRequestCasesErrorError
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["id", "error"], in: "ProtocolData.ControlRequestCasesError")
      self.id = try c.value("id")
      self.error = try c.value("error")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.error, as: "error")
    }
  }
  /// `answer` of the model `control_request_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ControlRequestCasesAnswer: Codable, Sendable, Hashable {
    case result(ControlRequestCasesResult)
    case error(ControlRequestCasesError)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["id", "result"], allowed: ["id", "result"],
          fixed: [.init(property: "result", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["id", "error"], allowed: ["id", "error"], fixed: [], values: nil
        )
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ControlRequestCasesAnswer", members: Self.members,
        variants: [
          ("result", { decoder in try Self.result(ControlRequestCasesResult(from: decoder)) }),
          ("error", { decoder in try Self.error(ControlRequestCasesError(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .result(let value): try value.encode(to: encoder)
      case .error(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `control_request_cases`.
  public struct ControlRequestCasesCasesItem: Codable, Sendable, Hashable {
    public let name: String
    public let line: String
    public let answer: ControlRequestCasesAnswer?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "line", "answer"], in: "ProtocolData.ControlRequestCasesCasesItem")
      self.name = try c.value("name")
      self.line = try c.value("line")
      self.answer = try c.value("answer")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.line, as: "line")
      try c.encode(self.answer, as: "answer")
    }
  }
  /// The table, as its schema's model `control_request_cases` states it.
  public struct ControlRequestCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ControlRequestCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ControlRequestCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `line` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesLine: Codable, Sendable, Hashable {
    public let line: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "line"], in: "ProtocolData.ControlSequenceCasesLine")
      try c.fixed("what", "line")
      self.line = try c.value("line")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("line", as: "what")
      try c.encode(self.line, as: "line")
    }
  }
  /// `close` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesClose: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what"], in: "ProtocolData.ControlSequenceCasesClose")
      try c.fixed("what", "close")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("close", as: "what")
    }
  }
  /// `tell` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesTell: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "operation"], in: "ProtocolData.ControlSequenceCasesTell")
      try c.fixed("what", "tell")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("tell", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `give_up_turn` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesGiveUpTurn: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "operation"], in: "ProtocolData.ControlSequenceCasesGiveUpTurn")
      try c.fixed("what", "give-up-turn")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("give-up-turn", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `finish` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesFinish: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "operation"], in: "ProtocolData.ControlSequenceCasesFinish")
      try c.fixed("what", "finish")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("finish", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `does` of the model `control_sequence_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ControlSequenceCasesDoes: Codable, Sendable, Hashable {
    case line(ControlSequenceCasesLine)
    case close(ControlSequenceCasesClose)
    case tell(ControlSequenceCasesTell)
    case giveUpTurn(ControlSequenceCasesGiveUpTurn)
    case finish(ControlSequenceCasesFinish)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["what", "line"], allowed: ["what", "line"],
          fixed: [.init(property: "what", values: [.text("line")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what"], allowed: ["what"],
          fixed: [.init(property: "what", values: [.text("close")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("tell")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("give-up-turn")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("finish")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ControlSequenceCasesDoes", members: Self.members,
        variants: [
          ("line", { decoder in try Self.line(ControlSequenceCasesLine(from: decoder)) }),
          ("close", { decoder in try Self.close(ControlSequenceCasesClose(from: decoder)) }),
          ("tell", { decoder in try Self.tell(ControlSequenceCasesTell(from: decoder)) }),
          (
            "giveUpTurn",
            { decoder in try Self.giveUpTurn(ControlSequenceCasesGiveUpTurn(from: decoder)) }
          ),
          ("finish", { decoder in try Self.finish(ControlSequenceCasesFinish(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .line(let value): try value.encode(to: encoder)
      case .close(let value): try value.encode(to: encoder)
      case .tell(let value): try value.encode(to: encoder)
      case .giveUpTurn(let value): try value.encode(to: encoder)
      case .finish(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `begins` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesBegins: Codable, Sendable, Hashable {
    public let operation: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "operation"], in: "ProtocolData.ControlSequenceCasesBegins")
      try c.fixed("what", "begins")
      self.operation = try c.value("operation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("begins", as: "what")
      try c.encode(self.operation, as: "operation")
    }
  }
  /// `told` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesTold: Codable, Sendable, Hashable {
    public let id: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "id"], in: "ProtocolData.ControlSequenceCasesTold")
      try c.fixed("what", "told")
      self.id = try c.value("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("told", as: "what")
      try c.encode(self.id, as: "id")
    }
  }
  /// `control_request_cases_answer` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesControlRequestCasesAnswer: Codable, Sendable, Hashable {
    public let id: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "result"], in: "ProtocolData.ControlSequenceCasesControlRequestCasesAnswer")
      self.id = try c.value("id")
      try c.fixed("result", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(true, as: "result")
    }
  }
  /// `result` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesResult: Codable, Sendable, Hashable {
    public let answer: ControlSequenceCasesControlRequestCasesAnswer
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "answer"], in: "ProtocolData.ControlSequenceCasesResult")
      try c.fixed("what", "result")
      self.answer = try c.value("answer")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("result", as: "what")
      try c.encode(self.answer, as: "answer")
    }
  }
  /// `control_request_cases_data` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesControlRequestCasesData: Codable, Sendable, Hashable {
    public let code: String
    public let retryable: Bool
    public let fields: [String]?
    public let supported: [String]?
    public let mayStillRun: Bool?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["code", "retryable", "fields", "supported", "mayStillRun"],
        in: "ProtocolData.ControlSequenceCasesControlRequestCasesData")
      self.code = try c.value("code")
      self.retryable = try c.value("retryable")
      self.fields = try c.ifPresent("fields")
      self.supported = try c.ifPresent("supported")
      self.mayStillRun = try c.ifPresent("mayStillRun")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.code, as: "code")
      try c.encode(self.retryable, as: "retryable")
      try c.encodeIfPresent(self.fields, as: "fields")
      try c.encodeIfPresent(self.supported, as: "supported")
      try c.encodeIfPresent(self.mayStillRun, as: "mayStillRun")
    }
  }
  /// `control_request_cases_error` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesControlRequestCasesError: Codable, Sendable, Hashable {
    public let code: Int
    public let data: ControlSequenceCasesControlRequestCasesData?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["code", "data"], in: "ProtocolData.ControlSequenceCasesControlRequestCasesError")
      self.code = try c.value("code")
      self.data = try c.ifPresent("data")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.code, as: "code")
      try c.encodeIfPresent(self.data, as: "data")
    }
  }
  /// `control_request_cases_item_answer` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesControlRequestCasesItemAnswer: Codable, Sendable, Hashable {
    public let id: JSONValue
    public let error: ControlSequenceCasesControlRequestCasesError
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "error"], in: "ProtocolData.ControlSequenceCasesControlRequestCasesItemAnswer")
      self.id = try c.value("id")
      self.error = try c.value("error")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.error, as: "error")
    }
  }
  /// `error` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesError: Codable, Sendable, Hashable {
    public let answer: ControlSequenceCasesControlRequestCasesItemAnswer
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what", "answer"], in: "ProtocolData.ControlSequenceCasesError")
      try c.fixed("what", "error")
      self.answer = try c.value("answer")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("error", as: "what")
      try c.encode(self.answer, as: "answer")
    }
  }
  /// `exits` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesExits: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["what"], in: "ProtocolData.ControlSequenceCasesExits")
      try c.fixed("what", "exits")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("exits", as: "what")
    }
  }
  /// `seen_item` of the model `control_sequence_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ControlSequenceCasesSeenItem: Codable, Sendable, Hashable {
    case begins(ControlSequenceCasesBegins)
    case told(ControlSequenceCasesTold)
    case result(ControlSequenceCasesResult)
    case error(ControlSequenceCasesError)
    case exits(ControlSequenceCasesExits)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["what", "operation"], allowed: ["what", "operation"],
          fixed: [.init(property: "what", values: [.text("begins")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "id"], allowed: ["what", "id"],
          fixed: [.init(property: "what", values: [.text("told")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "answer"], allowed: ["what", "answer"],
          fixed: [.init(property: "what", values: [.text("result")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what", "answer"], allowed: ["what", "answer"],
          fixed: [.init(property: "what", values: [.text("error")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["what"], allowed: ["what"],
          fixed: [.init(property: "what", values: [.text("exits")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ControlSequenceCasesSeenItem", members: Self.members,
        variants: [
          ("begins", { decoder in try Self.begins(ControlSequenceCasesBegins(from: decoder)) }),
          ("told", { decoder in try Self.told(ControlSequenceCasesTold(from: decoder)) }),
          ("result", { decoder in try Self.result(ControlSequenceCasesResult(from: decoder)) }),
          ("error", { decoder in try Self.error(ControlSequenceCasesError(from: decoder)) }),
          ("exits", { decoder in try Self.exits(ControlSequenceCasesExits(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .begins(let value): try value.encode(to: encoder)
      case .told(let value): try value.encode(to: encoder)
      case .result(let value): try value.encode(to: encoder)
      case .error(let value): try value.encode(to: encoder)
      case .exits(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `steps_item` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesStepsItem: Codable, Sendable, Hashable {
    public let does: ControlSequenceCasesDoes
    public let seen: [ControlSequenceCasesSeenItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["does", "seen"], in: "ProtocolData.ControlSequenceCasesStepsItem")
      self.does = try c.value("does")
      self.seen = try c.value("seen")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.does, as: "does")
      try c.encode(self.seen, as: "seen")
    }
  }
  /// `cases_item` of the model `control_sequence_cases`.
  public struct ControlSequenceCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let steps: [ControlSequenceCasesStepsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "steps"], in: "ProtocolData.ControlSequenceCasesCasesItem")
      self.why = try c.value("why")
      self.steps = try c.value("steps")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.steps, as: "steps")
    }
  }
  /// The table, as its schema's model `control_sequence_cases` states it.
  public struct ControlSequenceCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ControlSequenceCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ControlSequenceCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `refuses_item` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesRefusesItem: Codable, Sendable, Hashable {
    public let log: String
    public let sequence: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["log", "sequence"], in: "ProtocolData.FollowerFollowCasesRefusesItem")
      self.log = try c.value("log")
      self.sequence = try c.value("sequence")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.log, as: "log")
      try c.encode(self.sequence, as: "sequence")
    }
  }
  /// `fails_item` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesFailsItem: Codable, Sendable, Hashable {
    public let log: String
    public let sequence: Int
    public let times: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["log", "sequence", "times"], in: "ProtocolData.FollowerFollowCasesFailsItem")
      self.log = try c.value("log")
      self.sequence = try c.value("sequence")
      self.times = try c.value("times")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.log, as: "log")
      try c.encode(self.sequence, as: "sequence")
      try c.encode(self.times, as: "times")
    }
  }
  /// `fold` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesFold: Codable, Sendable, Hashable {
    public let uses: [String]
    public let refuses: [FollowerFollowCasesRefusesItem]
    public let fails: [FollowerFollowCasesFailsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["uses", "refuses", "fails"], in: "ProtocolData.FollowerFollowCasesFold")
      self.uses = try c.value("uses")
      self.refuses = try c.value("refuses")
      self.fails = try c.value("fails")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.uses, as: "uses")
      try c.encode(self.refuses, as: "refuses")
      try c.encode(self.fails, as: "fails")
    }
  }
  /// `bus_registry_kind` of the model `follower_follow_cases`.
  public enum FollowerFollowCasesBusRegistryKind: String, Codable, Sendable, CaseIterable {
    case resource = "resource"
    case vocabulary = "vocabulary"
    case principal = "principal"
    case conversation = "conversation"
  }
  /// `with_no_cursor` of the model `follower_follow_cases`.
  public enum FollowerFollowCasesWithNoCursor: String, Codable, Sendable, CaseIterable {
    case fromTheFirst = "from-the-first"
    case ownStart = "own-start"
  }
  /// `start` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesStart: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["start"], in: "ProtocolData.FollowerFollowCasesStart")
      try c.fixed("start", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "start")
    }
  }
  /// `record_record` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesRecordRecord: Codable, Sendable, Hashable {
    public let log: String
    public let type: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["log", "type"], in: "ProtocolData.FollowerFollowCasesRecordRecord")
      self.log = try c.value("log")
      self.type = try c.value("type")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.log, as: "log")
      try c.encode(self.type, as: "type")
    }
  }
  /// `record` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesRecord: Codable, Sendable, Hashable {
    public let record: FollowerFollowCasesRecordRecord
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["record"], in: "ProtocolData.FollowerFollowCasesRecord")
      self.record = try c.value("record")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.record, as: "record")
    }
  }
  /// `deliver` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesDeliver: Codable, Sendable, Hashable {
    public let deliver: FollowerFollowCasesRefusesItem
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["deliver"], in: "ProtocolData.FollowerFollowCasesDeliver")
      self.deliver = try c.value("deliver")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.deliver, as: "deliver")
    }
  }
  /// `drop` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesDrop: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["drop"], in: "ProtocolData.FollowerFollowCasesDrop")
      try c.fixed("drop", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "drop")
    }
  }
  /// `reopen` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesReopen: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["reopen"], in: "ProtocolData.FollowerFollowCasesReopen")
      try c.fixed("reopen", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "reopen")
    }
  }
  /// `steps_item` of the model `follower_follow_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum FollowerFollowCasesStepsItem: Codable, Sendable, Hashable {
    case start(FollowerFollowCasesStart)
    case record(FollowerFollowCasesRecord)
    case deliver(FollowerFollowCasesDeliver)
    case drop(FollowerFollowCasesDrop)
    case reopen(FollowerFollowCasesReopen)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["start"], allowed: ["start"],
          fixed: [.init(property: "start", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["record"], allowed: ["record"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["deliver"], allowed: ["deliver"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["drop"], allowed: ["drop"],
          fixed: [.init(property: "drop", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["reopen"], allowed: ["reopen"],
          fixed: [.init(property: "reopen", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.FollowerFollowCasesStepsItem", members: Self.members,
        variants: [
          ("start", { decoder in try Self.start(FollowerFollowCasesStart(from: decoder)) }),
          ("record", { decoder in try Self.record(FollowerFollowCasesRecord(from: decoder)) }),
          ("deliver", { decoder in try Self.deliver(FollowerFollowCasesDeliver(from: decoder)) }),
          ("drop", { decoder in try Self.drop(FollowerFollowCasesDrop(from: decoder)) }),
          ("reopen", { decoder in try Self.reopen(FollowerFollowCasesReopen(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .start(let value): try value.encode(to: encoder)
      case .record(let value): try value.encode(to: encoder)
      case .deliver(let value): try value.encode(to: encoder)
      case .drop(let value): try value.encode(to: encoder)
      case .reopen(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `how` of the model `follower_follow_cases`.
  public enum FollowerFollowCasesHow: String, Codable, Sendable, CaseIterable {
    case applied = "applied"
    case nothing = "nothing"
    case refused = "refused"
  }
  /// `value_item` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesValueItem: Codable, Sendable, Hashable {
    public let sequence: Int
    public let how: FollowerFollowCasesHow
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["sequence", "how"], in: "ProtocolData.FollowerFollowCasesValueItem")
      self.sequence = try c.value("sequence")
      self.how = try c.value("how")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.sequence, as: "sequence")
      try c.encode(self.how, as: "how")
    }
  }
  /// `cases_item` of the model `follower_follow_cases`.
  public struct FollowerFollowCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let record: [String: [String]]
    public let fold: FollowerFollowCasesFold
    public let follows: [FollowerFollowCasesBusRegistryKind]
    public let cursors: [String: Int]
    public let withNoCursor: FollowerFollowCasesWithNoCursor
    public let steps: [FollowerFollowCasesStepsItem]
    public let taken: [String: [FollowerFollowCasesValueItem]]
    public let cursorsAfter: [String: Int]
    public let stopped: [String]
    public let startedOwnWay: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "record", "fold", "follows", "cursors", "withNoCursor", "steps", "taken",
          "cursorsAfter", "stopped", "startedOwnWay",
        ], in: "ProtocolData.FollowerFollowCasesCasesItem")
      self.why = try c.value("why")
      self.record = try c.value("record")
      self.fold = try c.value("fold")
      self.follows = try c.value("follows")
      self.cursors = try c.value("cursors")
      self.withNoCursor = try c.value("withNoCursor")
      self.steps = try c.value("steps")
      self.taken = try c.value("taken")
      self.cursorsAfter = try c.value("cursorsAfter")
      self.stopped = try c.value("stopped")
      self.startedOwnWay = try c.value("startedOwnWay")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.record, as: "record")
      try c.encode(self.fold, as: "fold")
      try c.encode(self.follows, as: "follows")
      try c.encode(self.cursors, as: "cursors")
      try c.encode(self.withNoCursor, as: "withNoCursor")
      try c.encode(self.steps, as: "steps")
      try c.encode(self.taken, as: "taken")
      try c.encode(self.cursorsAfter, as: "cursorsAfter")
      try c.encode(self.stopped, as: "stopped")
      try c.encode(self.startedOwnWay, as: "startedOwnWay")
    }
  }
  /// The table, as its schema's model `follower_follow_cases` states it.
  public struct FollowerFollowCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [FollowerFollowCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.FollowerFollowCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `motivation` of the model `graph_codec_cases`.
  public enum GraphCodecCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `properties` of the model `graph_codec_cases`.
  public struct GraphCodecCasesProperties: Codable, Sendable, Hashable {
    public let id: String
    public let resourceId: String
    public let type: String
    public let motivation: GraphCodecCasesMotivation
    public let created: String
    public let modified: String?
    public let exact: String?
    public let source: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "resourceId", "type", "motivation", "created", "modified", "exact", "source"],
        in: "ProtocolData.GraphCodecCasesProperties")
      self.id = try c.value("id")
      self.resourceId = try c.value("resourceId")
      self.type = try c.value("type")
      self.motivation = try c.value("motivation")
      self.created = try c.value("created")
      self.modified = try c.ifPresent("modified")
      self.exact = try c.ifPresent("exact")
      self.source = try c.ifPresent("source")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.type, as: "type")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.created, as: "created")
      try c.encodeIfPresent(self.modified, as: "modified")
      try c.encodeIfPresent(self.exact, as: "exact")
      try c.encodeIfPresent(self.source, as: "source")
    }
  }
  /// `instrument` of the model `graph_codec_cases`.
  public struct GraphCodecCasesInstrument: Codable, Sendable, Hashable {
    public let name: String
    public let provider: String?
    public let version: String?
    public let settings: JSONValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "provider", "version", "settings"], in: "ProtocolData.GraphCodecCasesInstrument")
      self.name = try c.value("name")
      self.provider = try c.ifPresent("provider")
      self.version = try c.ifPresent("version")
      self.settings = try c.ifPresent("settings")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encodeIfPresent(self.provider, as: "provider")
      try c.encodeIfPresent(self.version, as: "version")
      try c.encodeIfPresent(self.settings, as: "settings")
    }
  }
  /// `json` of the model `graph_codec_cases`.
  public struct GraphCodecCasesJson: Codable, Sendable, Hashable {
    public let creator: JSONValue
    public let selector: JSONValue?
    public let generator: JSONValue?
    public let instrument: [GraphCodecCasesInstrument]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["creator", "selector", "generator", "instrument"], in: "ProtocolData.GraphCodecCasesJson")
      self.creator = try c.value("creator")
      self.selector = try c.ifPresent("selector")
      self.generator = try c.ifPresent("generator")
      self.instrument = try c.ifPresent("instrument")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.creator, as: "creator")
      try c.encodeIfPresent(self.selector, as: "selector")
      try c.encodeIfPresent(self.generator, as: "generator")
      try c.encodeIfPresent(self.instrument, as: "instrument")
    }
  }
  /// `annotation_stored` of the model `graph_codec_cases`.
  public struct GraphCodecCasesAnnotationStored: Codable, Sendable, Hashable {
    public let annotation: JSONValue
    public let properties: GraphCodecCasesProperties
    public let json: GraphCodecCasesJson
    public let tags: [String]
    public let linksTo: String?
    public let holds: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["annotation", "properties", "json", "tags", "linksTo", "holds"],
        in: "ProtocolData.GraphCodecCasesAnnotationStored")
      self.annotation = try c.value("annotation")
      self.properties = try c.value("properties")
      self.json = try c.value("json")
      self.tags = try c.value("tags")
      self.linksTo = try c.value("linksTo")
      self.holds = try c.value("holds")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.annotation, as: "annotation")
      try c.encode(self.properties, as: "properties")
      try c.encode(self.json, as: "json")
      try c.encode(self.tags, as: "tags")
      try c.encode(self.linksTo, as: "linksTo")
      try c.encode(self.holds, as: "holds")
    }
  }
  /// `read_properties` of the model `graph_codec_cases`.
  public struct GraphCodecCasesReadProperties: Codable, Sendable, Hashable {
    public let id: String?
    public let resourceId: String?
    public let type: String
    public let motivation: GraphCodecCasesMotivation?
    public let created: String?
    public let modified: String?
    public let source: String?
    public let exact: String?
    public let selector: String?
    public let creator: String?
    public let generator: String?
    public let instrument: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "id", "resourceId", "type", "motivation", "created", "modified", "source", "exact",
          "selector", "creator", "generator", "instrument",
        ], in: "ProtocolData.GraphCodecCasesReadProperties")
      self.id = try c.ifPresent("id")
      self.resourceId = try c.ifPresent("resourceId")
      self.type = try c.value("type")
      self.motivation = try c.ifPresent("motivation")
      self.created = try c.ifPresent("created")
      self.modified = try c.ifPresent("modified")
      self.source = try c.ifPresent("source")
      self.exact = try c.ifPresent("exact")
      self.selector = try c.ifPresent("selector")
      self.creator = try c.ifPresent("creator")
      self.generator = try c.ifPresent("generator")
      self.instrument = try c.ifPresent("instrument")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.id, as: "id")
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
      try c.encode(self.type, as: "type")
      try c.encodeIfPresent(self.motivation, as: "motivation")
      try c.encodeIfPresent(self.created, as: "created")
      try c.encodeIfPresent(self.modified, as: "modified")
      try c.encodeIfPresent(self.source, as: "source")
      try c.encodeIfPresent(self.exact, as: "exact")
      try c.encodeIfPresent(self.selector, as: "selector")
      try c.encodeIfPresent(self.creator, as: "creator")
      try c.encodeIfPresent(self.generator, as: "generator")
      try c.encodeIfPresent(self.instrument, as: "instrument")
    }
  }
  /// `read` of the model `graph_codec_cases`.
  public struct GraphCodecCasesRead: Codable, Sendable, Hashable {
    public let properties: GraphCodecCasesReadProperties
    public let tags: [String]
    public let annotation: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["properties", "tags", "annotation"], in: "ProtocolData.GraphCodecCasesRead")
      self.properties = try c.value("properties")
      self.tags = try c.value("tags")
      self.annotation = try c.value("annotation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.properties, as: "properties")
      try c.encode(self.tags, as: "tags")
      try c.encode(self.annotation, as: "annotation")
    }
  }
  /// `refused` of the model `graph_codec_cases`.
  public struct GraphCodecCasesRefused: Codable, Sendable, Hashable {
    public let properties: GraphCodecCasesReadProperties
    public let tags: [String]
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["properties", "tags", "refused"], in: "ProtocolData.GraphCodecCasesRefused")
      self.properties = try c.value("properties")
      self.tags = try c.value("tags")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.properties, as: "properties")
      try c.encode(self.tags, as: "tags")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `annotation_read` of the model `graph_codec_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum GraphCodecCasesAnnotationRead: Codable, Sendable, Hashable {
    case read(GraphCodecCasesRead)
    case refused(GraphCodecCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["properties", "tags", "annotation"],
          allowed: ["properties", "tags", "annotation"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["properties", "tags", "refused"],
          allowed: ["properties", "tags", "refused"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.GraphCodecCasesAnnotationRead", members: Self.members,
        variants: [
          ("read", { decoder in try Self.read(GraphCodecCasesRead(from: decoder)) }),
          ("refused", { decoder in try Self.refused(GraphCodecCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .read(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `updates` of the model `graph_codec_cases`.
  public struct GraphCodecCasesUpdates: Codable, Sendable, Hashable {
    public let body: [JSONValue]?
    public let modified: String?
    public let target: JSONValue?
    public let id: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["body", "modified", "target", "id"], in: "ProtocolData.GraphCodecCasesUpdates")
      self.body = try c.ifPresent("body")
      self.modified = try c.ifPresent("modified")
      self.target = try c.ifPresent("target")
      self.id = try c.ifPresent("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.body, as: "body")
      try c.encodeIfPresent(self.modified, as: "modified")
      try c.encodeIfPresent(self.target, as: "target")
      try c.encodeIfPresent(self.id, as: "id")
    }
  }
  /// `updated` of the model `graph_codec_cases`.
  public struct GraphCodecCasesUpdated: Codable, Sendable, Hashable {
    public let current: JSONValue
    public let updates: GraphCodecCasesUpdates
    public let annotation: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["current", "updates", "annotation"], in: "ProtocolData.GraphCodecCasesUpdated")
      self.current = try c.value("current")
      self.updates = try c.value("updates")
      self.annotation = try c.value("annotation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.current, as: "current")
      try c.encode(self.updates, as: "updates")
      try c.encode(self.annotation, as: "annotation")
    }
  }
  /// `annotation_updated_refused` of the model `graph_codec_cases`.
  public struct GraphCodecCasesAnnotationUpdatedRefused: Codable, Sendable, Hashable {
    public let current: JSONValue
    public let updates: GraphCodecCasesUpdates
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["current", "updates", "refused"],
        in: "ProtocolData.GraphCodecCasesAnnotationUpdatedRefused")
      self.current = try c.value("current")
      self.updates = try c.value("updates")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.current, as: "current")
      try c.encode(self.updates, as: "updates")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `annotation_updated` of the model `graph_codec_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum GraphCodecCasesAnnotationUpdated: Codable, Sendable, Hashable {
    case updated(GraphCodecCasesUpdated)
    case refused(GraphCodecCasesAnnotationUpdatedRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["current", "updates", "annotation"],
          allowed: ["current", "updates", "annotation"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["current", "updates", "refused"],
          allowed: ["current", "updates", "refused"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.GraphCodecCasesAnnotationUpdated",
        members: Self.members,
        variants: [
          ("updated", { decoder in try Self.updated(GraphCodecCasesUpdated(from: decoder)) }),
          (
            "refused",
            { decoder in try Self.refused(GraphCodecCasesAnnotationUpdatedRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .updated(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `made_as` of the model `graph_codec_cases`.
  public enum GraphCodecCasesMadeAs: String, Codable, Sendable, CaseIterable {
    case message = "message"
    case instructions = "instructions"
    case toolDefinitions = "tool-definitions"
  }
  /// `stored_properties` of the model `graph_codec_cases`.
  public struct GraphCodecCasesStoredProperties: Codable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let entityTypes: [String]
    public let format: String
    public let archived: Bool
    public let created: String
    public let contentChecksum: String
    public let storageUri: String?
    public let madeAs: GraphCodecCasesMadeAs?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "id", "name", "entityTypes", "format", "archived", "created", "contentChecksum",
          "storageUri", "madeAs",
        ], in: "ProtocolData.GraphCodecCasesStoredProperties")
      self.id = try c.value("id")
      self.name = try c.value("name")
      self.entityTypes = try c.value("entityTypes")
      self.format = try c.value("format")
      self.archived = try c.value("archived")
      self.created = try c.value("created")
      self.contentChecksum = try c.value("contentChecksum")
      self.storageUri = try c.ifPresent("storageUri")
      self.madeAs = try c.ifPresent("madeAs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.name, as: "name")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.format, as: "format")
      try c.encode(self.archived, as: "archived")
      try c.encode(self.created, as: "created")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.storageUri, as: "storageUri")
      try c.encodeIfPresent(self.madeAs, as: "madeAs")
    }
  }
  /// `stored_json` of the model `graph_codec_cases`.
  public struct GraphCodecCasesStoredJson: Codable, Sendable, Hashable {
    public let creator: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["creator"], in: "ProtocolData.GraphCodecCasesStoredJson")
      self.creator = try c.value("creator")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.creator, as: "creator")
    }
  }
  /// `stored` of the model `graph_codec_cases`.
  public struct GraphCodecCasesStored: Codable, Sendable, Hashable {
    public let resource: JSONValue
    public let properties: GraphCodecCasesStoredProperties
    public let json: GraphCodecCasesStoredJson
    public let holds: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "properties", "json", "holds"], in: "ProtocolData.GraphCodecCasesStored")
      self.resource = try c.value("resource")
      self.properties = try c.value("properties")
      self.json = try c.value("json")
      self.holds = try c.value("holds")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.properties, as: "properties")
      try c.encode(self.json, as: "json")
      try c.encode(self.holds, as: "holds")
    }
  }
  /// `resource_stored_refused` of the model `graph_codec_cases`.
  public struct GraphCodecCasesResourceStoredRefused: Codable, Sendable, Hashable {
    public let resource: JSONValue
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "refused"], in: "ProtocolData.GraphCodecCasesResourceStoredRefused")
      self.resource = try c.value("resource")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `resource_stored` of the model `graph_codec_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum GraphCodecCasesResourceStored: Codable, Sendable, Hashable {
    case stored(GraphCodecCasesStored)
    case refused(GraphCodecCasesResourceStoredRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["resource", "properties", "json", "holds"],
          allowed: ["resource", "properties", "json", "holds"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["resource", "refused"], allowed: ["resource", "refused"],
          fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.GraphCodecCasesResourceStored", members: Self.members,
        variants: [
          ("stored", { decoder in try Self.stored(GraphCodecCasesStored(from: decoder)) }),
          (
            "refused",
            { decoder in try Self.refused(GraphCodecCasesResourceStoredRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .stored(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `resource_read_read_properties` of the model `graph_codec_cases`.
  public struct GraphCodecCasesResourceReadReadProperties: Codable, Sendable, Hashable {
    public let id: String?
    public let name: String?
    public let entityTypes: [String]?
    public let format: String?
    public let archived: Bool?
    public let created: String?
    public let contentChecksum: String?
    public let storageUri: String
    public let madeAs: GraphCodecCasesMadeAs?
    public let creator: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "id", "name", "entityTypes", "format", "archived", "created", "contentChecksum",
          "storageUri", "madeAs", "creator",
        ], in: "ProtocolData.GraphCodecCasesResourceReadReadProperties")
      self.id = try c.ifPresent("id")
      self.name = try c.ifPresent("name")
      self.entityTypes = try c.ifPresent("entityTypes")
      self.format = try c.ifPresent("format")
      self.archived = try c.ifPresent("archived")
      self.created = try c.ifPresent("created")
      self.contentChecksum = try c.ifPresent("contentChecksum")
      self.storageUri = try c.value("storageUri")
      self.madeAs = try c.ifPresent("madeAs")
      self.creator = try c.ifPresent("creator")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.id, as: "id")
      try c.encodeIfPresent(self.name, as: "name")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.format, as: "format")
      try c.encodeIfPresent(self.archived, as: "archived")
      try c.encodeIfPresent(self.created, as: "created")
      try c.encodeIfPresent(self.contentChecksum, as: "contentChecksum")
      try c.encode(self.storageUri, as: "storageUri")
      try c.encodeIfPresent(self.madeAs, as: "madeAs")
      try c.encodeIfPresent(self.creator, as: "creator")
    }
  }
  /// `resource_read_read` of the model `graph_codec_cases`.
  public struct GraphCodecCasesResourceReadRead: Codable, Sendable, Hashable {
    public let properties: GraphCodecCasesResourceReadReadProperties
    public let resource: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["properties", "resource"], in: "ProtocolData.GraphCodecCasesResourceReadRead")
      self.properties = try c.value("properties")
      self.resource = try c.value("resource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.properties, as: "properties")
      try c.encode(self.resource, as: "resource")
    }
  }
  /// `resource_read_refused` of the model `graph_codec_cases`.
  public struct GraphCodecCasesResourceReadRefused: Codable, Sendable, Hashable {
    public let properties: GraphCodecCasesResourceReadReadProperties
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["properties", "refused"], in: "ProtocolData.GraphCodecCasesResourceReadRefused")
      self.properties = try c.value("properties")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.properties, as: "properties")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `resource_read` of the model `graph_codec_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum GraphCodecCasesResourceRead: Codable, Sendable, Hashable {
    case read(GraphCodecCasesResourceReadRead)
    case refused(GraphCodecCasesResourceReadRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["properties", "resource"], allowed: ["properties", "resource"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["properties", "refused"], allowed: ["properties", "refused"],
          fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.GraphCodecCasesResourceRead", members: Self.members,
        variants: [
          ("read", { decoder in try Self.read(GraphCodecCasesResourceReadRead(from: decoder)) }),
          (
            "refused",
            { decoder in try Self.refused(GraphCodecCasesResourceReadRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .read(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `conversation_stored_properties` of the model `graph_codec_cases`.
  public struct GraphCodecCasesConversationStoredProperties: Codable, Sendable, Hashable {
    public let id: String
    public let created: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "created"], in: "ProtocolData.GraphCodecCasesConversationStoredProperties")
      self.id = try c.value("id")
      self.created = try c.value("created")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.created, as: "created")
    }
  }
  /// `conversation_stored` of the model `graph_codec_cases`.
  public struct GraphCodecCasesConversationStored: Codable, Sendable, Hashable {
    public let conversationId: String
    public let began: String
    public let properties: GraphCodecCasesConversationStoredProperties
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["conversationId", "began", "properties"],
        in: "ProtocolData.GraphCodecCasesConversationStored")
      self.conversationId = try c.value("conversationId")
      self.began = try c.value("began")
      self.properties = try c.value("properties")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.began, as: "began")
      try c.encode(self.properties, as: "properties")
    }
  }
  /// `turn_stored_properties` of the model `graph_codec_cases`.
  public struct GraphCodecCasesTurnStoredProperties: Codable, Sendable, Hashable {
    public let id: String
    public let conversationId: String
    public let turnId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "conversationId", "turnId"], in: "ProtocolData.GraphCodecCasesTurnStoredProperties")
      self.id = try c.value("id")
      self.conversationId = try c.value("conversationId")
      self.turnId = try c.value("turnId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.turnId, as: "turnId")
    }
  }
  /// `turn_stored` of the model `graph_codec_cases`.
  public struct GraphCodecCasesTurnStored: Codable, Sendable, Hashable {
    public let conversationId: String
    public let turnId: String
    public let properties: GraphCodecCasesTurnStoredProperties
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["conversationId", "turnId", "properties"], in: "ProtocolData.GraphCodecCasesTurnStored")
      self.conversationId = try c.value("conversationId")
      self.turnId = try c.value("turnId")
      self.properties = try c.value("properties")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.turnId, as: "turnId")
      try c.encode(self.properties, as: "properties")
    }
  }
  /// `cases_item` of the model `graph_codec_cases`.
  public struct GraphCodecCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let annotationStored: GraphCodecCasesAnnotationStored?
    public let annotationRead: GraphCodecCasesAnnotationRead?
    public let annotationUpdated: GraphCodecCasesAnnotationUpdated?
    public let resourceStored: GraphCodecCasesResourceStored?
    public let resourceRead: GraphCodecCasesResourceRead?
    public let conversationStored: GraphCodecCasesConversationStored?
    public let turnStored: GraphCodecCasesTurnStored?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "annotationStored", "annotationRead", "annotationUpdated", "resourceStored",
          "resourceRead", "conversationStored", "turnStored",
        ], in: "ProtocolData.GraphCodecCasesCasesItem")
      self.why = try c.value("why")
      self.annotationStored = try c.ifPresent("annotationStored")
      self.annotationRead = try c.ifPresent("annotationRead")
      self.annotationUpdated = try c.ifPresent("annotationUpdated")
      self.resourceStored = try c.ifPresent("resourceStored")
      self.resourceRead = try c.ifPresent("resourceRead")
      self.conversationStored = try c.ifPresent("conversationStored")
      self.turnStored = try c.ifPresent("turnStored")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encodeIfPresent(self.annotationStored, as: "annotationStored")
      try c.encodeIfPresent(self.annotationRead, as: "annotationRead")
      try c.encodeIfPresent(self.annotationUpdated, as: "annotationUpdated")
      try c.encodeIfPresent(self.resourceStored, as: "resourceStored")
      try c.encodeIfPresent(self.resourceRead, as: "resourceRead")
      try c.encodeIfPresent(self.conversationStored, as: "conversationStored")
      try c.encodeIfPresent(self.turnStored, as: "turnStored")
    }
  }
  /// The table, as its schema's model `graph_codec_cases` states it.
  public struct GraphCodecCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [GraphCodecCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.GraphCodecCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `graph_database_cases`.
  public struct GraphDatabaseCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let kb: String
    public let database: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "kb", "database"], in: "ProtocolData.GraphDatabaseCasesCasesItem")
      self.why = try c.value("why")
      self.kb = try c.value("kb")
      self.database = try c.value("database")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.kb, as: "kb")
      try c.encode(self.database, as: "database")
    }
  }
  /// The table, as its schema's model `graph_database_cases` states it.
  public struct GraphDatabaseCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [GraphDatabaseCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.GraphDatabaseCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `resource_stored` of the model `graph_store_cases`.
  public struct GraphStoreCasesResourceStored: Codable, Sendable, Hashable {
    public let resource: JSONValue
    public let refused: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "resource", "refused"], in: "ProtocolData.GraphStoreCasesResourceStored")
      try c.fixed("write", "resourceStored")
      self.resource = try c.value("resource")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourceStored", as: "write")
      try c.encode(self.resource, as: "resource")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `resource_changed` of the model `graph_store_cases`.
  public struct GraphStoreCasesResourceChanged: Codable, Sendable, Hashable {
    public let resourceId: String
    public let archived: Bool?
    public let entityTypes: [String]?
    public let refused: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "resourceId", "archived", "entityTypes", "refused"],
        in: "ProtocolData.GraphStoreCasesResourceChanged")
      try c.fixed("write", "resourceChanged")
      self.resourceId = try c.value("resourceId")
      self.archived = try c.ifPresent("archived")
      self.entityTypes = try c.ifPresent("entityTypes")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourceChanged", as: "write")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.archived, as: "archived")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `resource_deleted` of the model `graph_store_cases`.
  public struct GraphStoreCasesResourceDeleted: Codable, Sendable, Hashable {
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "resourceId"], in: "ProtocolData.GraphStoreCasesResourceDeleted")
      try c.fixed("write", "resourceDeleted")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourceDeleted", as: "write")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// `annotation_stored` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnnotationStored: Codable, Sendable, Hashable {
    public let annotation: JSONValue
    public let refused: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "annotation", "refused"], in: "ProtocolData.GraphStoreCasesAnnotationStored")
      try c.fixed("write", "annotationStored")
      self.annotation = try c.value("annotation")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationStored", as: "write")
      try c.encode(self.annotation, as: "annotation")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `graph_codec_cases_updates` of the model `graph_store_cases`.
  public struct GraphStoreCasesGraphCodecCasesUpdates: Codable, Sendable, Hashable {
    public let body: [JSONValue]?
    public let modified: String?
    public let target: JSONValue?
    public let id: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["body", "modified", "target", "id"],
        in: "ProtocolData.GraphStoreCasesGraphCodecCasesUpdates")
      self.body = try c.ifPresent("body")
      self.modified = try c.ifPresent("modified")
      self.target = try c.ifPresent("target")
      self.id = try c.ifPresent("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.body, as: "body")
      try c.encodeIfPresent(self.modified, as: "modified")
      try c.encodeIfPresent(self.target, as: "target")
      try c.encodeIfPresent(self.id, as: "id")
    }
  }
  /// `annotation_updated` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnnotationUpdated: Codable, Sendable, Hashable {
    public let annotationId: String
    public let updates: GraphStoreCasesGraphCodecCasesUpdates
    public let refused: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "annotationId", "updates", "refused"],
        in: "ProtocolData.GraphStoreCasesAnnotationUpdated")
      try c.fixed("write", "annotationUpdated")
      self.annotationId = try c.value("annotationId")
      self.updates = try c.value("updates")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationUpdated", as: "write")
      try c.encode(self.annotationId, as: "annotationId")
      try c.encode(self.updates, as: "updates")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `annotation_deleted` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnnotationDeleted: Codable, Sendable, Hashable {
    public let annotationId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "annotationId"], in: "ProtocolData.GraphStoreCasesAnnotationDeleted")
      try c.fixed("write", "annotationDeleted")
      self.annotationId = try c.value("annotationId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationDeleted", as: "write")
      try c.encode(self.annotationId, as: "annotationId")
    }
  }
  /// `turn_stored` of the model `graph_store_cases`.
  public struct GraphStoreCasesTurnStored: Codable, Sendable, Hashable {
    public let conversationId: String
    public let turnId: String
    public let priorTurnId: String?
    public let resourceId: String
    public let created: String
    public let refused: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "conversationId", "turnId", "priorTurnId", "resourceId", "created", "refused"],
        in: "ProtocolData.GraphStoreCasesTurnStored")
      try c.fixed("write", "turnStored")
      self.conversationId = try c.value("conversationId")
      self.turnId = try c.value("turnId")
      self.priorTurnId = try c.ifPresent("priorTurnId")
      self.resourceId = try c.value("resourceId")
      self.created = try c.value("created")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("turnStored", as: "write")
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.turnId, as: "turnId")
      try c.encodeIfPresent(self.priorTurnId, as: "priorTurnId")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.created, as: "created")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `texts_given` of the model `graph_store_cases`.
  public struct GraphStoreCasesTextsGiven: Codable, Sendable, Hashable {
    public let conversationId: String
    public let resourceIds: [String]
    public let refused: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "conversationId", "resourceIds", "refused"],
        in: "ProtocolData.GraphStoreCasesTextsGiven")
      try c.fixed("write", "textsGiven")
      self.conversationId = try c.value("conversationId")
      self.resourceIds = try c.value("resourceIds")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("textsGiven", as: "write")
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.resourceIds, as: "resourceIds")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// `conversation_deleted` of the model `graph_store_cases`.
  public struct GraphStoreCasesConversationDeleted: Codable, Sendable, Hashable {
    public let conversationId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "conversationId"], in: "ProtocolData.GraphStoreCasesConversationDeleted")
      try c.fixed("write", "conversationDeleted")
      self.conversationId = try c.value("conversationId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("conversationDeleted", as: "write")
      try c.encode(self.conversationId, as: "conversationId")
    }
  }
  /// `cleared` of the model `graph_store_cases`.
  public struct GraphStoreCasesCleared: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["write"], in: "ProtocolData.GraphStoreCasesCleared")
      try c.fixed("write", "cleared")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("cleared", as: "write")
    }
  }
  /// `writes_item` of the model `graph_store_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum GraphStoreCasesWritesItem: Codable, Sendable, Hashable {
    case resourceStored(GraphStoreCasesResourceStored)
    case resourceChanged(GraphStoreCasesResourceChanged)
    case resourceDeleted(GraphStoreCasesResourceDeleted)
    case annotationStored(GraphStoreCasesAnnotationStored)
    case annotationUpdated(GraphStoreCasesAnnotationUpdated)
    case annotationDeleted(GraphStoreCasesAnnotationDeleted)
    case turnStored(GraphStoreCasesTurnStored)
    case textsGiven(GraphStoreCasesTextsGiven)
    case conversationDeleted(GraphStoreCasesConversationDeleted)
    case cleared(GraphStoreCasesCleared)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["write", "resource"],
          allowed: ["write", "resource", "refused"],
          fixed: [.init(property: "write", values: [.text("resourceStored")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "resourceId"],
          allowed: ["write", "resourceId", "archived", "entityTypes", "refused"],
          fixed: [.init(property: "write", values: [.text("resourceChanged")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "resourceId"], allowed: ["write", "resourceId"],
          fixed: [.init(property: "write", values: [.text("resourceDeleted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "annotation"],
          allowed: ["write", "annotation", "refused"],
          fixed: [.init(property: "write", values: [.text("annotationStored")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "annotationId", "updates"],
          allowed: ["write", "annotationId", "updates", "refused"],
          fixed: [.init(property: "write", values: [.text("annotationUpdated")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "annotationId"], allowed: ["write", "annotationId"],
          fixed: [.init(property: "write", values: [.text("annotationDeleted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "conversationId", "turnId", "resourceId", "created"],
          allowed: [
            "write", "conversationId", "turnId", "priorTurnId", "resourceId", "created", "refused",
          ], fixed: [.init(property: "write", values: [.text("turnStored")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "conversationId", "resourceIds"],
          allowed: ["write", "conversationId", "resourceIds", "refused"],
          fixed: [.init(property: "write", values: [.text("textsGiven")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "conversationId"],
          allowed: ["write", "conversationId"],
          fixed: [.init(property: "write", values: [.text("conversationDeleted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write"], allowed: ["write"],
          fixed: [.init(property: "write", values: [.text("cleared")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.GraphStoreCasesWritesItem", members: Self.members,
        variants: [
          (
            "resourceStored",
            { decoder in try Self.resourceStored(GraphStoreCasesResourceStored(from: decoder)) }
          ),
          (
            "resourceChanged",
            { decoder in try Self.resourceChanged(GraphStoreCasesResourceChanged(from: decoder)) }
          ),
          (
            "resourceDeleted",
            { decoder in try Self.resourceDeleted(GraphStoreCasesResourceDeleted(from: decoder)) }
          ),
          (
            "annotationStored",
            { decoder in try Self.annotationStored(GraphStoreCasesAnnotationStored(from: decoder)) }
          ),
          (
            "annotationUpdated",
            { decoder in try Self.annotationUpdated(GraphStoreCasesAnnotationUpdated(from: decoder))
            }
          ),
          (
            "annotationDeleted",
            { decoder in try Self.annotationDeleted(GraphStoreCasesAnnotationDeleted(from: decoder))
            }
          ),
          (
            "turnStored",
            { decoder in try Self.turnStored(GraphStoreCasesTurnStored(from: decoder)) }
          ),
          (
            "textsGiven",
            { decoder in try Self.textsGiven(GraphStoreCasesTextsGiven(from: decoder)) }
          ),
          (
            "conversationDeleted",
            { decoder in
              try Self.conversationDeleted(GraphStoreCasesConversationDeleted(from: decoder))
            }
          ),
          ("cleared", { decoder in try Self.cleared(GraphStoreCasesCleared(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resourceStored(let value): try value.encode(to: encoder)
      case .resourceChanged(let value): try value.encode(to: encoder)
      case .resourceDeleted(let value): try value.encode(to: encoder)
      case .annotationStored(let value): try value.encode(to: encoder)
      case .annotationUpdated(let value): try value.encode(to: encoder)
      case .annotationDeleted(let value): try value.encode(to: encoder)
      case .turnStored(let value): try value.encode(to: encoder)
      case .textsGiven(let value): try value.encode(to: encoder)
      case .conversationDeleted(let value): try value.encode(to: encoder)
      case .cleared(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `resource_read` of the model `graph_store_cases`.
  public struct GraphStoreCasesResourceRead: Codable, Sendable, Hashable {
    public let resourceId: String
    public let answers: JSONValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "resourceId", "answers"], in: "ProtocolData.GraphStoreCasesResourceRead")
      try c.fixed("read", "resourceRead")
      self.resourceId = try c.value("resourceId")
      self.answers = try c.ifPresent("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourceRead", as: "read")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.answers, as: "answers")
    }
  }
  /// `answers` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnswers: Codable, Sendable, Hashable {
    public let resources: [String]
    public let total: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["resources", "total"], in: "ProtocolData.GraphStoreCasesAnswers")
      self.resources = try c.value("resources")
      self.total = try c.value("total")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.total, as: "total")
    }
  }
  /// `resources_listed` of the model `graph_store_cases`.
  public struct GraphStoreCasesResourcesListed: Codable, Sendable, Hashable {
    public let entityTypes: [String]
    public let search: String?
    public let archived: Bool?
    public let offset: Int
    public let limit: Int
    public let answers: GraphStoreCasesAnswers
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "entityTypes", "search", "archived", "offset", "limit", "answers"],
        in: "ProtocolData.GraphStoreCasesResourcesListed")
      try c.fixed("read", "resourcesListed")
      self.entityTypes = try c.value("entityTypes")
      self.search = try c.ifPresent("search")
      self.archived = try c.ifPresent("archived")
      self.offset = try c.value("offset")
      self.limit = try c.value("limit")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourcesListed", as: "read")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.search, as: "search")
      try c.encodeIfPresent(self.archived, as: "archived")
      try c.encode(self.offset, as: "offset")
      try c.encode(self.limit, as: "limit")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `annotation_read` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnnotationRead: Codable, Sendable, Hashable {
    public let annotationId: String
    public let answers: JSONValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "annotationId", "answers"], in: "ProtocolData.GraphStoreCasesAnnotationRead")
      try c.fixed("read", "annotationRead")
      self.annotationId = try c.value("annotationId")
      self.answers = try c.ifPresent("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationRead", as: "read")
      try c.encode(self.annotationId, as: "annotationId")
      try c.encodeIfPresent(self.answers, as: "answers")
    }
  }
  /// `annotations_of_resource` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnnotationsOfResource: Codable, Sendable, Hashable {
    public let resourceId: String
    public let answers: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "resourceId", "answers"], in: "ProtocolData.GraphStoreCasesAnnotationsOfResource")
      try c.fixed("read", "annotationsOfResource")
      self.resourceId = try c.value("resourceId")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationsOfResource", as: "read")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `motivation` of the model `graph_store_cases`.
  public enum GraphStoreCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `kind` of the model `graph_store_cases`.
  public enum GraphStoreCasesKind: String, Codable, Sendable, CaseIterable {
    case annotation = "annotation"
    case conversation = "conversation"
  }
  /// `answers_item` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnswersItem: Codable, Sendable, Hashable {
    public let kind: GraphStoreCasesKind
    public let id: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind", "id"], in: "ProtocolData.GraphStoreCasesAnswersItem")
      self.kind = try c.value("kind")
      self.id = try c.value("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.kind, as: "kind")
      try c.encode(self.id, as: "id")
    }
  }
  /// `referenced_by` of the model `graph_store_cases`.
  public struct GraphStoreCasesReferencedBy: Codable, Sendable, Hashable {
    public let resourceId: String
    public let motivation: GraphStoreCasesMotivation?
    public let answers: [GraphStoreCasesAnswersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "resourceId", "motivation", "answers"],
        in: "ProtocolData.GraphStoreCasesReferencedBy")
      try c.fixed("read", "referencedBy")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.ifPresent("motivation")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("referencedBy", as: "read")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.motivation, as: "motivation")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `turns_item` of the model `graph_store_cases`.
  public struct GraphStoreCasesTurnsItem: Codable, Sendable, Hashable {
    public let turnId: String
    public let priorTurnId: String?
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["turnId", "priorTurnId", "resourceId"], in: "ProtocolData.GraphStoreCasesTurnsItem")
      self.turnId = try c.value("turnId")
      self.priorTurnId = try c.ifPresent("priorTurnId")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.turnId, as: "turnId")
      try c.encodeIfPresent(self.priorTurnId, as: "priorTurnId")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// `conversation_read_answers` of the model `graph_store_cases`.
  public struct GraphStoreCasesConversationReadAnswers: Codable, Sendable, Hashable {
    public let conversationId: String
    public let created: String
    public let turns: [GraphStoreCasesTurnsItem]
    public let given: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["conversationId", "created", "turns", "given"],
        in: "ProtocolData.GraphStoreCasesConversationReadAnswers")
      self.conversationId = try c.value("conversationId")
      self.created = try c.value("created")
      self.turns = try c.value("turns")
      self.given = try c.value("given")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.created, as: "created")
      try c.encode(self.turns, as: "turns")
      try c.encode(self.given, as: "given")
    }
  }
  /// `conversation_read` of the model `graph_store_cases`.
  public struct GraphStoreCasesConversationRead: Codable, Sendable, Hashable {
    public let conversationId: String
    public let answers: GraphStoreCasesConversationReadAnswers?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "conversationId", "answers"], in: "ProtocolData.GraphStoreCasesConversationRead")
      try c.fixed("read", "conversationRead")
      self.conversationId = try c.value("conversationId")
      self.answers = try c.ifPresent("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("conversationRead", as: "read")
      try c.encode(self.conversationId, as: "conversationId")
      try c.encodeIfPresent(self.answers, as: "answers")
    }
  }
  /// `answers_value` of the model `graph_store_cases`.
  public struct GraphStoreCasesAnswersValue: Codable, Sendable, Hashable {
    public let annotations: [String]
    public let bidirectional: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["annotations", "bidirectional"], in: "ProtocolData.GraphStoreCasesAnswersValue")
      self.annotations = try c.value("annotations")
      self.bidirectional = try c.value("bidirectional")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.bidirectional, as: "bidirectional")
    }
  }
  /// `connections` of the model `graph_store_cases`.
  public struct GraphStoreCasesConnections: Codable, Sendable, Hashable {
    public let resourceId: String
    public let answers: [String: GraphStoreCasesAnswersValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "resourceId", "answers"], in: "ProtocolData.GraphStoreCasesConnections")
      try c.fixed("read", "connections")
      self.resourceId = try c.value("resourceId")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("connections", as: "read")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `entity_types_counted_answers_item` of the model `graph_store_cases`.
  public struct GraphStoreCasesEntityTypesCountedAnswersItem: Codable, Sendable, Hashable {
    public let type: String
    public let count: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["type", "count"], in: "ProtocolData.GraphStoreCasesEntityTypesCountedAnswersItem")
      self.type = try c.value("type")
      self.count = try c.value("count")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.type, as: "type")
      try c.encode(self.count, as: "count")
    }
  }
  /// `entity_types_counted` of the model `graph_store_cases`.
  public struct GraphStoreCasesEntityTypesCounted: Codable, Sendable, Hashable {
    public let answers: [GraphStoreCasesEntityTypesCountedAnswersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "answers"], in: "ProtocolData.GraphStoreCasesEntityTypesCounted")
      try c.fixed("read", "entityTypesCounted")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("entityTypesCounted", as: "read")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `reads_item` of the model `graph_store_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum GraphStoreCasesReadsItem: Codable, Sendable, Hashable {
    case resourceRead(GraphStoreCasesResourceRead)
    case resourcesListed(GraphStoreCasesResourcesListed)
    case annotationRead(GraphStoreCasesAnnotationRead)
    case annotationsOfResource(GraphStoreCasesAnnotationsOfResource)
    case referencedBy(GraphStoreCasesReferencedBy)
    case conversationRead(GraphStoreCasesConversationRead)
    case connections(GraphStoreCasesConnections)
    case entityTypesCounted(GraphStoreCasesEntityTypesCounted)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["read", "resourceId"],
          allowed: ["read", "resourceId", "answers"],
          fixed: [.init(property: "read", values: [.text("resourceRead")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "entityTypes", "offset", "limit", "answers"],
          allowed: ["read", "entityTypes", "search", "archived", "offset", "limit", "answers"],
          fixed: [.init(property: "read", values: [.text("resourcesListed")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "annotationId"],
          allowed: ["read", "annotationId", "answers"],
          fixed: [.init(property: "read", values: [.text("annotationRead")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "resourceId", "answers"],
          allowed: ["read", "resourceId", "answers"],
          fixed: [.init(property: "read", values: [.text("annotationsOfResource")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "resourceId", "answers"],
          allowed: ["read", "resourceId", "motivation", "answers"],
          fixed: [.init(property: "read", values: [.text("referencedBy")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "conversationId"],
          allowed: ["read", "conversationId", "answers"],
          fixed: [.init(property: "read", values: [.text("conversationRead")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "resourceId", "answers"],
          allowed: ["read", "resourceId", "answers"],
          fixed: [.init(property: "read", values: [.text("connections")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "answers"], allowed: ["read", "answers"],
          fixed: [.init(property: "read", values: [.text("entityTypesCounted")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.GraphStoreCasesReadsItem", members: Self.members,
        variants: [
          (
            "resourceRead",
            { decoder in try Self.resourceRead(GraphStoreCasesResourceRead(from: decoder)) }
          ),
          (
            "resourcesListed",
            { decoder in try Self.resourcesListed(GraphStoreCasesResourcesListed(from: decoder)) }
          ),
          (
            "annotationRead",
            { decoder in try Self.annotationRead(GraphStoreCasesAnnotationRead(from: decoder)) }
          ),
          (
            "annotationsOfResource",
            { decoder in
              try Self.annotationsOfResource(GraphStoreCasesAnnotationsOfResource(from: decoder))
            }
          ),
          (
            "referencedBy",
            { decoder in try Self.referencedBy(GraphStoreCasesReferencedBy(from: decoder)) }
          ),
          (
            "conversationRead",
            { decoder in try Self.conversationRead(GraphStoreCasesConversationRead(from: decoder)) }
          ),
          (
            "connections",
            { decoder in try Self.connections(GraphStoreCasesConnections(from: decoder)) }
          ),
          (
            "entityTypesCounted",
            { decoder in
              try Self.entityTypesCounted(GraphStoreCasesEntityTypesCounted(from: decoder))
            }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resourceRead(let value): try value.encode(to: encoder)
      case .resourcesListed(let value): try value.encode(to: encoder)
      case .annotationRead(let value): try value.encode(to: encoder)
      case .annotationsOfResource(let value): try value.encode(to: encoder)
      case .referencedBy(let value): try value.encode(to: encoder)
      case .conversationRead(let value): try value.encode(to: encoder)
      case .connections(let value): try value.encode(to: encoder)
      case .entityTypesCounted(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `graph_store_cases`.
  public struct GraphStoreCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let writes: [GraphStoreCasesWritesItem]
    public let reads: [GraphStoreCasesReadsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "writes", "reads"], in: "ProtocolData.GraphStoreCasesCasesItem")
      self.why = try c.value("why")
      self.writes = try c.value("writes")
      self.reads = try c.value("reads")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.writes, as: "writes")
      try c.encode(self.reads, as: "reads")
    }
  }
  /// The table, as its schema's model `graph_store_cases` states it.
  public struct GraphStoreCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [GraphStoreCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.GraphStoreCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `knowledge_base` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesKnowledgeBase: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind"], in: "ProtocolData.IdentifiersLinkCasesKnowledgeBase")
      try c.fixed("kind", "knowledge-base")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("knowledge-base", as: "kind")
    }
  }
  /// `resource` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesResource: Codable, Sendable, Hashable {
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind", "resourceId"], in: "ProtocolData.IdentifiersLinkCasesResource")
      try c.fixed("kind", "resource")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resource", as: "kind")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// `annotation` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesAnnotation: Codable, Sendable, Hashable {
    public let resourceId: String
    public let annotationId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "resourceId", "annotationId"], in: "ProtocolData.IdentifiersLinkCasesAnnotation")
      try c.fixed("kind", "annotation")
      self.resourceId = try c.value("resourceId")
      self.annotationId = try c.value("annotationId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotation", as: "kind")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.annotationId, as: "annotationId")
    }
  }
  /// `vocabulary` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesVocabulary: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind"], in: "ProtocolData.IdentifiersLinkCasesVocabulary")
      try c.fixed("kind", "vocabulary")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("vocabulary", as: "kind")
    }
  }
  /// `principal` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesPrincipal: Codable, Sendable, Hashable {
    public let principalDid: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "principalDid"], in: "ProtocolData.IdentifiersLinkCasesPrincipal")
      try c.fixed("kind", "principal")
      self.principalDid = try c.value("principalDid")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("principal", as: "kind")
      try c.encode(self.principalDid, as: "principalDid")
    }
  }
  /// `conversation` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesConversation: Codable, Sendable, Hashable {
    public let conversationId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "conversationId"], in: "ProtocolData.IdentifiersLinkCasesConversation")
      try c.fixed("kind", "conversation")
      self.conversationId = try c.value("conversationId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("conversation", as: "kind")
      try c.encode(self.conversationId, as: "conversationId")
    }
  }
  /// `names` of the model `identifiers_link_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum IdentifiersLinkCasesNames: Codable, Sendable, Hashable {
    case knowledgeBase(IdentifiersLinkCasesKnowledgeBase)
    case resource(IdentifiersLinkCasesResource)
    case annotation(IdentifiersLinkCasesAnnotation)
    case vocabulary(IdentifiersLinkCasesVocabulary)
    case principal(IdentifiersLinkCasesPrincipal)
    case conversation(IdentifiersLinkCasesConversation)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["kind"], allowed: ["kind"],
          fixed: [.init(property: "kind", values: [.text("knowledge-base")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "resourceId"], allowed: ["kind", "resourceId"],
          fixed: [.init(property: "kind", values: [.text("resource")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "resourceId", "annotationId"],
          allowed: ["kind", "resourceId", "annotationId"],
          fixed: [.init(property: "kind", values: [.text("annotation")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind"], allowed: ["kind"],
          fixed: [.init(property: "kind", values: [.text("vocabulary")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "principalDid"], allowed: ["kind", "principalDid"],
          fixed: [.init(property: "kind", values: [.text("principal")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "conversationId"], allowed: ["kind", "conversationId"],
          fixed: [.init(property: "kind", values: [.text("conversation")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.IdentifiersLinkCasesNames", members: Self.members,
        variants: [
          (
            "knowledgeBase",
            { decoder in try Self.knowledgeBase(IdentifiersLinkCasesKnowledgeBase(from: decoder)) }
          ),
          (
            "resource",
            { decoder in try Self.resource(IdentifiersLinkCasesResource(from: decoder)) }
          ),
          (
            "annotation",
            { decoder in try Self.annotation(IdentifiersLinkCasesAnnotation(from: decoder)) }
          ),
          (
            "vocabulary",
            { decoder in try Self.vocabulary(IdentifiersLinkCasesVocabulary(from: decoder)) }
          ),
          (
            "principal",
            { decoder in try Self.principal(IdentifiersLinkCasesPrincipal(from: decoder)) }
          ),
          (
            "conversation",
            { decoder in try Self.conversation(IdentifiersLinkCasesConversation(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .knowledgeBase(let value): try value.encode(to: encoder)
      case .resource(let value): try value.encode(to: encoder)
      case .annotation(let value): try value.encode(to: encoder)
      case .vocabulary(let value): try value.encode(to: encoder)
      case .principal(let value): try value.encode(to: encoder)
      case .conversation(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `links_item` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesLinksItem: Codable, Sendable, Hashable {
    public let why: String
    public let link: String
    public let knowledgeBase: String
    public let names: IdentifiersLinkCasesNames
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "link", "knowledgeBase", "names"], in: "ProtocolData.IdentifiersLinkCasesLinksItem")
      self.why = try c.value("why")
      self.link = try c.value("link")
      self.knowledgeBase = try c.value("knowledgeBase")
      self.names = try c.value("names")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.link, as: "link")
      try c.encode(self.knowledgeBase, as: "knowledgeBase")
      try c.encode(self.names, as: "names")
    }
  }
  /// `spellings_item` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesSpellingsItem: Codable, Sendable, Hashable {
    public let why: String
    public let spelling: String
    public let knowledgeBase: String
    public let names: IdentifiersLinkCasesNames
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "spelling", "knowledgeBase", "names"],
        in: "ProtocolData.IdentifiersLinkCasesSpellingsItem")
      self.why = try c.value("why")
      self.spelling = try c.value("spelling")
      self.knowledgeBase = try c.value("knowledgeBase")
      self.names = try c.value("names")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.spelling, as: "spelling")
      try c.encode(self.knowledgeBase, as: "knowledgeBase")
      try c.encode(self.names, as: "names")
    }
  }
  /// `refused_item` of the model `identifiers_link_cases`.
  public struct IdentifiersLinkCasesRefusedItem: Codable, Sendable, Hashable {
    public let why: String
    public let link: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "link"], in: "ProtocolData.IdentifiersLinkCasesRefusedItem")
      self.why = try c.value("why")
      self.link = try c.value("link")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.link, as: "link")
    }
  }
  /// The table, as its schema's model `identifiers_link_cases` states it.
  public struct IdentifiersLinkCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let links: [IdentifiersLinkCasesLinksItem]
    public let spellings: [IdentifiersLinkCasesSpellingsItem]
    public let refused: [IdentifiersLinkCasesRefusedItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "links", "spellings", "refused"], in: "ProtocolData.IdentifiersLinkCasesTable")
      self.comment = try c.value("$comment")
      self.links = try c.value("links")
      self.spellings = try c.value("spellings")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.links, as: "links")
      try c.encode(self.spellings, as: "spellings")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `inference_provider` of the model `inference_driver_cases`.
  public enum InferenceDriverCasesInferenceProvider: String, Codable, Sendable, CaseIterable,
    CodingKeyRepresentable
  {
    case anthropic = "anthropic"
    case google = "google"
    case llamacpp = "llamacpp"
    case ollama = "ollama"
    case openai = "openai"
    case together = "together"
    case vllm = "vllm"
  }
  /// `providers_value` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesProvidersValue: Codable, Sendable, Hashable {
    public let keyHeader: String
    public let keyValue: String
    public let atOnce: Int
    public let checksYield: Bool
    public let connectSeconds: Int
    public let limitsSeconds: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["keyHeader", "keyValue", "atOnce", "checksYield", "connectSeconds", "limitsSeconds"],
        in: "ProtocolData.InferenceDriverCasesProvidersValue")
      self.keyHeader = try c.value("keyHeader")
      self.keyValue = try c.value("keyValue")
      self.atOnce = try c.value("atOnce")
      self.checksYield = try c.value("checksYield")
      self.connectSeconds = try c.value("connectSeconds")
      self.limitsSeconds = try c.ifPresent("limitsSeconds")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.keyHeader, as: "keyHeader")
      try c.encode(self.keyValue, as: "keyValue")
      try c.encode(self.atOnce, as: "atOnce")
      try c.encode(self.checksYield, as: "checksYield")
      try c.encode(self.connectSeconds, as: "connectSeconds")
      try c.encodeIfPresent(self.limitsSeconds, as: "limitsSeconds")
    }
  }
  /// `models_value` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesModelsValue: Codable, Sendable, Hashable {
    public let provider: InferenceDriverCasesInferenceProvider
    public let contextTokens: Int
    public let maxInputTokens: Int?
    public let maxOutputTokens: Int
    public let acceptsTemperature: Bool?
    public let holdsToSchema: Bool?
    public let thinkingOff: Bool
    public let efforts: [String]?
    public let leastBudget: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "provider", "contextTokens", "maxInputTokens", "maxOutputTokens", "acceptsTemperature",
          "holdsToSchema", "thinkingOff", "efforts", "leastBudget",
        ], in: "ProtocolData.InferenceDriverCasesModelsValue")
      self.provider = try c.value("provider")
      self.contextTokens = try c.value("contextTokens")
      self.maxInputTokens = try c.ifPresent("maxInputTokens")
      self.maxOutputTokens = try c.value("maxOutputTokens")
      self.acceptsTemperature = try c.ifPresent("acceptsTemperature")
      self.holdsToSchema = try c.ifPresent("holdsToSchema")
      self.thinkingOff = try c.statesFixed("thinkingOff", true)
      self.efforts = try c.ifPresent("efforts")
      self.leastBudget = try c.ifPresent("leastBudget")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.provider, as: "provider")
      try c.encode(self.contextTokens, as: "contextTokens")
      try c.encodeIfPresent(self.maxInputTokens, as: "maxInputTokens")
      try c.encode(self.maxOutputTokens, as: "maxOutputTokens")
      try c.encodeIfPresent(self.acceptsTemperature, as: "acceptsTemperature")
      try c.encodeIfPresent(self.holdsToSchema, as: "holdsToSchema")
      if self.thinkingOff { try c.encode(true, as: "thinkingOff") }
      try c.encodeIfPresent(self.efforts, as: "efforts")
      try c.encodeIfPresent(self.leastBudget, as: "leastBudget")
    }
  }
  /// `failure` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesFailure: Codable, Sendable, Hashable {
    public let row: String
    public let says: String
    public let raises: String?
    public let status: Int?
    public let stopReason: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["row", "says", "raises", "status", "stopReason"],
        in: "ProtocolData.InferenceDriverCasesFailure")
      self.row = try c.value("row")
      self.says = try c.value("says")
      self.raises = try c.ifPresent("raises")
      self.status = try c.ifPresent("status")
      self.stopReason = try c.ifPresent("stopReason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.row, as: "row")
      try c.encode(self.says, as: "says")
      try c.encodeIfPresent(self.raises, as: "raises")
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.stopReason, as: "stopReason")
    }
  }
  /// `unmade_item` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesUnmadeItem: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let model: String
    public let failure: InferenceDriverCasesFailure
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "name", "model", "failure"], in: "ProtocolData.InferenceDriverCasesUnmadeItem")
      self.why = try c.value("why")
      self.name = try c.value("name")
      self.model = try c.value("model")
      self.failure = try c.value("failure")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode(self.model, as: "model")
      try c.encode(self.failure, as: "failure")
    }
  }
  /// `limits_item` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesLimitsItem: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let model: String
    public let asked: [String]
    public let status: Int?
    public let answer: JSONValue?
    public let answerText: String?
    public let limits: JSONValue?
    public let failure: InferenceDriverCasesFailure?
    public let logged: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "name", "model", "asked", "status", "answer", "answerText", "limits", "failure",
          "logged",
        ], in: "ProtocolData.InferenceDriverCasesLimitsItem")
      self.why = try c.value("why")
      self.name = try c.value("name")
      self.model = try c.value("model")
      self.asked = try c.value("asked")
      self.status = try c.ifPresent("status")
      self.answer = try c.ifPresent("answer")
      self.answerText = try c.ifPresent("answerText")
      self.limits = try c.ifPresent("limits")
      self.failure = try c.ifPresent("failure")
      self.logged = try c.value("logged")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode(self.model, as: "model")
      try c.encode(self.asked, as: "asked")
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.answer, as: "answer")
      try c.encodeIfPresent(self.answerText, as: "answerText")
      try c.encodeIfPresent(self.limits, as: "limits")
      try c.encodeIfPresent(self.failure, as: "failure")
      try c.encode(self.logged, as: "logged")
    }
  }
  /// `service` of the model `inference_driver_cases`.
  public enum InferenceDriverCasesService: String, Codable, Sendable, CaseIterable {
    case worker = "worker"
    case librarian = "librarian"
  }
  /// `elements` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesElements: Codable, Sendable, Hashable {
    public let service: InferenceDriverCasesService
    public let format: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["service", "format"], in: "ProtocolData.InferenceDriverCasesElements")
      self.service = try c.value("service")
      self.format = try c.value("format")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.service, as: "service")
      try c.encode(self.format, as: "format")
    }
  }
  /// `requests_item` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesRequestsItem: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let model: String
    public let prompt: String
    public let maxTokens: Int
    public let temperature: Double
    public let elements: InferenceDriverCasesElements?
    public let path: String?
    public let body: [String: JSONValue]?
    public let failure: InferenceDriverCasesFailure?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "name", "model", "prompt", "maxTokens", "temperature", "elements", "path", "body",
          "failure",
        ], in: "ProtocolData.InferenceDriverCasesRequestsItem")
      self.why = try c.value("why")
      self.name = try c.value("name")
      self.model = try c.value("model")
      self.prompt = try c.value("prompt")
      self.maxTokens = try c.value("maxTokens")
      self.temperature = try c.value("temperature")
      self.elements = try c.ifPresent("elements")
      self.path = try c.ifPresent("path")
      self.body = try c.ifPresent("body")
      self.failure = try c.ifPresent("failure")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode(self.model, as: "model")
      try c.encode(self.prompt, as: "prompt")
      try c.encode(self.maxTokens, as: "maxTokens")
      try c.encode(self.temperature, as: "temperature")
      try c.encodeIfPresent(self.elements, as: "elements")
      try c.encodeIfPresent(self.path, as: "path")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encodeIfPresent(self.failure, as: "failure")
    }
  }
  /// `answers_item` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesAnswersItem: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let model: String
    public let structured: Bool
    public let status: Int?
    public let answer: JSONValue?
    public let answerText: String?
    public let text: String?
    public let elements: [[String: JSONValue]]?
    public let stopReason: String?
    public let inputTokens: Int?
    public let outputTokens: Int?
    public let failure: InferenceDriverCasesFailure?
    public let logged: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "name", "model", "structured", "status", "answer", "answerText", "text",
          "elements", "stopReason", "inputTokens", "outputTokens", "failure", "logged",
        ], in: "ProtocolData.InferenceDriverCasesAnswersItem")
      self.why = try c.value("why")
      self.name = try c.value("name")
      self.model = try c.value("model")
      self.structured = try c.value("structured")
      self.status = try c.ifPresent("status")
      self.answer = try c.ifPresent("answer")
      self.answerText = try c.ifPresent("answerText")
      self.text = try c.ifPresent("text")
      self.elements = try c.ifPresent("elements")
      self.stopReason = try c.ifPresent("stopReason")
      self.inputTokens = try c.ifPresent("inputTokens")
      self.outputTokens = try c.ifPresent("outputTokens")
      self.failure = try c.ifPresent("failure")
      self.logged = try c.value("logged")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode(self.model, as: "model")
      try c.encode(self.structured, as: "structured")
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.answer, as: "answer")
      try c.encodeIfPresent(self.answerText, as: "answerText")
      try c.encodeIfPresent(self.text, as: "text")
      try c.encodeIfPresent(self.elements, as: "elements")
      try c.encodeIfPresent(self.stopReason, as: "stopReason")
      try c.encodeIfPresent(self.inputTokens, as: "inputTokens")
      try c.encodeIfPresent(self.outputTokens, as: "outputTokens")
      try c.encodeIfPresent(self.failure, as: "failure")
      try c.encode(self.logged, as: "logged")
    }
  }
  /// `item_answers_item` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesItemAnswersItem: Codable, Sendable, Hashable {
    public let status: Int?
    public let headers: [String: String]?
    public let dateIn: Int?
    public let body: [String: JSONValue]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["status", "headers", "dateIn", "body"],
        in: "ProtocolData.InferenceDriverCasesItemAnswersItem")
      self.status = try c.ifPresent("status")
      self.headers = try c.ifPresent("headers")
      self.dateIn = try c.ifPresent("dateIn")
      self.body = try c.ifPresent("body")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.headers, as: "headers")
      try c.encodeIfPresent(self.dateIn, as: "dateIn")
      try c.encodeIfPresent(self.body, as: "body")
    }
  }
  /// `askings_item` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesAskingsItem: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let provider: InferenceDriverCasesInferenceProvider?
    public let answers: [InferenceDriverCasesItemAnswersItem]
    public let leastWaitsMs: [Int]
    public let mostWaitsMs: [Int]?
    public let fails: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "name", "provider", "answers", "leastWaitsMs", "mostWaitsMs", "fails"],
        in: "ProtocolData.InferenceDriverCasesAskingsItem")
      self.why = try c.value("why")
      self.name = try c.value("name")
      self.provider = try c.ifPresent("provider")
      self.answers = try c.value("answers")
      self.leastWaitsMs = try c.value("leastWaitsMs")
      self.mostWaitsMs = try c.ifPresent("mostWaitsMs")
      self.fails = try c.ifPresent("fails")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encodeIfPresent(self.provider, as: "provider")
      try c.encode(self.answers, as: "answers")
      try c.encode(self.leastWaitsMs, as: "leastWaitsMs")
      try c.encodeIfPresent(self.mostWaitsMs, as: "mostWaitsMs")
      try c.encodeIfPresent(self.fails, as: "fails")
    }
  }
  /// `counted_item` of the model `inference_driver_cases`.
  public struct InferenceDriverCasesCountedItem: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let providers: [InferenceDriverCasesInferenceProvider]
    public let structured: Bool
    public let fails: String?
    public let detail: String?
    public let outcome: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "name", "providers", "structured", "fails", "detail", "outcome"],
        in: "ProtocolData.InferenceDriverCasesCountedItem")
      self.why = try c.value("why")
      self.name = try c.value("name")
      self.providers = try c.value("providers")
      self.structured = try c.value("structured")
      self.fails = try c.ifPresent("fails")
      self.detail = try c.ifPresent("detail")
      self.outcome = try c.ifPresent("outcome")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode(self.providers, as: "providers")
      try c.encode(self.structured, as: "structured")
      try c.encodeIfPresent(self.fails, as: "fails")
      try c.encodeIfPresent(self.detail, as: "detail")
      try c.encodeIfPresent(self.outcome, as: "outcome")
    }
  }
  /// The table, as its schema's model `inference_driver_cases` states it.
  public struct InferenceDriverCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let providers:
      [InferenceDriverCasesInferenceProvider: InferenceDriverCasesProvidersValue]
    public let models: [String: InferenceDriverCasesModelsValue]
    public let unmade: [InferenceDriverCasesUnmadeItem]
    public let limits: [InferenceDriverCasesLimitsItem]
    public let requests: [InferenceDriverCasesRequestsItem]
    public let answers: [InferenceDriverCasesAnswersItem]
    public let askings: [InferenceDriverCasesAskingsItem]
    public let counted: [InferenceDriverCasesCountedItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "providers", "models", "unmade", "limits", "requests", "answers", "askings",
          "counted",
        ], in: "ProtocolData.InferenceDriverCasesTable")
      self.comment = try c.value("$comment")
      self.providers = try c.value("providers")
      self.models = try c.value("models")
      self.unmade = try c.value("unmade")
      self.limits = try c.value("limits")
      self.requests = try c.value("requests")
      self.answers = try c.value("answers")
      self.askings = try c.value("askings")
      self.counted = try c.value("counted")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.providers, as: "providers")
      try c.encode(self.models, as: "models")
      try c.encode(self.unmade, as: "unmade")
      try c.encode(self.limits, as: "limits")
      try c.encode(self.requests, as: "requests")
      try c.encode(self.answers, as: "answers")
      try c.encode(self.askings, as: "askings")
      try c.encode(self.counted, as: "counted")
    }
  }
  /// `job_type` of the model `jobs_filter_cases`.
  public enum JobsFilterCasesJobType: String, Codable, Sendable, CaseIterable {
    case mark = "mark"
    case yield = "yield"
  }
  /// `motivation` of the model `jobs_filter_cases`.
  public enum JobsFilterCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `job_yield` of the model `jobs_filter_cases`.
  public enum JobsFilterCasesJobYield: String, Codable, Sendable, CaseIterable {
    case resource = "resource"
    case anchoredText = "anchored-text"
  }
  /// `params` of the model `jobs_filter_cases`.
  public struct JobsFilterCasesParams: Codable, Sendable, Hashable {
    public let motivation: JobsFilterCasesMotivation?
    public let yields: JobsFilterCasesJobYield?
    public let mediaType: Bool
    public let schemaId: String?
    public let categories: [String]?
    public let title: String?
    public let storageUri: String?
    public let outputMediaType: String?
    public let tone: String?
    public let language: String?
    public let entityTypes: [String]?
    public let resourceId: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "motivation", "yields", "mediaType", "schemaId", "categories", "title", "storageUri",
          "outputMediaType", "tone", "language", "entityTypes", "resourceId",
        ], in: "ProtocolData.JobsFilterCasesParams")
      self.motivation = try c.ifPresent("motivation")
      self.yields = try c.ifPresent("yields")
      self.mediaType = try c.statesFixed("mediaType", "application/pdf")
      self.schemaId = try c.ifPresent("schemaId")
      self.categories = try c.ifPresent("categories")
      self.title = try c.ifPresent("title")
      self.storageUri = try c.ifPresent("storageUri")
      self.outputMediaType = try c.ifPresent("outputMediaType")
      self.tone = try c.ifPresent("tone")
      self.language = try c.ifPresent("language")
      self.entityTypes = try c.ifPresent("entityTypes")
      self.resourceId = try c.ifPresent("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.motivation, as: "motivation")
      try c.encodeIfPresent(self.yields, as: "yields")
      if self.mediaType { try c.encode("application/pdf", as: "mediaType") }
      try c.encodeIfPresent(self.schemaId, as: "schemaId")
      try c.encodeIfPresent(self.categories, as: "categories")
      try c.encodeIfPresent(self.title, as: "title")
      try c.encodeIfPresent(self.storageUri, as: "storageUri")
      try c.encodeIfPresent(self.outputMediaType, as: "outputMediaType")
      try c.encodeIfPresent(self.tone, as: "tone")
      try c.encodeIfPresent(self.language, as: "language")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
    }
  }
  /// `job` of the model `jobs_filter_cases`.
  public struct JobsFilterCasesJob: Codable, Sendable, Hashable {
    public let jobType: JobsFilterCasesJobType
    public let params: JobsFilterCasesParams
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["jobType", "params"], in: "ProtocolData.JobsFilterCasesJob")
      self.jobType = try c.value("jobType")
      self.params = try c.value("params")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.jobType, as: "jobType")
      try c.encode(self.params, as: "params")
    }
  }
  /// `cases_item` of the model `jobs_filter_cases`.
  public struct JobsFilterCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let filter: JSONValue
    public let job: JobsFilterCasesJob
    public let matches: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "filter", "job", "matches"], in: "ProtocolData.JobsFilterCasesCasesItem")
      self.why = try c.value("why")
      self.filter = try c.value("filter")
      self.job = try c.value("job")
      self.matches = try c.value("matches")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.filter, as: "filter")
      try c.encode(self.job, as: "job")
      try c.encode(self.matches, as: "matches")
    }
  }
  /// The table, as its schema's model `jobs_filter_cases` states it.
  public struct JobsFilterCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [JobsFilterCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.JobsFilterCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `jobs_id_cases`.
  public struct JobsIdCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let requester: String
    public let resourceId: String
    public let key: String
    public let id: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "requester", "resourceId", "key", "id"], in: "ProtocolData.JobsIdCasesCasesItem")
      self.why = try c.value("why")
      self.requester = try c.value("requester")
      self.resourceId = try c.value("resourceId")
      self.key = try c.value("key")
      self.id = try c.value("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.requester, as: "requester")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.key, as: "key")
      try c.encode(self.id, as: "id")
    }
  }
  /// The table, as its schema's model `jobs_id_cases` states it.
  public struct JobsIdCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [JobsIdCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.JobsIdCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `failure_class` of the model `jobs_retry_cases`.
  public enum JobsRetryCasesFailureClass: String, Codable, Sendable, CaseIterable {
    case transient = "transient"
    case deterministic = "deterministic"
    case withheld = "withheld"
  }
  /// `cases_item` of the model `jobs_retry_cases`.
  public struct JobsRetryCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let retryCount: Int
    public let maxRetries: Int
    public let failureClass: JobsRetryCasesFailureClass?
    public let stopAsked: Bool
    public let resourceMade: Bool
    public let retries: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "retryCount", "maxRetries", "failureClass", "stopAsked", "resourceMade", "retries",
        ], in: "ProtocolData.JobsRetryCasesCasesItem")
      self.why = try c.value("why")
      self.retryCount = try c.value("retryCount")
      self.maxRetries = try c.value("maxRetries")
      self.failureClass = try c.ifPresent("failureClass")
      self.stopAsked = try c.statesFixed("stopAsked", true)
      self.resourceMade = try c.statesFixed("resourceMade", true)
      self.retries = try c.value("retries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.retryCount, as: "retryCount")
      try c.encode(self.maxRetries, as: "maxRetries")
      try c.encodeIfPresent(self.failureClass, as: "failureClass")
      if self.stopAsked { try c.encode(true, as: "stopAsked") }
      if self.resourceMade { try c.encode(true, as: "resourceMade") }
      try c.encode(self.retries, as: "retries")
    }
  }
  /// The table, as its schema's model `jobs_retry_cases` states it.
  public struct JobsRetryCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [JobsRetryCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.JobsRetryCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `job_type` of the model `jobs_turn_cases`.
  public enum JobsTurnCasesJobType: String, Codable, Sendable, CaseIterable {
    case mark = "mark"
    case yield = "yield"
  }
  /// `job_yield` of the model `jobs_turn_cases`.
  public enum JobsTurnCasesJobYield: String, Codable, Sendable, CaseIterable {
    case resource = "resource"
    case anchoredText = "anchored-text"
  }
  /// `status` of the model `jobs_turn_cases`.
  public enum JobsTurnCasesStatus: String, Codable, Sendable, CaseIterable {
    case pending = "pending"
    case running = "running"
    case complete = "complete"
    case failed = "failed"
    case cancelled = "cancelled"
  }
  /// `asked_of` of the model `jobs_turn_cases`.
  public enum JobsTurnCasesAskedOf: String, Codable, Sendable, CaseIterable {
    case claimant = "claimant"
    case another = "another"
  }
  /// `queue_item` of the model `jobs_turn_cases`.
  public struct JobsTurnCasesQueueItem: Codable, Sendable, Hashable {
    public let id: String
    public let jobType: JobsTurnCasesJobType
    public let yields: JobsTurnCasesJobYield?
    public let resourceId: String
    public let status: JobsTurnCasesStatus
    public let created: String
    public let rule: Bool
    public let askedOf: JobsTurnCasesAskedOf?
    public let byHand: Bool
    public let makes: String?
    public let replaces: Bool
    public let stopAsked: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "id", "jobType", "yields", "resourceId", "status", "created", "rule", "askedOf", "byHand",
          "makes", "replaces", "stopAsked",
        ], in: "ProtocolData.JobsTurnCasesQueueItem")
      self.id = try c.value("id")
      self.jobType = try c.value("jobType")
      self.yields = try c.ifPresent("yields")
      self.resourceId = try c.value("resourceId")
      self.status = try c.value("status")
      self.created = try c.value("created")
      self.rule = try c.statesFixed("rule", true)
      self.askedOf = try c.ifPresent("askedOf")
      self.byHand = try c.statesFixed("byHand", true)
      self.makes = try c.ifPresent("makes")
      self.replaces = try c.statesFixed("replaces", true)
      self.stopAsked = try c.statesFixed("stopAsked", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.jobType, as: "jobType")
      try c.encodeIfPresent(self.yields, as: "yields")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.status, as: "status")
      try c.encode(self.created, as: "created")
      if self.rule { try c.encode(true, as: "rule") }
      try c.encodeIfPresent(self.askedOf, as: "askedOf")
      if self.byHand { try c.encode(true, as: "byHand") }
      try c.encodeIfPresent(self.makes, as: "makes")
      if self.replaces { try c.encode(true, as: "replaces") }
      if self.stopAsked { try c.encode(true, as: "stopAsked") }
    }
  }
  /// `cases_item` of the model `jobs_turn_cases`.
  public struct JobsTurnCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let queue: [JobsTurnCasesQueueItem]
    public let turns: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "queue", "turns"], in: "ProtocolData.JobsTurnCasesCasesItem")
      self.why = try c.value("why")
      self.queue = try c.value("queue")
      self.turns = try c.value("turns")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.queue, as: "queue")
      try c.encode(self.turns, as: "turns")
    }
  }
  /// The table, as its schema's model `jobs_turn_cases` states it.
  public struct JobsTurnCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [JobsTurnCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.JobsTurnCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `json_binary_cases`.
  public struct JsonBinaryCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let bytes: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "text", "bytes"], in: "ProtocolData.JsonBinaryCasesCasesItem")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.bytes = try c.value("bytes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.bytes, as: "bytes")
    }
  }
  /// The table, as its schema's model `json_binary_cases` states it.
  public struct JsonBinaryCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [JsonBinaryCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.JsonBinaryCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `json_number_cases`.
  public struct JsonNumberCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let read: String
    public let written: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "read", "written"], in: "ProtocolData.JsonNumberCasesCasesItem")
      self.why = try c.value("why")
      self.read = try c.value("read")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.read, as: "read")
      try c.encode(self.written, as: "written")
    }
  }
  /// The table, as its schema's model `json_number_cases` states it.
  public struct JsonNumberCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [JsonNumberCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.JsonNumberCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `kb_identity_cases`.
  public struct KbIdentityCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let dir: String
    public let config: String?
    public let refused: Bool
    public let name: String?
    public let domain: String?
    public let did: String?
    public let resource: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "dir", "config", "refused", "name", "domain", "did", "resource"],
        in: "ProtocolData.KbIdentityCasesCasesItem")
      self.why = try c.value("why")
      self.dir = try c.value("dir")
      self.config = try c.value("config")
      self.refused = try c.value("refused")
      self.name = try c.value("name")
      self.domain = try c.value("domain")
      self.did = try c.value("did")
      self.resource = try c.value("resource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.dir, as: "dir")
      try c.encode(self.config, as: "config")
      try c.encode(self.refused, as: "refused")
      try c.encode(self.name, as: "name")
      try c.encode(self.domain, as: "domain")
      try c.encode(self.did, as: "did")
      try c.encode(self.resource, as: "resource")
    }
  }
  /// The table, as its schema's model `kb_identity_cases` states it.
  public struct KbIdentityCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [KbIdentityCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.KbIdentityCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `graph_connection` of the model `librarian_derive_views_cases`.
  public struct LibrarianDeriveViewsCasesGraphConnection: Codable, Sendable, Hashable {
    public let resourceId: String
    public let resourceName: String
    public let entityTypes: [String]
    public let bidirectional: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "resourceName", "entityTypes", "bidirectional"],
        in: "ProtocolData.LibrarianDeriveViewsCasesGraphConnection")
      self.resourceId = try c.value("resourceId")
      self.resourceName = try c.value("resourceName")
      self.entityTypes = try c.value("entityTypes")
      self.bidirectional = try c.value("bidirectional")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.resourceName, as: "resourceName")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.bidirectional, as: "bidirectional")
    }
  }
  /// `graph_citer` of the model `librarian_derive_views_cases`.
  public struct LibrarianDeriveViewsCasesGraphCiter: Codable, Sendable, Hashable {
    public let resourceId: String
    public let resourceName: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "resourceName"], in: "ProtocolData.LibrarianDeriveViewsCasesGraphCiter")
      self.resourceId = try c.value("resourceId")
      self.resourceName = try c.value("resourceName")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.resourceName, as: "resourceName")
    }
  }
  /// `knowledge_graph_views` of the model `librarian_derive_views_cases`.
  public struct LibrarianDeriveViewsCasesKnowledgeGraphViews: Codable, Sendable, Hashable {
    public let connections: [LibrarianDeriveViewsCasesGraphConnection]
    public let citedBy: [LibrarianDeriveViewsCasesGraphCiter]
    public let citedByCount: Int
    public let siblingEntityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["connections", "citedBy", "citedByCount", "siblingEntityTypes"],
        in: "ProtocolData.LibrarianDeriveViewsCasesKnowledgeGraphViews")
      self.connections = try c.value("connections")
      self.citedBy = try c.value("citedBy")
      self.citedByCount = try c.value("citedByCount")
      self.siblingEntityTypes = try c.value("siblingEntityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.connections, as: "connections")
      try c.encode(self.citedBy, as: "citedBy")
      try c.encode(self.citedByCount, as: "citedByCount")
      try c.encode(self.siblingEntityTypes, as: "siblingEntityTypes")
    }
  }
  /// `cases_item` of the model `librarian_derive_views_cases`.
  public struct LibrarianDeriveViewsCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let graph: JSONValue
    public let resource: String
    public let annotation: String?
    public let views: LibrarianDeriveViewsCasesKnowledgeGraphViews
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "graph", "resource", "annotation", "views"],
        in: "ProtocolData.LibrarianDeriveViewsCasesCasesItem")
      self.why = try c.value("why")
      self.graph = try c.value("graph")
      self.resource = try c.value("resource")
      self.annotation = try c.ifPresent("annotation")
      self.views = try c.value("views")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.graph, as: "graph")
      try c.encode(self.resource, as: "resource")
      try c.encodeIfPresent(self.annotation, as: "annotation")
      try c.encode(self.views, as: "views")
    }
  }
  /// The table, as its schema's model `librarian_derive_views_cases` states it.
  public struct LibrarianDeriveViewsCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [LibrarianDeriveViewsCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.LibrarianDeriveViewsCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `connections_item` of the model `librarian_knowledge_graph_cases`.
  public struct LibrarianKnowledgeGraphCasesConnectionsItem: Codable, Sendable, Hashable {
    public let resource: JSONValue
    public let bidirectional: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "bidirectional"],
        in: "ProtocolData.LibrarianKnowledgeGraphCasesConnectionsItem")
      self.resource = try c.value("resource")
      self.bidirectional = try c.value("bidirectional")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.bidirectional, as: "bidirectional")
    }
  }
  /// `further_value` of the model `librarian_knowledge_graph_cases`.
  public struct LibrarianKnowledgeGraphCasesFurtherValue: Codable, Sendable, Hashable {
    public let connections: [LibrarianKnowledgeGraphCasesConnectionsItem]
    public let referencedBy: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["connections", "referencedBy"], in: "ProtocolData.LibrarianKnowledgeGraphCasesFurtherValue"
      )
      self.connections = try c.value("connections")
      self.referencedBy = try c.value("referencedBy")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.connections, as: "connections")
      try c.encode(self.referencedBy, as: "referencedBy")
    }
  }
  /// `graph` of the model `librarian_knowledge_graph_cases`.
  public struct LibrarianKnowledgeGraphCasesGraph: Codable, Sendable, Hashable {
    public let resource: [JSONValue]
    public let connections: [LibrarianKnowledgeGraphCasesConnectionsItem]
    public let referencedBy: [JSONValue]
    public let annotations: [JSONValue]
    public let further: [String: LibrarianKnowledgeGraphCasesFurtherValue]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "connections", "referencedBy", "annotations", "further"],
        in: "ProtocolData.LibrarianKnowledgeGraphCasesGraph")
      self.resource = try c.value("resource")
      self.connections = try c.value("connections")
      self.referencedBy = try c.value("referencedBy")
      self.annotations = try c.value("annotations")
      self.further = try c.ifPresent("further")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.connections, as: "connections")
      try c.encode(self.referencedBy, as: "referencedBy")
      try c.encode(self.annotations, as: "annotations")
      try c.encodeIfPresent(self.further, as: "further")
    }
  }
  /// `resource_annotations` of the model `librarian_knowledge_graph_cases`.
  public struct LibrarianKnowledgeGraphCasesResourceAnnotations: Codable, Sendable, Hashable {
    public let resourceId: String
    public let annotations: [JSONValue]
    public let version: Int
    public let updatedAt: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "annotations", "version", "updatedAt"],
        in: "ProtocolData.LibrarianKnowledgeGraphCasesResourceAnnotations")
      self.resourceId = try c.value("resourceId")
      self.annotations = try c.value("annotations")
      self.version = try c.value("version")
      self.updatedAt = try c.value("updatedAt")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.version, as: "version")
      try c.encode(self.updatedAt, as: "updatedAt")
    }
  }
  /// `resource_view` of the model `librarian_knowledge_graph_cases`.
  public struct LibrarianKnowledgeGraphCasesResourceView: Codable, Sendable, Hashable {
    public let resource: JSONValue
    public let annotations: LibrarianKnowledgeGraphCasesResourceAnnotations
    public let lastSequence: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "annotations", "lastSequence"],
        in: "ProtocolData.LibrarianKnowledgeGraphCasesResourceView")
      self.resource = try c.value("resource")
      self.annotations = try c.value("annotations")
      self.lastSequence = try c.value("lastSequence")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.lastSequence, as: "lastSequence")
    }
  }
  /// `answers` of the model `librarian_knowledge_graph_cases`.
  public struct LibrarianKnowledgeGraphCasesAnswers: Codable, Sendable, Hashable {
    public let why: String
    public let resource: String
    public let depth: Int?
    public let graph: LibrarianKnowledgeGraphCasesGraph
    public let views: [String: LibrarianKnowledgeGraphCasesResourceView]
    public let applied: Bool
    public let waited: Int
    public let knowledgeGraph: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resource", "depth", "graph", "views", "applied", "waited", "knowledgeGraph"],
        in: "ProtocolData.LibrarianKnowledgeGraphCasesAnswers")
      self.why = try c.value("why")
      self.resource = try c.value("resource")
      self.depth = try c.ifPresent("depth")
      self.graph = try c.value("graph")
      self.views = try c.value("views")
      self.applied = try c.value("applied")
      self.waited = try c.value("waited")
      self.knowledgeGraph = try c.value("knowledgeGraph")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resource, as: "resource")
      try c.encodeIfPresent(self.depth, as: "depth")
      try c.encode(self.graph, as: "graph")
      try c.encode(self.views, as: "views")
      try c.encode(self.applied, as: "applied")
      try c.encode(self.waited, as: "waited")
      try c.encode(self.knowledgeGraph, as: "knowledgeGraph")
    }
  }
  /// `fails_fails` of the model `librarian_knowledge_graph_cases`.
  public enum LibrarianKnowledgeGraphCasesFailsFails: String, Codable, Sendable, CaseIterable {
    case unknown = "unknown"
    case behind = "behind"
  }
  /// `fails` of the model `librarian_knowledge_graph_cases`.
  public struct LibrarianKnowledgeGraphCasesFails: Codable, Sendable, Hashable {
    public let why: String
    public let resource: String
    public let depth: Int?
    public let graph: LibrarianKnowledgeGraphCasesGraph
    public let views: [String: LibrarianKnowledgeGraphCasesResourceView]
    public let applied: Bool
    public let waited: Int
    public let fails: LibrarianKnowledgeGraphCasesFailsFails
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resource", "depth", "graph", "views", "applied", "waited", "fails"],
        in: "ProtocolData.LibrarianKnowledgeGraphCasesFails")
      self.why = try c.value("why")
      self.resource = try c.value("resource")
      self.depth = try c.ifPresent("depth")
      self.graph = try c.value("graph")
      self.views = try c.value("views")
      self.applied = try c.value("applied")
      self.waited = try c.value("waited")
      self.fails = try c.value("fails")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resource, as: "resource")
      try c.encodeIfPresent(self.depth, as: "depth")
      try c.encode(self.graph, as: "graph")
      try c.encode(self.views, as: "views")
      try c.encode(self.applied, as: "applied")
      try c.encode(self.waited, as: "waited")
      try c.encode(self.fails, as: "fails")
    }
  }
  /// `cases_item` of the model `librarian_knowledge_graph_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianKnowledgeGraphCasesCasesItem: Codable, Sendable, Hashable {
    case answers(LibrarianKnowledgeGraphCasesAnswers)
    case fails(LibrarianKnowledgeGraphCasesFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: ["why", "resource", "graph", "views", "applied", "waited", "knowledgeGraph"],
          allowed: [
            "why", "resource", "depth", "graph", "views", "applied", "waited", "knowledgeGraph",
          ], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["why", "resource", "graph", "views", "applied", "waited", "fails"],
          allowed: ["why", "resource", "depth", "graph", "views", "applied", "waited", "fails"],
          fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianKnowledgeGraphCasesCasesItem",
        members: Self.members,
        variants: [
          (
            "answers",
            { decoder in try Self.answers(LibrarianKnowledgeGraphCasesAnswers(from: decoder)) }
          ),
          (
            "fails", { decoder in try Self.fails(LibrarianKnowledgeGraphCasesFails(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `librarian_knowledge_graph_cases` states it.
  public struct LibrarianKnowledgeGraphCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [LibrarianKnowledgeGraphCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cases"], in: "ProtocolData.LibrarianKnowledgeGraphCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `elements` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesElements: Codable, Sendable, Hashable {
    public let score: JSONValue
    public let referenceSuggestions: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["score", "reference-suggestions"], in: "ProtocolData.LibrarianPromptCasesElements")
      self.score = try c.value("score")
      self.referenceSuggestions = try c.value("reference-suggestions")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.score, as: "score")
      try c.encode(self.referenceSuggestions, as: "reference-suggestions")
    }
  }
  /// `motivation` of the model `librarian_prompt_cases`.
  public enum LibrarianPromptCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `candidates_item` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesCandidatesItem: Codable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "name", "entityTypes"], in: "ProtocolData.LibrarianPromptCasesCandidatesItem")
      self.id = try c.value("id")
      self.name = try c.value("name")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.name, as: "name")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `from` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesFrom: Codable, Sendable, Hashable {
    public let selected: String?
    public let hint: String?
    public let motivation: LibrarianPromptCasesMotivation
    public let source: String
    public let body: String?
    public let entityTypes: [String]
    public let connected: [String]
    public let relationship: String?
    public let candidates: [LibrarianPromptCasesCandidatesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "selected", "hint", "motivation", "source", "body", "entityTypes", "connected",
          "relationship", "candidates",
        ], in: "ProtocolData.LibrarianPromptCasesFrom")
      self.selected = try c.ifPresent("selected")
      self.hint = try c.ifPresent("hint")
      self.motivation = try c.value("motivation")
      self.source = try c.value("source")
      self.body = try c.ifPresent("body")
      self.entityTypes = try c.value("entityTypes")
      self.connected = try c.value("connected")
      self.relationship = try c.ifPresent("relationship")
      self.candidates = try c.value("candidates")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.selected, as: "selected")
      try c.encodeIfPresent(self.hint, as: "hint")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.source, as: "source")
      try c.encodeIfPresent(self.body, as: "body")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.connected, as: "connected")
      try c.encodeIfPresent(self.relationship, as: "relationship")
      try c.encode(self.candidates, as: "candidates")
    }
  }
  /// `object_` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesObject: Codable, Sendable, Hashable {
    public let `repeat`: String
    public let times: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["repeat", "times"], in: "ProtocolData.LibrarianPromptCasesObject")
      self.`repeat` = try c.value("repeat")
      self.times = try c.value("times")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.`repeat`, as: "repeat")
      try c.encode(self.times, as: "times")
    }
  }
  /// `text_item` of the model `librarian_prompt_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianPromptCasesTextItem: Codable, Sendable, Hashable {
    case string(String)
    case object(LibrarianPromptCasesObject)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["repeat", "times"], allowed: ["repeat", "times"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianPromptCasesTextItem", members: Self.members,
        variants: [
          ("string", { decoder in try Self.string(String(from: decoder)) }),
          ("object", { decoder in try Self.object(LibrarianPromptCasesObject(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .string(let value): try value.encode(to: encoder)
      case .object(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `text` of the model `librarian_prompt_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianPromptCasesText: Codable, Sendable, Hashable {
    case string(String)
    case array([LibrarianPromptCasesTextItem])
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .list, required: [], allowed: nil, fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianPromptCasesText", members: Self.members,
        variants: [
          ("string", { decoder in try Self.string(String(from: decoder)) }),
          ("array", { decoder in try Self.array([LibrarianPromptCasesTextItem](from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .string(let value): try value.encode(to: encoder)
      case .array(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `score` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesScore: Codable, Sendable, Hashable {
    public let why: String
    public let from: LibrarianPromptCasesFrom
    public let text: LibrarianPromptCasesText
    public let maxTokens: Int
    public let temperature: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "prompt", "from", "text", "maxTokens", "temperature"],
        in: "ProtocolData.LibrarianPromptCasesScore")
      self.why = try c.value("why")
      try c.fixed("prompt", "score")
      self.from = try c.value("from")
      self.text = try c.value("text")
      self.maxTokens = try c.value("maxTokens")
      self.temperature = try c.value("temperature")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("score", as: "prompt")
      try c.encode(self.from, as: "from")
      try c.encode(self.text, as: "text")
      try c.encode(self.maxTokens, as: "maxTokens")
      try c.encode(self.temperature, as: "temperature")
    }
  }
  /// `relationship_from` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesRelationshipFrom: Codable, Sendable, Hashable {
    public let passage: String
    public let connected: [String]
    public let citedBy: [String]
    public let siblingEntityTypes: [String]
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["passage", "connected", "citedBy", "siblingEntityTypes", "entityTypes"],
        in: "ProtocolData.LibrarianPromptCasesRelationshipFrom")
      self.passage = try c.value("passage")
      self.connected = try c.value("connected")
      self.citedBy = try c.value("citedBy")
      self.siblingEntityTypes = try c.value("siblingEntityTypes")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.passage, as: "passage")
      try c.encode(self.connected, as: "connected")
      try c.encode(self.citedBy, as: "citedBy")
      try c.encode(self.siblingEntityTypes, as: "siblingEntityTypes")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `relationship` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesRelationship: Codable, Sendable, Hashable {
    public let why: String
    public let from: LibrarianPromptCasesRelationshipFrom
    public let text: LibrarianPromptCasesText
    public let maxTokens: Int
    public let temperature: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "prompt", "from", "text", "maxTokens", "temperature"],
        in: "ProtocolData.LibrarianPromptCasesRelationship")
      self.why = try c.value("why")
      try c.fixed("prompt", "relationship")
      self.from = try c.value("from")
      self.text = try c.value("text")
      self.maxTokens = try c.value("maxTokens")
      self.temperature = try c.value("temperature")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("relationship", as: "prompt")
      try c.encode(self.from, as: "from")
      try c.encode(self.text, as: "text")
      try c.encode(self.maxTokens, as: "maxTokens")
      try c.encode(self.temperature, as: "temperature")
    }
  }
  /// `resource_summary_from` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesResourceSummaryFrom: Codable, Sendable, Hashable {
    public let name: String
    public let content: LibrarianPromptCasesText
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "content", "entityTypes"],
        in: "ProtocolData.LibrarianPromptCasesResourceSummaryFrom")
      self.name = try c.value("name")
      self.content = try c.value("content")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.content, as: "content")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `resource_summary` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesResourceSummary: Codable, Sendable, Hashable {
    public let why: String
    public let from: LibrarianPromptCasesResourceSummaryFrom
    public let text: LibrarianPromptCasesText
    public let maxTokens: Int
    public let temperature: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "prompt", "from", "text", "maxTokens", "temperature"],
        in: "ProtocolData.LibrarianPromptCasesResourceSummary")
      self.why = try c.value("why")
      try c.fixed("prompt", "resource-summary")
      self.from = try c.value("from")
      self.text = try c.value("text")
      self.maxTokens = try c.value("maxTokens")
      self.temperature = try c.value("temperature")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("resource-summary", as: "prompt")
      try c.encode(self.from, as: "from")
      try c.encode(self.text, as: "text")
      try c.encode(self.maxTokens, as: "maxTokens")
      try c.encode(self.temperature, as: "temperature")
    }
  }
  /// `reference_suggestions_from` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesReferenceSuggestionsFrom: Codable, Sendable, Hashable {
    public let title: String
    public let entityType: String?
    public let stub: LibrarianPromptCasesText?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["title", "entityType", "stub"],
        in: "ProtocolData.LibrarianPromptCasesReferenceSuggestionsFrom")
      self.title = try c.value("title")
      self.entityType = try c.ifPresent("entityType")
      self.stub = try c.ifPresent("stub")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.title, as: "title")
      try c.encodeIfPresent(self.entityType, as: "entityType")
      try c.encodeIfPresent(self.stub, as: "stub")
    }
  }
  /// `reference_suggestions` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesReferenceSuggestions: Codable, Sendable, Hashable {
    public let why: String
    public let from: LibrarianPromptCasesReferenceSuggestionsFrom
    public let text: LibrarianPromptCasesText
    public let maxTokens: Int
    public let temperature: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "prompt", "from", "text", "maxTokens", "temperature"],
        in: "ProtocolData.LibrarianPromptCasesReferenceSuggestions")
      self.why = try c.value("why")
      try c.fixed("prompt", "reference-suggestions")
      self.from = try c.value("from")
      self.text = try c.value("text")
      self.maxTokens = try c.value("maxTokens")
      self.temperature = try c.value("temperature")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("reference-suggestions", as: "prompt")
      try c.encode(self.from, as: "from")
      try c.encode(self.text, as: "text")
      try c.encode(self.maxTokens, as: "maxTokens")
      try c.encode(self.temperature, as: "temperature")
    }
  }
  /// `annotation_summary_from` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesAnnotationSummaryFrom: Codable, Sendable, Hashable {
    public let resource: String
    public let before: LibrarianPromptCasesText
    public let selected: String
    public let after: LibrarianPromptCasesText
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "before", "selected", "after", "entityTypes"],
        in: "ProtocolData.LibrarianPromptCasesAnnotationSummaryFrom")
      self.resource = try c.value("resource")
      self.before = try c.value("before")
      self.selected = try c.value("selected")
      self.after = try c.value("after")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.before, as: "before")
      try c.encode(self.selected, as: "selected")
      try c.encode(self.after, as: "after")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `annotation_summary` of the model `librarian_prompt_cases`.
  public struct LibrarianPromptCasesAnnotationSummary: Codable, Sendable, Hashable {
    public let why: String
    public let from: LibrarianPromptCasesAnnotationSummaryFrom
    public let text: LibrarianPromptCasesText
    public let maxTokens: Int
    public let temperature: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "prompt", "from", "text", "maxTokens", "temperature"],
        in: "ProtocolData.LibrarianPromptCasesAnnotationSummary")
      self.why = try c.value("why")
      try c.fixed("prompt", "annotation-summary")
      self.from = try c.value("from")
      self.text = try c.value("text")
      self.maxTokens = try c.value("maxTokens")
      self.temperature = try c.value("temperature")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("annotation-summary", as: "prompt")
      try c.encode(self.from, as: "from")
      try c.encode(self.text, as: "text")
      try c.encode(self.maxTokens, as: "maxTokens")
      try c.encode(self.temperature, as: "temperature")
    }
  }
  /// `cases_item` of the model `librarian_prompt_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianPromptCasesCasesItem: Codable, Sendable, Hashable {
    case score(LibrarianPromptCasesScore)
    case relationship(LibrarianPromptCasesRelationship)
    case resourceSummary(LibrarianPromptCasesResourceSummary)
    case referenceSuggestions(LibrarianPromptCasesReferenceSuggestions)
    case annotationSummary(LibrarianPromptCasesAnnotationSummary)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          allowed: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          fixed: [.init(property: "prompt", values: [.text("score")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          allowed: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          fixed: [.init(property: "prompt", values: [.text("relationship")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          allowed: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          fixed: [.init(property: "prompt", values: [.text("resource-summary")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          allowed: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          fixed: [.init(property: "prompt", values: [.text("reference-suggestions")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          allowed: ["why", "prompt", "from", "text", "maxTokens", "temperature"],
          fixed: [.init(property: "prompt", values: [.text("annotation-summary")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianPromptCasesCasesItem", members: Self.members,
        variants: [
          ("score", { decoder in try Self.score(LibrarianPromptCasesScore(from: decoder)) }),
          (
            "relationship",
            { decoder in try Self.relationship(LibrarianPromptCasesRelationship(from: decoder)) }
          ),
          (
            "resourceSummary",
            { decoder in
              try Self.resourceSummary(LibrarianPromptCasesResourceSummary(from: decoder))
            }
          ),
          (
            "referenceSuggestions",
            { decoder in
              try Self.referenceSuggestions(LibrarianPromptCasesReferenceSuggestions(from: decoder))
            }
          ),
          (
            "annotationSummary",
            { decoder in
              try Self.annotationSummary(LibrarianPromptCasesAnnotationSummary(from: decoder))
            }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .score(let value): try value.encode(to: encoder)
      case .relationship(let value): try value.encode(to: encoder)
      case .resourceSummary(let value): try value.encode(to: encoder)
      case .referenceSuggestions(let value): try value.encode(to: encoder)
      case .annotationSummary(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `librarian_prompt_cases` states it.
  public struct LibrarianPromptCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let elements: LibrarianPromptCasesElements
    public let cases: [LibrarianPromptCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "elements", "cases"], in: "ProtocolData.LibrarianPromptCasesTable")
      self.comment = try c.value("$comment")
      self.elements = try c.value("elements")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.elements, as: "elements")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `scores_item` of the model `librarian_reply_cases`.
  public struct LibrarianReplyCasesScoresItem: Codable, Sendable, Hashable {
    public let candidate: Int
    public let score: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["candidate", "score"], in: "ProtocolData.LibrarianReplyCasesScoresItem")
      self.candidate = try c.value("candidate")
      self.score = try c.value("score")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.candidate, as: "candidate")
      try c.encode(self.score, as: "score")
    }
  }
  /// `scores` of the model `librarian_reply_cases`.
  public struct LibrarianReplyCasesScores: Codable, Sendable, Hashable {
    public let why: String
    public let elements: [JSONValue]
    public let candidates: Int
    public let scores: [LibrarianReplyCasesScoresItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "reader", "elements", "candidates", "scores"],
        in: "ProtocolData.LibrarianReplyCasesScores")
      self.why = try c.value("why")
      try c.fixed("reader", "scores")
      self.elements = try c.value("elements")
      self.candidates = try c.value("candidates")
      self.scores = try c.value("scores")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("scores", as: "reader")
      try c.encode(self.elements, as: "elements")
      try c.encode(self.candidates, as: "candidates")
      try c.encode(self.scores, as: "scores")
    }
  }
  /// `suggestions` of the model `librarian_reply_cases`.
  public struct LibrarianReplyCasesSuggestions: Codable, Sendable, Hashable {
    public let why: String
    public let elements: [JSONValue]
    public let suggestions: [String]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "reader", "elements", "suggestions"],
        in: "ProtocolData.LibrarianReplyCasesSuggestions")
      self.why = try c.value("why")
      try c.fixed("reader", "suggestions")
      self.elements = try c.value("elements")
      self.suggestions = try c.value("suggestions")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("suggestions", as: "reader")
      try c.encode(self.elements, as: "elements")
      try c.encode(self.suggestions, as: "suggestions")
    }
  }
  /// `cases_item` of the model `librarian_reply_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianReplyCasesCasesItem: Codable, Sendable, Hashable {
    case scores(LibrarianReplyCasesScores)
    case suggestions(LibrarianReplyCasesSuggestions)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "reader", "elements", "candidates", "scores"],
          allowed: ["why", "reader", "elements", "candidates", "scores"],
          fixed: [.init(property: "reader", values: [.text("scores")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "reader", "elements", "suggestions"],
          allowed: ["why", "reader", "elements", "suggestions"],
          fixed: [.init(property: "reader", values: [.text("suggestions")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianReplyCasesCasesItem", members: Self.members,
        variants: [
          ("scores", { decoder in try Self.scores(LibrarianReplyCasesScores(from: decoder)) }),
          (
            "suggestions",
            { decoder in try Self.suggestions(LibrarianReplyCasesSuggestions(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .scores(let value): try value.encode(to: encoder)
      case .suggestions(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `librarian_reply_cases` states it.
  public struct LibrarianReplyCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [LibrarianReplyCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.LibrarianReplyCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `object_` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesObject: Codable, Sendable, Hashable {
    public let fails: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.LibrarianScoreCasesObject")
      self.fails = try c.value("fails")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.fails, as: "fails")
    }
  }
  /// `by_name` of the model `librarian_score_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianScoreCasesByName: Codable, Sendable, Hashable {
    case array([String])
    case object(LibrarianScoreCasesObject)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .list, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianScoreCasesByName", members: Self.members,
        variants: [
          ("array", { decoder in try Self.array([String](from: decoder)) }),
          ("object", { decoder in try Self.object(LibrarianScoreCasesObject(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .array(let value): try value.encode(to: encoder)
      case .object(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `by_id_value` of the model `librarian_score_cases`.
  public enum LibrarianScoreCasesByIdValue: String, Codable, Sendable, CaseIterable {
    case held = "held"
    case absent = "absent"
    case fails = "fails"
  }
  /// `graph` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesGraph: Codable, Sendable, Hashable {
    public let byName: LibrarianScoreCasesByName?
    public let byEntityType: [String]?
    public let byId: [String: LibrarianScoreCasesByIdValue]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["byName", "byEntityType", "byId"], in: "ProtocolData.LibrarianScoreCasesGraph")
      self.byName = try c.ifPresent("byName")
      self.byEntityType = try c.ifPresent("byEntityType")
      self.byId = try c.ifPresent("byId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.byName, as: "byName")
      try c.encodeIfPresent(self.byEntityType, as: "byEntityType")
      try c.encodeIfPresent(self.byId, as: "byId")
    }
  }
  /// `hits_item` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesHitsItem: Codable, Sendable, Hashable {
    public let resourceId: String
    public let score: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["resourceId", "score"], in: "ProtocolData.LibrarianScoreCasesHitsItem")
      self.resourceId = try c.value("resourceId")
      self.score = try c.value("score")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.score, as: "score")
    }
  }
  /// `hits` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesHits: Codable, Sendable, Hashable {
    public let hits: [LibrarianScoreCasesHitsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["hits"], in: "ProtocolData.LibrarianScoreCasesHits")
      self.hits = try c.value("hits")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.hits, as: "hits")
    }
  }
  /// `fails` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesFails: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.LibrarianScoreCasesFails")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "fails")
    }
  }
  /// `vectors` of the model `librarian_score_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianScoreCasesVectors: Codable, Sendable, Hashable {
    case hits(LibrarianScoreCasesHits)
    case fails(LibrarianScoreCasesFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .object, required: ["hits"], allowed: ["hits"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianScoreCasesVectors", members: Self.members,
        variants: [
          ("hits", { decoder in try Self.hits(LibrarianScoreCasesHits(from: decoder)) }),
          ("fails", { decoder in try Self.fails(LibrarianScoreCasesFails(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .hits(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `views_value` of the model `librarian_score_cases`.
  public enum LibrarianScoreCasesViewsValue: String, Codable, Sendable, CaseIterable {
    case held = "held"
    case absent = "absent"
  }
  /// `librarian_prompt_score` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesLibrarianPromptScore: Codable, Sendable, Hashable {
    public let candidate: Double
    public let score: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["candidate", "score"], in: "ProtocolData.LibrarianScoreCasesLibrarianPromptScore")
      self.candidate = try c.value("candidate")
      self.score = try c.value("score")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.candidate, as: "candidate")
      try c.encode(self.score, as: "score")
    }
  }
  /// `answers` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesAnswers: Codable, Sendable, Hashable {
    public let shown: [String]
    public let answers: [LibrarianScoreCasesLibrarianPromptScore]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["shown", "answers"], in: "ProtocolData.LibrarianScoreCasesAnswers")
      self.shown = try c.value("shown")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.shown, as: "shown")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `model_fails` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesModelFails: Codable, Sendable, Hashable {
    public let shown: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["shown", "fails"], in: "ProtocolData.LibrarianScoreCasesModelFails")
      self.shown = try c.value("shown")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.shown, as: "shown")
      try c.encode(true, as: "fails")
    }
  }
  /// `model` of the model `librarian_score_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianScoreCasesModel: Codable, Sendable, Hashable {
    case answers(LibrarianScoreCasesAnswers)
    case fails(LibrarianScoreCasesModelFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["shown", "answers"], allowed: ["shown", "answers"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["shown", "fails"], allowed: ["shown", "fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianScoreCasesModel", members: Self.members,
        variants: [
          ("answers", { decoder in try Self.answers(LibrarianScoreCasesAnswers(from: decoder)) }),
          ("fails", { decoder in try Self.fails(LibrarianScoreCasesModelFails(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `results_item` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesResultsItem: Codable, Sendable, Hashable {
    public let id: String
    public let score: Double
    public let matchReason: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "score", "matchReason"], in: "ProtocolData.LibrarianScoreCasesResultsItem")
      self.id = try c.value("id")
      self.score = try c.value("score")
      self.matchReason = try c.value("matchReason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.score, as: "score")
      try c.encode(self.matchReason, as: "matchReason")
    }
  }
  /// `results` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesResults: Codable, Sendable, Hashable {
    public let why: String
    public let now: String
    public let request: JSONValue
    public let resources: [JSONValue]
    public let graph: LibrarianScoreCasesGraph
    public let vectors: LibrarianScoreCasesVectors?
    public let term: String
    public let views: [String: LibrarianScoreCasesViewsValue]?
    public let model: LibrarianScoreCasesModel?
    public let results: [LibrarianScoreCasesResultsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "now", "request", "resources", "graph", "vectors", "term", "views", "model",
          "results",
        ], in: "ProtocolData.LibrarianScoreCasesResults")
      self.why = try c.value("why")
      self.now = try c.value("now")
      self.request = try c.value("request")
      self.resources = try c.value("resources")
      self.graph = try c.value("graph")
      self.vectors = try c.ifPresent("vectors")
      self.term = try c.value("term")
      self.views = try c.ifPresent("views")
      self.model = try c.ifPresent("model")
      self.results = try c.value("results")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.now, as: "now")
      try c.encode(self.request, as: "request")
      try c.encode(self.resources, as: "resources")
      try c.encode(self.graph, as: "graph")
      try c.encodeIfPresent(self.vectors, as: "vectors")
      try c.encode(self.term, as: "term")
      try c.encodeIfPresent(self.views, as: "views")
      try c.encodeIfPresent(self.model, as: "model")
      try c.encode(self.results, as: "results")
    }
  }
  /// `failed` of the model `librarian_score_cases`.
  public struct LibrarianScoreCasesFailed: Codable, Sendable, Hashable {
    public let why: String
    public let now: String
    public let request: JSONValue
    public let resources: [JSONValue]
    public let graph: LibrarianScoreCasesGraph
    public let vectors: LibrarianScoreCasesVectors?
    public let failed: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "now", "request", "resources", "graph", "vectors", "failed"],
        in: "ProtocolData.LibrarianScoreCasesFailed")
      self.why = try c.value("why")
      self.now = try c.value("now")
      self.request = try c.value("request")
      self.resources = try c.value("resources")
      self.graph = try c.value("graph")
      self.vectors = try c.ifPresent("vectors")
      self.failed = try c.value("failed")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.now, as: "now")
      try c.encode(self.request, as: "request")
      try c.encode(self.resources, as: "resources")
      try c.encode(self.graph, as: "graph")
      try c.encodeIfPresent(self.vectors, as: "vectors")
      try c.encode(self.failed, as: "failed")
    }
  }
  /// `cases_item` of the model `librarian_score_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianScoreCasesCasesItem: Codable, Sendable, Hashable {
    case results(LibrarianScoreCasesResults)
    case failed(LibrarianScoreCasesFailed)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: ["why", "now", "request", "resources", "graph", "term", "results"],
          allowed: [
            "why", "now", "request", "resources", "graph", "vectors", "term", "views", "model",
            "results",
          ], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "now", "request", "resources", "graph", "failed"],
          allowed: ["why", "now", "request", "resources", "graph", "vectors", "failed"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianScoreCasesCasesItem", members: Self.members,
        variants: [
          ("results", { decoder in try Self.results(LibrarianScoreCasesResults(from: decoder)) }),
          ("failed", { decoder in try Self.failed(LibrarianScoreCasesFailed(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .results(let value): try value.encode(to: encoder)
      case .failed(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `librarian_score_cases` states it.
  public struct LibrarianScoreCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [LibrarianScoreCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.LibrarianScoreCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `match_resources_response_match_kind` of the model `librarian_search_cases`.
  public enum LibrarianSearchCasesMatchResourcesResponseMatchKind: String, Codable, Sendable,
    CaseIterable
  {
    case lexical = "lexical"
    case semantic = "semantic"
  }
  /// `page_page` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesPagePage: Codable, Sendable, Hashable {
    public let resources: [JSONValue]
    public let total: Int
    public let matchKind: LibrarianSearchCasesMatchResourcesResponseMatchKind
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resources", "total", "matchKind"], in: "ProtocolData.LibrarianSearchCasesPagePage")
      self.resources = try c.value("resources")
      self.total = try c.value("total")
      self.matchKind = try c.value("matchKind")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.total, as: "total")
      try c.encode(self.matchKind, as: "matchKind")
    }
  }
  /// `asked` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesAsked: Codable, Sendable, Hashable {
    public let search: String
    public let offset: Int
    public let limit: Int
    public let archived: Bool?
    public let entityTypes: [String]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["search", "offset", "limit", "archived", "entityTypes"],
        in: "ProtocolData.LibrarianSearchCasesAsked")
      self.search = try c.value("search")
      self.offset = try c.value("offset")
      self.limit = try c.value("limit")
      self.archived = try c.ifPresent("archived")
      self.entityTypes = try c.ifPresent("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.search, as: "search")
      try c.encode(self.offset, as: "offset")
      try c.encode(self.limit, as: "limit")
      try c.encodeIfPresent(self.archived, as: "archived")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
    }
  }
  /// `answers_answers` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesAnswersAnswers: Codable, Sendable, Hashable {
    public let resources: [JSONValue]
    public let total: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resources", "total"], in: "ProtocolData.LibrarianSearchCasesAnswersAnswers")
      self.resources = try c.value("resources")
      self.total = try c.value("total")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.total, as: "total")
    }
  }
  /// `answers` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesAnswers: Codable, Sendable, Hashable {
    public let asked: LibrarianSearchCasesAsked
    public let answers: LibrarianSearchCasesAnswersAnswers
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["asked", "answers"], in: "ProtocolData.LibrarianSearchCasesAnswers")
      self.asked = try c.value("asked")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asked, as: "asked")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `fails` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesFails: Codable, Sendable, Hashable {
    public let asked: LibrarianSearchCasesAsked
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["asked", "fails"], in: "ProtocolData.LibrarianSearchCasesFails")
      self.asked = try c.value("asked")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asked, as: "asked")
      try c.encode(true, as: "fails")
    }
  }
  /// `graph` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesGraph: Codable, Sendable, Hashable {
    case answers(LibrarianSearchCasesAnswers)
    case fails(LibrarianSearchCasesFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["asked", "answers"], allowed: ["asked", "answers"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["asked", "fails"], allowed: ["asked", "fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesGraph", members: Self.members,
        variants: [
          ("answers", { decoder in try Self.answers(LibrarianSearchCasesAnswers(from: decoder)) }),
          ("fails", { decoder in try Self.fails(LibrarianSearchCasesFails(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `embedding_answers` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesEmbeddingAnswers: Codable, Sendable, Hashable {
    public let asked: String
    public let answers: [Double]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["asked", "answers"], in: "ProtocolData.LibrarianSearchCasesEmbeddingAnswers")
      self.asked = try c.value("asked")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asked, as: "asked")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `embedding_fails` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesEmbeddingFails: Codable, Sendable, Hashable {
    public let asked: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["asked", "fails"], in: "ProtocolData.LibrarianSearchCasesEmbeddingFails")
      self.asked = try c.value("asked")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asked, as: "asked")
      try c.encode(true, as: "fails")
    }
  }
  /// `embedding` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesEmbedding: Codable, Sendable, Hashable {
    case answers(LibrarianSearchCasesEmbeddingAnswers)
    case fails(LibrarianSearchCasesEmbeddingFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["asked", "answers"], allowed: ["asked", "answers"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["asked", "fails"], allowed: ["asked", "fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesEmbedding", members: Self.members,
        variants: [
          (
            "answers",
            { decoder in try Self.answers(LibrarianSearchCasesEmbeddingAnswers(from: decoder)) }
          ),
          (
            "fails",
            { decoder in try Self.fails(LibrarianSearchCasesEmbeddingFails(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `index_answers_asked` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesIndexAnswersAsked: Codable, Sendable, Hashable {
    public let embedding: [Double]
    public let limit: Int
    public let entityTypes: [String]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["embedding", "limit", "entityTypes"],
        in: "ProtocolData.LibrarianSearchCasesIndexAnswersAsked")
      self.embedding = try c.value("embedding")
      self.limit = try c.value("limit")
      self.entityTypes = try c.ifPresent("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.embedding, as: "embedding")
      try c.encode(self.limit, as: "limit")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
    }
  }
  /// `answers_item` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesAnswersItem: Codable, Sendable, Hashable {
    public let id: String
    public let resourceId: String
    public let score: Double
    public let text: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "resourceId", "score", "text"], in: "ProtocolData.LibrarianSearchCasesAnswersItem")
      self.id = try c.value("id")
      self.resourceId = try c.value("resourceId")
      self.score = try c.value("score")
      self.text = try c.value("text")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.score, as: "score")
      try c.encode(self.text, as: "text")
    }
  }
  /// `index_answers` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesIndexAnswers: Codable, Sendable, Hashable {
    public let asked: LibrarianSearchCasesIndexAnswersAsked
    public let answers: [LibrarianSearchCasesAnswersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["asked", "answers"], in: "ProtocolData.LibrarianSearchCasesIndexAnswers")
      self.asked = try c.value("asked")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asked, as: "asked")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `index_fails` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesIndexFails: Codable, Sendable, Hashable {
    public let asked: LibrarianSearchCasesIndexAnswersAsked
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["asked", "fails"], in: "ProtocolData.LibrarianSearchCasesIndexFails")
      self.asked = try c.value("asked")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asked, as: "asked")
      try c.encode(true, as: "fails")
    }
  }
  /// `index` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesIndex: Codable, Sendable, Hashable {
    case answers(LibrarianSearchCasesIndexAnswers)
    case fails(LibrarianSearchCasesIndexFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["asked", "answers"], allowed: ["asked", "answers"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["asked", "fails"], allowed: ["asked", "fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesIndex", members: Self.members,
        variants: [
          (
            "answers",
            { decoder in try Self.answers(LibrarianSearchCasesIndexAnswers(from: decoder)) }
          ),
          ("fails", { decoder in try Self.fails(LibrarianSearchCasesIndexFails(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `item_graph_answers` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesItemGraphAnswers: Codable, Sendable, Hashable {
    public let answers: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["answers"], in: "ProtocolData.LibrarianSearchCasesItemGraphAnswers")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `item_graph_fails` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesItemGraphFails: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.LibrarianSearchCasesItemGraphFails")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "fails")
    }
  }
  /// `item_graph` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesItemGraph: Codable, Sendable, Hashable {
    case answers(LibrarianSearchCasesItemGraphAnswers)
    case fails(LibrarianSearchCasesItemGraphFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["answers"], allowed: ["answers"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesItemGraph", members: Self.members,
        variants: [
          (
            "answers",
            { decoder in try Self.answers(LibrarianSearchCasesItemGraphAnswers(from: decoder)) }
          ),
          (
            "fails",
            { decoder in try Self.fails(LibrarianSearchCasesItemGraphFails(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `resource_annotations` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesResourceAnnotations: Codable, Sendable, Hashable {
    public let resourceId: String
    public let annotations: [JSONValue]
    public let version: Int
    public let updatedAt: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "annotations", "version", "updatedAt"],
        in: "ProtocolData.LibrarianSearchCasesResourceAnnotations")
      self.resourceId = try c.value("resourceId")
      self.annotations = try c.value("annotations")
      self.version = try c.value("version")
      self.updatedAt = try c.value("updatedAt")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.version, as: "version")
      try c.encode(self.updatedAt, as: "updatedAt")
    }
  }
  /// `resource_view` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesResourceView: Codable, Sendable, Hashable {
    public let resource: JSONValue
    public let annotations: LibrarianSearchCasesResourceAnnotations
    public let lastSequence: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "annotations", "lastSequence"],
        in: "ProtocolData.LibrarianSearchCasesResourceView")
      self.resource = try c.value("resource")
      self.annotations = try c.value("annotations")
      self.lastSequence = try c.value("lastSequence")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.lastSequence, as: "lastSequence")
    }
  }
  /// `view_answers` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesViewAnswers: Codable, Sendable, Hashable {
    public let answers: LibrarianSearchCasesResourceView?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["answers"], in: "ProtocolData.LibrarianSearchCasesViewAnswers")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `view_fails` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesViewFails: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.LibrarianSearchCasesViewFails")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "fails")
    }
  }
  /// `view` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesView: Codable, Sendable, Hashable {
    case answers(LibrarianSearchCasesViewAnswers)
    case fails(LibrarianSearchCasesViewFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["answers"], allowed: ["answers"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesView", members: Self.members,
        variants: [
          (
            "answers",
            { decoder in try Self.answers(LibrarianSearchCasesViewAnswers(from: decoder)) }
          ),
          ("fails", { decoder in try Self.fails(LibrarianSearchCasesViewFails(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `hydrated_item` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesHydratedItem: Codable, Sendable, Hashable {
    public let resource: String
    public let graph: LibrarianSearchCasesItemGraph
    public let view: LibrarianSearchCasesView?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resource", "graph", "view"], in: "ProtocolData.LibrarianSearchCasesHydratedItem")
      self.resource = try c.value("resource")
      self.graph = try c.value("graph")
      self.view = try c.ifPresent("view")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resource, as: "resource")
      try c.encode(self.graph, as: "graph")
      try c.encodeIfPresent(self.view, as: "view")
    }
  }
  /// `page` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesPage: Codable, Sendable, Hashable {
    public let filters: JSONValue
    public let semanticFloor: Double
    public let page: LibrarianSearchCasesPagePage
    public let graph: LibrarianSearchCasesGraph?
    public let embedding: LibrarianSearchCasesEmbedding?
    public let index: LibrarianSearchCasesIndex?
    public let hydrated: [LibrarianSearchCasesHydratedItem]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["filters", "semanticFloor", "page", "graph", "embedding", "index", "hydrated"],
        in: "ProtocolData.LibrarianSearchCasesPage")
      self.filters = try c.value("filters")
      self.semanticFloor = try c.value("semanticFloor")
      self.page = try c.value("page")
      self.graph = try c.ifPresent("graph")
      self.embedding = try c.ifPresent("embedding")
      self.index = try c.ifPresent("index")
      self.hydrated = try c.ifPresent("hydrated")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.filters, as: "filters")
      try c.encode(self.semanticFloor, as: "semanticFloor")
      try c.encode(self.page, as: "page")
      try c.encodeIfPresent(self.graph, as: "graph")
      try c.encodeIfPresent(self.embedding, as: "embedding")
      try c.encodeIfPresent(self.index, as: "index")
      try c.encodeIfPresent(self.hydrated, as: "hydrated")
    }
  }
  /// `search_search_fails` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesSearchSearchFails: Codable, Sendable, Hashable {
    public let filters: JSONValue
    public let semanticFloor: Double
    public let graph: LibrarianSearchCasesGraph?
    public let embedding: LibrarianSearchCasesEmbedding?
    public let index: LibrarianSearchCasesIndex?
    public let hydrated: [LibrarianSearchCasesHydratedItem]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["filters", "semanticFloor", "graph", "embedding", "index", "hydrated", "fails"],
        in: "ProtocolData.LibrarianSearchCasesSearchSearchFails")
      self.filters = try c.value("filters")
      self.semanticFloor = try c.value("semanticFloor")
      self.graph = try c.ifPresent("graph")
      self.embedding = try c.ifPresent("embedding")
      self.index = try c.ifPresent("index")
      self.hydrated = try c.ifPresent("hydrated")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.filters, as: "filters")
      try c.encode(self.semanticFloor, as: "semanticFloor")
      try c.encodeIfPresent(self.graph, as: "graph")
      try c.encodeIfPresent(self.embedding, as: "embedding")
      try c.encodeIfPresent(self.index, as: "index")
      try c.encodeIfPresent(self.hydrated, as: "hydrated")
      try c.encode(true, as: "fails")
    }
  }
  /// `search_search` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesSearchSearch: Codable, Sendable, Hashable {
    case page(LibrarianSearchCasesPage)
    case fails(LibrarianSearchCasesSearchSearchFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["filters", "semanticFloor", "page"],
          allowed: ["filters", "semanticFloor", "page", "graph", "embedding", "index", "hydrated"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["filters", "semanticFloor", "fails"],
          allowed: [
            "filters", "semanticFloor", "graph", "embedding", "index", "hydrated", "fails",
          ], fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesSearchSearch",
        members: Self.members,
        variants: [
          ("page", { decoder in try Self.page(LibrarianSearchCasesPage(from: decoder)) }),
          (
            "fails",
            { decoder in try Self.fails(LibrarianSearchCasesSearchSearchFails(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .page(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `search` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesSearch: Codable, Sendable, Hashable {
    public let why: String
    public let search: LibrarianSearchCasesSearchSearch
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "search"], in: "ProtocolData.LibrarianSearchCasesSearch")
      self.why = try c.value("why")
      self.search = try c.value("search")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.search, as: "search")
    }
  }
  /// `served_value_answers` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesServedValueAnswers: Codable, Sendable, Hashable {
    public let text: String
    public let contentType: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["text", "contentType"], in: "ProtocolData.LibrarianSearchCasesServedValueAnswers")
      self.text = try c.value("text")
      self.contentType = try c.value("contentType")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.text, as: "text")
      try c.encode(self.contentType, as: "contentType")
    }
  }
  /// `served_value_fails` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesServedValueFails: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.LibrarianSearchCasesServedValueFails")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "fails")
    }
  }
  /// `served_value` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesServedValue: Codable, Sendable, Hashable {
    case answers(LibrarianSearchCasesServedValueAnswers)
    case fails(LibrarianSearchCasesServedValueFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["text", "contentType"], allowed: ["text", "contentType"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesServedValue", members: Self.members,
        variants: [
          (
            "answers",
            { decoder in try Self.answers(LibrarianSearchCasesServedValueAnswers(from: decoder)) }
          ),
          (
            "fails",
            { decoder in try Self.fails(LibrarianSearchCasesServedValueFails(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .answers(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `preview_preview` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesPreviewPreview: Codable, Sendable, Hashable {
    public let resources: [JSONValue]
    public let served: [String: LibrarianSearchCasesServedValue]
    public let previews: [String?]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resources", "served", "previews"], in: "ProtocolData.LibrarianSearchCasesPreviewPreview")
      self.resources = try c.value("resources")
      self.served = try c.value("served")
      self.previews = try c.value("previews")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.served, as: "served")
      try c.encode(self.previews, as: "previews")
    }
  }
  /// `preview` of the model `librarian_search_cases`.
  public struct LibrarianSearchCasesPreview: Codable, Sendable, Hashable {
    public let why: String
    public let preview: LibrarianSearchCasesPreviewPreview
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "preview"], in: "ProtocolData.LibrarianSearchCasesPreview")
      self.why = try c.value("why")
      self.preview = try c.value("preview")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.preview, as: "preview")
    }
  }
  /// `cases_item` of the model `librarian_search_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianSearchCasesCasesItem: Codable, Sendable, Hashable {
    case search(LibrarianSearchCasesSearch)
    case preview(LibrarianSearchCasesPreview)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "search"], allowed: ["why", "search"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "preview"], allowed: ["why", "preview"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianSearchCasesCasesItem", members: Self.members,
        variants: [
          ("search", { decoder in try Self.search(LibrarianSearchCasesSearch(from: decoder)) }),
          ("preview", { decoder in try Self.preview(LibrarianSearchCasesPreview(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .search(let value): try value.encode(to: encoder)
      case .preview(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `librarian_search_cases` states it.
  public struct LibrarianSearchCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [LibrarianSearchCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.LibrarianSearchCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `window` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesWindow: Codable, Sendable, Hashable {
    public let before: Int
    public let after: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["before", "after"], in: "ProtocolData.LibrarianWindowCasesWindow")
      self.before = try c.value("before")
      self.after = try c.value("after")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.before, as: "before")
      try c.encode(self.after, as: "after")
    }
  }
  /// `context_context` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesContextContext: Codable, Sendable, Hashable {
    public let before: String
    public let selected: String
    public let after: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["before", "selected", "after"], in: "ProtocolData.LibrarianWindowCasesContextContext")
      self.before = try c.value("before")
      self.selected = try c.value("selected")
      self.after = try c.value("after")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.before, as: "before")
      try c.encode(self.selected, as: "selected")
      try c.encode(self.after, as: "after")
    }
  }
  /// `context` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesContext: Codable, Sendable, Hashable {
    public let text: String
    public let selector: JSONValue?
    public let window: LibrarianWindowCasesWindow
    public let context: LibrarianWindowCasesContextContext
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["text", "selector", "window", "context"], in: "ProtocolData.LibrarianWindowCasesContext")
      self.text = try c.value("text")
      self.selector = try c.ifPresent("selector")
      self.window = try c.value("window")
      self.context = try c.value("context")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.selector, as: "selector")
      try c.encode(self.window, as: "window")
      try c.encode(self.context, as: "context")
    }
  }
  /// `refused` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesRefused: Codable, Sendable, Hashable {
    public let text: String
    public let selector: JSONValue?
    public let window: LibrarianWindowCasesWindow
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["text", "selector", "window", "refused"], in: "ProtocolData.LibrarianWindowCasesRefused")
      self.text = try c.value("text")
      self.selector = try c.ifPresent("selector")
      self.window = try c.value("window")
      try c.fixed("refused", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.selector, as: "selector")
      try c.encode(self.window, as: "window")
      try c.encode(true, as: "refused")
    }
  }
  /// `around_around` of the model `librarian_window_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianWindowCasesAroundAround: Codable, Sendable, Hashable {
    case context(LibrarianWindowCasesContext)
    case refused(LibrarianWindowCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["text", "window", "context"],
          allowed: ["text", "selector", "window", "context"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["text", "window", "refused"],
          allowed: ["text", "selector", "window", "refused"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianWindowCasesAroundAround",
        members: Self.members,
        variants: [
          ("context", { decoder in try Self.context(LibrarianWindowCasesContext(from: decoder)) }),
          ("refused", { decoder in try Self.refused(LibrarianWindowCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .context(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `around` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesAround: Codable, Sendable, Hashable {
    public let why: String
    public let around: LibrarianWindowCasesAroundAround
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "around"], in: "ProtocolData.LibrarianWindowCasesAround")
      self.why = try c.value("why")
      self.around = try c.value("around")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.around, as: "around")
    }
  }
  /// `gathered_gathered_context` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesGatheredGatheredContext: Codable, Sendable, Hashable {
    public let text: String
    public let selector: JSONValue?
    public let window: Int
    public let context: LibrarianWindowCasesContextContext?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["text", "selector", "window", "context"],
        in: "ProtocolData.LibrarianWindowCasesGatheredGatheredContext")
      self.text = try c.value("text")
      self.selector = try c.ifPresent("selector")
      self.window = try c.value("window")
      self.context = try c.value("context")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.selector, as: "selector")
      try c.encode(self.window, as: "window")
      try c.encode(self.context, as: "context")
    }
  }
  /// `gathered_gathered_refused` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesGatheredGatheredRefused: Codable, Sendable, Hashable {
    public let text: String
    public let selector: JSONValue?
    public let window: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["text", "selector", "window", "refused"],
        in: "ProtocolData.LibrarianWindowCasesGatheredGatheredRefused")
      self.text = try c.value("text")
      self.selector = try c.ifPresent("selector")
      self.window = try c.value("window")
      try c.fixed("refused", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.selector, as: "selector")
      try c.encode(self.window, as: "window")
      try c.encode(true, as: "refused")
    }
  }
  /// `gathered_gathered` of the model `librarian_window_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianWindowCasesGatheredGathered: Codable, Sendable, Hashable {
    case context(LibrarianWindowCasesGatheredGatheredContext)
    case refused(LibrarianWindowCasesGatheredGatheredRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["text", "window", "context"],
          allowed: ["text", "selector", "window", "context"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["text", "window", "refused"],
          allowed: ["text", "selector", "window", "refused"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianWindowCasesGatheredGathered",
        members: Self.members,
        variants: [
          (
            "context",
            { decoder in
              try Self.context(LibrarianWindowCasesGatheredGatheredContext(from: decoder))
            }
          ),
          (
            "refused",
            { decoder in
              try Self.refused(LibrarianWindowCasesGatheredGatheredRefused(from: decoder))
            }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .context(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `gathered` of the model `librarian_window_cases`.
  public struct LibrarianWindowCasesGathered: Codable, Sendable, Hashable {
    public let why: String
    public let gathered: LibrarianWindowCasesGatheredGathered
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "gathered"], in: "ProtocolData.LibrarianWindowCasesGathered")
      self.why = try c.value("why")
      self.gathered = try c.value("gathered")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.gathered, as: "gathered")
    }
  }
  /// `cases_item` of the model `librarian_window_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum LibrarianWindowCasesCasesItem: Codable, Sendable, Hashable {
    case around(LibrarianWindowCasesAround)
    case gathered(LibrarianWindowCasesGathered)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "around"], allowed: ["why", "around"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "gathered"], allowed: ["why", "gathered"], fixed: [],
          values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.LibrarianWindowCasesCasesItem", members: Self.members,
        variants: [
          ("around", { decoder in try Self.around(LibrarianWindowCasesAround(from: decoder)) }),
          (
            "gathered",
            { decoder in try Self.gathered(LibrarianWindowCasesGathered(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .around(let value): try value.encode(to: encoder)
      case .gathered(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `librarian_window_cases` states it.
  public struct LibrarianWindowCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [LibrarianWindowCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.LibrarianWindowCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `locales_item` of the model `locales_registry`.
  public struct LocalesRegistryLocalesItem: Codable, Sendable, Hashable {
    public let code: String
    public let nativeName: String
    public let englishName: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["code", "nativeName", "englishName"], in: "ProtocolData.LocalesRegistryLocalesItem")
      self.code = try c.value("code")
      self.nativeName = try c.value("nativeName")
      self.englishName = try c.value("englishName")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.code, as: "code")
      try c.encode(self.nativeName, as: "nativeName")
      try c.encode(self.englishName, as: "englishName")
    }
  }
  /// The table, as its schema's model `locales_registry` states it.
  public struct LocalesRegistryTable: Codable, Sendable, Hashable {
    public let comment: String
    public let locales: [LocalesRegistryLocalesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "locales"], in: "ProtocolData.LocalesRegistryTable")
      self.comment = try c.value("$comment")
      self.locales = try c.value("locales")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.locales, as: "locales")
    }
  }
  /// `cases_item` of the model `locales_tag_cases`.
  public struct LocalesTagCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let tag: String
    public let language: String?
    public let traditionalChinese: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "tag", "language", "traditionalChinese"],
        in: "ProtocolData.LocalesTagCasesCasesItem")
      self.why = try c.value("why")
      self.tag = try c.value("tag")
      self.language = try c.value("language")
      self.traditionalChinese = try c.value("traditionalChinese")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.tag, as: "tag")
      try c.encode(self.language, as: "language")
      try c.encode(self.traditionalChinese, as: "traditionalChinese")
    }
  }
  /// The table, as its schema's model `locales_tag_cases` states it.
  public struct LocalesTagCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [LocalesTagCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.LocalesTagCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `clone_format_item` of the model `media_types_cases`.
  public struct MediaTypesCasesCloneFormatItem: Codable, Sendable, Hashable {
    public let why: String
    public let source: String?
    public let format: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "source", "format"], in: "ProtocolData.MediaTypesCasesCloneFormatItem")
      self.why = try c.value("why")
      self.source = try c.value("source")
      self.format = try c.value("format")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.source, as: "source")
      try c.encode(self.format, as: "format")
    }
  }
  /// `storage_file_name_item` of the model `media_types_cases`.
  public struct MediaTypesCasesStorageFileNameItem: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let format: String
    public let fileName: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "name", "format", "fileName"], in: "ProtocolData.MediaTypesCasesStorageFileNameItem"
      )
      self.why = try c.value("why")
      self.name = try c.value("name")
      self.format = try c.value("format")
      self.fileName = try c.value("fileName")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode(self.format, as: "format")
      try c.encode(self.fileName, as: "fileName")
    }
  }
  /// `text_source_item` of the model `media_types_cases`.
  public struct MediaTypesCasesTextSourceItem: Codable, Sendable, Hashable {
    public let why: String
    public let format: String
    public let textSource: String
    public let yieldsGeometry: Bool
    public let derivesText: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "format", "textSource", "yieldsGeometry", "derivesText"],
        in: "ProtocolData.MediaTypesCasesTextSourceItem")
      self.why = try c.value("why")
      self.format = try c.value("format")
      self.textSource = try c.value("textSource")
      self.yieldsGeometry = try c.value("yieldsGeometry")
      self.derivesText = try c.value("derivesText")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.format, as: "format")
      try c.encode(self.textSource, as: "textSource")
      try c.encode(self.yieldsGeometry, as: "yieldsGeometry")
      try c.encode(self.derivesText, as: "derivesText")
    }
  }
  /// The table, as its schema's model `media_types_cases` states it.
  public struct MediaTypesCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cloneFormat: [MediaTypesCasesCloneFormatItem]
    public let storageFileName: [MediaTypesCasesStorageFileNameItem]
    public let textSource: [MediaTypesCasesTextSourceItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cloneFormat", "storageFileName", "textSource"],
        in: "ProtocolData.MediaTypesCasesTable")
      self.comment = try c.value("$comment")
      self.cloneFormat = try c.value("cloneFormat")
      self.storageFileName = try c.value("storageFileName")
      self.textSource = try c.value("textSource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cloneFormat, as: "cloneFormat")
      try c.encode(self.storageFileName, as: "storageFileName")
      try c.encode(self.textSource, as: "textSource")
    }
  }
  /// `people_item` of the model `principals_cases`.
  public struct PrincipalsCasesPeopleItem: Codable, Sendable, Hashable {
    public let why: String
    public let domain: String
    public let subject: String
    public let did: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "domain", "subject", "did"], in: "ProtocolData.PrincipalsCasesPeopleItem")
      self.why = try c.value("why")
      self.domain = try c.value("domain")
      self.subject = try c.value("subject")
      self.did = try c.value("did")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.domain, as: "domain")
      try c.encode(self.subject, as: "subject")
      try c.encode(self.did, as: "did")
    }
  }
  /// The table, as its schema's model `principals_cases` states it.
  public struct PrincipalsCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let person: String
    public let people: [PrincipalsCasesPeopleItem]
    public let agent: String
    public let agents: [PrincipalsCasesPeopleItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "person", "people", "agent", "agents"], in: "ProtocolData.PrincipalsCasesTable"
      )
      self.comment = try c.value("$comment")
      self.person = try c.value("person")
      self.people = try c.value("people")
      self.agent = try c.value("agent")
      self.agents = try c.value("agents")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.person, as: "person")
      try c.encode(self.people, as: "people")
      try c.encode(self.agent, as: "agent")
      try c.encode(self.agents, as: "agents")
    }
  }
  /// `kind` of the model `principals_kind_cases`.
  public enum PrincipalsKindCasesKind: String, Codable, Sendable, CaseIterable {
    case person = "person"
    case software = "software"
  }
  /// `cases_item` of the model `principals_kind_cases`.
  public struct PrincipalsKindCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let did: String
    public let kind: PrincipalsKindCasesKind
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "did", "kind"], in: "ProtocolData.PrincipalsKindCasesCasesItem")
      self.why = try c.value("why")
      self.did = try c.value("did")
      self.kind = try c.value("kind")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.did, as: "did")
      try c.encode(self.kind, as: "kind")
    }
  }
  /// The table, as its schema's model `principals_kind_cases` states it.
  public struct PrincipalsKindCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [PrincipalsKindCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.PrincipalsKindCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `profile` of the model `principals_naming_cases`.
  public struct PrincipalsNamingCasesProfile: Codable, Sendable, Hashable {
    public let name: String
    public let since: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["name", "since"], in: "ProtocolData.PrincipalsNamingCasesProfile")
      self.name = try c.value("name")
      self.since = try c.value("since")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.since, as: "since")
    }
  }
  /// `cases_item` of the model `principals_naming_cases`.
  public struct PrincipalsNamingCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let reply: JSONValue
    public let profiles: [String: PrincipalsNamingCasesProfile]
    public let named: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "reply", "profiles", "named"], in: "ProtocolData.PrincipalsNamingCasesCasesItem")
      self.why = try c.value("why")
      self.reply = try c.value("reply")
      self.profiles = try c.value("profiles")
      self.named = try c.value("named")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.reply, as: "reply")
      try c.encode(self.profiles, as: "profiles")
      try c.encode(self.named, as: "named")
    }
  }
  /// The table, as its schema's model `principals_naming_cases` states it.
  public struct PrincipalsNamingCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [PrincipalsNamingCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.PrincipalsNamingCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `read` of the model `resources_reader_cases`.
  public struct ResourcesReaderCasesRead: Codable, Sendable, Hashable {
    public let why: String
    public let resource: JSONValue
    public let primaryRepresentation: JSONValue?
    public let primaryMediaType: String?
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resource", "primaryRepresentation", "primaryMediaType", "entityTypes"],
        in: "ProtocolData.ResourcesReaderCasesRead")
      self.why = try c.value("why")
      self.resource = try c.value("resource")
      self.primaryRepresentation = try c.ifPresent("primaryRepresentation")
      self.primaryMediaType = try c.ifPresent("primaryMediaType")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resource, as: "resource")
      try c.encodeIfPresent(self.primaryRepresentation, as: "primaryRepresentation")
      try c.encodeIfPresent(self.primaryMediaType, as: "primaryMediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `reason` of the model `resources_reader_cases`.
  public enum ResourcesReaderCasesReason: String, Codable, Sendable, CaseIterable {
    case lacks = "lacks"
    case malformed = "malformed"
  }
  /// `refused` of the model `resources_reader_cases`.
  public struct ResourcesReaderCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let resource: JSONValue
    public let member: String
    public let reason: ResourcesReaderCasesReason
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resource", "refused", "member", "reason"],
        in: "ProtocolData.ResourcesReaderCasesRefused")
      self.why = try c.value("why")
      self.resource = try c.value("resource")
      try c.fixed("refused", true)
      self.member = try c.value("member")
      self.reason = try c.value("reason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resource, as: "resource")
      try c.encode(true, as: "refused")
      try c.encode(self.member, as: "member")
      try c.encode(self.reason, as: "reason")
    }
  }
  /// `cases_item` of the model `resources_reader_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum ResourcesReaderCasesCasesItem: Codable, Sendable, Hashable {
    case read(ResourcesReaderCasesRead)
    case refused(ResourcesReaderCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "resource", "entityTypes"],
          allowed: ["why", "resource", "primaryRepresentation", "primaryMediaType", "entityTypes"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "resource", "refused", "member", "reason"],
          allowed: ["why", "resource", "refused", "member", "reason"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.ResourcesReaderCasesCasesItem", members: Self.members,
        variants: [
          ("read", { decoder in try Self.read(ResourcesReaderCasesRead(from: decoder)) }),
          ("refused", { decoder in try Self.refused(ResourcesReaderCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .read(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `resources_reader_cases` states it.
  public struct ResourcesReaderCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [ResourcesReaderCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.ResourcesReaderCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `boot` of the model `retry_cases`.
  public struct RetryCasesBoot: Codable, Sendable, Hashable {
    public let why: String
    public let status: Int
    public let retries: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "rule", "status", "retries"], in: "ProtocolData.RetryCasesBoot")
      self.why = try c.value("why")
      try c.fixed("rule", "boot")
      self.status = try c.value("status")
      self.retries = try c.value("retries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("boot", as: "rule")
      try c.encode(self.status, as: "status")
      try c.encode(self.retries, as: "retries")
    }
  }
  /// `job` of the model `retry_cases`.
  public struct RetryCasesJob: Codable, Sendable, Hashable {
    public let why: String
    public let status: Int
    public let retries: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "rule", "status", "retries"], in: "ProtocolData.RetryCasesJob")
      self.why = try c.value("why")
      try c.fixed("rule", "job")
      self.status = try c.value("status")
      self.retries = try c.value("retries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("job", as: "rule")
      try c.encode(self.status, as: "status")
      try c.encode(self.retries, as: "retries")
    }
  }
  /// `transport` of the model `retry_cases`.
  public struct RetryCasesTransport: Codable, Sendable, Hashable {
    public let why: String
    public let status: Int?
    public let method: String?
    public let keyed: Bool?
    public let retries: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "rule", "status", "method", "keyed", "retries"],
        in: "ProtocolData.RetryCasesTransport")
      self.why = try c.value("why")
      try c.fixed("rule", "transport")
      self.status = try c.ifPresent("status")
      self.method = try c.ifPresent("method")
      self.keyed = try c.ifPresent("keyed")
      self.retries = try c.value("retries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("transport", as: "rule")
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.method, as: "method")
      try c.encodeIfPresent(self.keyed, as: "keyed")
      try c.encode(self.retries, as: "retries")
    }
  }
  /// `refresh` of the model `retry_cases`.
  public struct RetryCasesRefresh: Codable, Sendable, Hashable {
    public let why: String
    public let status: Int?
    public let retries: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "rule", "status", "retries"], in: "ProtocolData.RetryCasesRefresh")
      self.why = try c.value("why")
      try c.fixed("rule", "refresh")
      self.status = try c.ifPresent("status")
      self.retries = try c.value("retries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("refresh", as: "rule")
      try c.encodeIfPresent(self.status, as: "status")
      try c.encode(self.retries, as: "retries")
    }
  }
  /// `follow` of the model `retry_cases`.
  public struct RetryCasesFollow: Codable, Sendable, Hashable {
    public let why: String
    public let code: String
    public let retries: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "rule", "code", "retries"], in: "ProtocolData.RetryCasesFollow")
      self.why = try c.value("why")
      try c.fixed("rule", "follow")
      self.code = try c.value("code")
      self.retries = try c.value("retries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode("follow", as: "rule")
      try c.encode(self.code, as: "code")
      try c.encode(self.retries, as: "retries")
    }
  }
  /// `rules_item` of the model `retry_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum RetryCasesRulesItem: Codable, Sendable, Hashable {
    case boot(RetryCasesBoot)
    case job(RetryCasesJob)
    case transport(RetryCasesTransport)
    case refresh(RetryCasesRefresh)
    case follow(RetryCasesFollow)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "rule", "status", "retries"],
          allowed: ["why", "rule", "status", "retries"],
          fixed: [.init(property: "rule", values: [.text("boot")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "rule", "status", "retries"],
          allowed: ["why", "rule", "status", "retries"],
          fixed: [.init(property: "rule", values: [.text("job")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "rule", "retries"],
          allowed: ["why", "rule", "status", "method", "keyed", "retries"],
          fixed: [.init(property: "rule", values: [.text("transport")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "rule", "retries"],
          allowed: ["why", "rule", "status", "retries"],
          fixed: [.init(property: "rule", values: [.text("refresh")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "rule", "code", "retries"],
          allowed: ["why", "rule", "code", "retries"],
          fixed: [.init(property: "rule", values: [.text("follow")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.RetryCasesRulesItem", members: Self.members,
        variants: [
          ("boot", { decoder in try Self.boot(RetryCasesBoot(from: decoder)) }),
          ("job", { decoder in try Self.job(RetryCasesJob(from: decoder)) }),
          ("transport", { decoder in try Self.transport(RetryCasesTransport(from: decoder)) }),
          ("refresh", { decoder in try Self.refresh(RetryCasesRefresh(from: decoder)) }),
          ("follow", { decoder in try Self.follow(RetryCasesFollow(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .boot(let value): try value.encode(to: encoder)
      case .job(let value): try value.encode(to: encoder)
      case .transport(let value): try value.encode(to: encoder)
      case .refresh(let value): try value.encode(to: encoder)
      case .follow(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `retry_after_item` of the model `retry_cases`.
  public struct RetryCasesRetryAfterItem: Codable, Sendable, Hashable {
    public let why: String
    public let header: String?
    public let ms: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "header", "ms"], in: "ProtocolData.RetryCasesRetryAfterItem")
      self.why = try c.value("why")
      self.header = try c.value("header")
      self.ms = try c.value("ms")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.header, as: "header")
      try c.encode(self.ms, as: "ms")
    }
  }
  /// The table, as its schema's model `retry_cases` states it.
  public struct RetryCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let rules: [RetryCasesRulesItem]
    public let retryAfter: [RetryCasesRetryAfterItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "rules", "retryAfter"], in: "ProtocolData.RetryCasesTable")
      self.comment = try c.value("$comment")
      self.rules = try c.value("rules")
      self.retryAfter = try c.value("retryAfter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.rules, as: "rules")
      try c.encode(self.retryAfter, as: "retryAfter")
    }
  }
  /// `kept_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesKeptItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["key", "value"], in: "ProtocolData.SessionCacheCasesKeptItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `resource` of the model `session_cache_cases`.
  public struct SessionCacheCasesResource: Codable, Sendable, Hashable {
    public let name: String
    public let stored: JSONValue?
    public let storedText: String?
    public let kept: [SessionCacheCasesKeptItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "stored", "storedText", "kept"],
        in: "ProtocolData.SessionCacheCasesResource")
      self.name = try c.value("name")
      try c.fixed("query", "resource")
      self.stored = try c.ifPresent("stored")
      self.storedText = try c.ifPresent("storedText")
      self.kept = try c.value("kept")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("resource", as: "query")
      try c.encodeIfPresent(self.stored, as: "stored")
      try c.encodeIfPresent(self.storedText, as: "storedText")
      try c.encode(self.kept, as: "kept")
    }
  }
  /// `annotations_kept_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesAnnotationsKeptItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesAnnotationsKeptItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `annotations` of the model `session_cache_cases`.
  public struct SessionCacheCasesAnnotations: Codable, Sendable, Hashable {
    public let name: String
    public let stored: JSONValue?
    public let storedText: String?
    public let kept: [SessionCacheCasesAnnotationsKeptItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "stored", "storedText", "kept"],
        in: "ProtocolData.SessionCacheCasesAnnotations")
      self.name = try c.value("name")
      try c.fixed("query", "annotations")
      self.stored = try c.ifPresent("stored")
      self.storedText = try c.ifPresent("storedText")
      self.kept = try c.value("kept")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("annotations", as: "query")
      try c.encodeIfPresent(self.stored, as: "stored")
      try c.encodeIfPresent(self.storedText, as: "storedText")
      try c.encode(self.kept, as: "kept")
    }
  }
  /// `annotation_kept_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesAnnotationKeptItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["key", "value"], in: "ProtocolData.SessionCacheCasesAnnotationKeptItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `annotation` of the model `session_cache_cases`.
  public struct SessionCacheCasesAnnotation: Codable, Sendable, Hashable {
    public let name: String
    public let stored: JSONValue?
    public let storedText: String?
    public let kept: [SessionCacheCasesAnnotationKeptItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "stored", "storedText", "kept"],
        in: "ProtocolData.SessionCacheCasesAnnotation")
      self.name = try c.value("name")
      try c.fixed("query", "annotation")
      self.stored = try c.ifPresent("stored")
      self.storedText = try c.ifPresent("storedText")
      self.kept = try c.value("kept")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("annotation", as: "query")
      try c.encodeIfPresent(self.stored, as: "stored")
      try c.encodeIfPresent(self.storedText, as: "storedText")
      try c.encode(self.kept, as: "kept")
    }
  }
  /// `entity_types_kept_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesEntityTypesKeptItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesEntityTypesKeptItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `entity_types` of the model `session_cache_cases`.
  public struct SessionCacheCasesEntityTypes: Codable, Sendable, Hashable {
    public let name: String
    public let stored: JSONValue?
    public let storedText: String?
    public let kept: [SessionCacheCasesEntityTypesKeptItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "stored", "storedText", "kept"],
        in: "ProtocolData.SessionCacheCasesEntityTypes")
      self.name = try c.value("name")
      try c.fixed("query", "entityTypes")
      self.stored = try c.ifPresent("stored")
      self.storedText = try c.ifPresent("storedText")
      self.kept = try c.value("kept")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("entityTypes", as: "query")
      try c.encodeIfPresent(self.stored, as: "stored")
      try c.encodeIfPresent(self.storedText, as: "storedText")
      try c.encode(self.kept, as: "kept")
    }
  }
  /// `tag_schemas_kept_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesTagSchemasKeptItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["key", "value"], in: "ProtocolData.SessionCacheCasesTagSchemasKeptItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `tag_schemas` of the model `session_cache_cases`.
  public struct SessionCacheCasesTagSchemas: Codable, Sendable, Hashable {
    public let name: String
    public let stored: JSONValue?
    public let storedText: String?
    public let kept: [SessionCacheCasesTagSchemasKeptItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "stored", "storedText", "kept"],
        in: "ProtocolData.SessionCacheCasesTagSchemas")
      self.name = try c.value("name")
      try c.fixed("query", "tagSchemas")
      self.stored = try c.ifPresent("stored")
      self.storedText = try c.ifPresent("storedText")
      self.kept = try c.value("kept")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("tagSchemas", as: "query")
      try c.encodeIfPresent(self.stored, as: "stored")
      try c.encodeIfPresent(self.storedText, as: "storedText")
      try c.encode(self.kept, as: "kept")
    }
  }
  /// `cases_item` of the model `session_cache_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum SessionCacheCasesCasesItem: Codable, Sendable, Hashable {
    case resource(SessionCacheCasesResource)
    case annotations(SessionCacheCasesAnnotations)
    case annotation(SessionCacheCasesAnnotation)
    case entityTypes(SessionCacheCasesEntityTypes)
    case tagSchemas(SessionCacheCasesTagSchemas)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "kept"],
          allowed: ["name", "query", "stored", "storedText", "kept"],
          fixed: [.init(property: "query", values: [.text("resource")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "kept"],
          allowed: ["name", "query", "stored", "storedText", "kept"],
          fixed: [.init(property: "query", values: [.text("annotations")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "kept"],
          allowed: ["name", "query", "stored", "storedText", "kept"],
          fixed: [.init(property: "query", values: [.text("annotation")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "kept"],
          allowed: ["name", "query", "stored", "storedText", "kept"],
          fixed: [.init(property: "query", values: [.text("entityTypes")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "kept"],
          allowed: ["name", "query", "stored", "storedText", "kept"],
          fixed: [.init(property: "query", values: [.text("tagSchemas")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.SessionCacheCasesCasesItem", members: Self.members,
        variants: [
          ("resource", { decoder in try Self.resource(SessionCacheCasesResource(from: decoder)) }),
          (
            "annotations",
            { decoder in try Self.annotations(SessionCacheCasesAnnotations(from: decoder)) }
          ),
          (
            "annotation",
            { decoder in try Self.annotation(SessionCacheCasesAnnotation(from: decoder)) }
          ),
          (
            "entityTypes",
            { decoder in try Self.entityTypes(SessionCacheCasesEntityTypes(from: decoder)) }
          ),
          (
            "tagSchemas",
            { decoder in try Self.tagSchemas(SessionCacheCasesTagSchemas(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resource(let value): try value.encode(to: encoder)
      case .annotations(let value): try value.encode(to: encoder)
      case .annotation(let value): try value.encode(to: encoder)
      case .entityTypes(let value): try value.encode(to: encoder)
      case .tagSchemas(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["key", "value"], in: "ProtocolData.SessionCacheCasesHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesEntriesItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["key", "value"], in: "ProtocolData.SessionCacheCasesEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `written` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["version", "entries"], in: "ProtocolData.SessionCacheCasesWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `writes_item_resource` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemResource: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesHeldItem]
    public let written: SessionCacheCasesWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"], in: "ProtocolData.SessionCacheCasesWritesItemResource"
      )
      self.name = try c.value("name")
      try c.fixed("query", "resource")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("resource", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `writes_item_annotations_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemAnnotationsHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesWritesItemAnnotationsHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWrittenEntriesItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["key", "value"], in: "ProtocolData.SessionCacheCasesWrittenEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `writes_item_annotations_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemAnnotationsWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"], in: "ProtocolData.SessionCacheCasesWritesItemAnnotationsWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `writes_item_annotations` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemAnnotations: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesWritesItemAnnotationsHeldItem]
    public let written: SessionCacheCasesWritesItemAnnotationsWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesWritesItemAnnotations")
      self.name = try c.value("name")
      try c.fixed("query", "annotations")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("annotations", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `writes_item_annotation_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemAnnotationHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesWritesItemAnnotationHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `writes_item_annotation_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemAnnotationWrittenEntriesItem: Codable, Sendable, Hashable
  {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesWritesItemAnnotationWrittenEntriesItem"
      )
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `writes_item_annotation_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemAnnotationWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesWritesItemAnnotationWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"], in: "ProtocolData.SessionCacheCasesWritesItemAnnotationWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `writes_item_annotation` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemAnnotation: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesWritesItemAnnotationHeldItem]
    public let written: SessionCacheCasesWritesItemAnnotationWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesWritesItemAnnotation")
      self.name = try c.value("name")
      try c.fixed("query", "annotation")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("annotation", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `writes_item_entity_types_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemEntityTypesHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesWritesItemEntityTypesHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `writes_item_entity_types_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem: Codable, Sendable,
    Hashable
  {
    public let key: String
    public let value: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"],
        in: "ProtocolData.SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `writes_item_entity_types_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemEntityTypesWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"], in: "ProtocolData.SessionCacheCasesWritesItemEntityTypesWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `writes_item_entity_types` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemEntityTypes: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesWritesItemEntityTypesHeldItem]
    public let written: SessionCacheCasesWritesItemEntityTypesWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesWritesItemEntityTypes")
      self.name = try c.value("name")
      try c.fixed("query", "entityTypes")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("entityTypes", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `writes_item_tag_schemas_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemTagSchemasHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesWritesItemTagSchemasHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `writes_item_tag_schemas_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem: Codable, Sendable, Hashable
  {
    public let key: String
    public let value: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem"
      )
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `writes_item_tag_schemas_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemTagSchemasWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"], in: "ProtocolData.SessionCacheCasesWritesItemTagSchemasWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `writes_item_tag_schemas` of the model `session_cache_cases`.
  public struct SessionCacheCasesWritesItemTagSchemas: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesWritesItemTagSchemasHeldItem]
    public let written: SessionCacheCasesWritesItemTagSchemasWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesWritesItemTagSchemas")
      self.name = try c.value("name")
      try c.fixed("query", "tagSchemas")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("tagSchemas", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `writes_item` of the model `session_cache_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum SessionCacheCasesWritesItem: Codable, Sendable, Hashable {
    case resource(SessionCacheCasesWritesItemResource)
    case annotations(SessionCacheCasesWritesItemAnnotations)
    case annotation(SessionCacheCasesWritesItemAnnotation)
    case entityTypes(SessionCacheCasesWritesItemEntityTypes)
    case tagSchemas(SessionCacheCasesWritesItemTagSchemas)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("resource")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("annotations")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("annotation")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("entityTypes")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("tagSchemas")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.SessionCacheCasesWritesItem", members: Self.members,
        variants: [
          (
            "resource",
            { decoder in try Self.resource(SessionCacheCasesWritesItemResource(from: decoder)) }
          ),
          (
            "annotations",
            { decoder in try Self.annotations(SessionCacheCasesWritesItemAnnotations(from: decoder))
            }
          ),
          (
            "annotation",
            { decoder in try Self.annotation(SessionCacheCasesWritesItemAnnotation(from: decoder)) }
          ),
          (
            "entityTypes",
            { decoder in try Self.entityTypes(SessionCacheCasesWritesItemEntityTypes(from: decoder))
            }
          ),
          (
            "tagSchemas",
            { decoder in try Self.tagSchemas(SessionCacheCasesWritesItemTagSchemas(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resource(let value): try value.encode(to: encoder)
      case .annotations(let value): try value.encode(to: encoder)
      case .annotation(let value): try value.encode(to: encoder)
      case .entityTypes(let value): try value.encode(to: encoder)
      case .tagSchemas(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `refused_writes_item_resource_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemResourceHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesRefusedWritesItemResourceHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_resource_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem: Codable, Sendable,
    Hashable
  {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_resource_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemResourceWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"], in: "ProtocolData.SessionCacheCasesRefusedWritesItemResourceWritten"
      )
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `refused_writes_item_resource` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemResource: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesRefusedWritesItemResourceHeldItem]
    public let written: SessionCacheCasesRefusedWritesItemResourceWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemResource")
      self.name = try c.value("name")
      try c.fixed("query", "resource")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("resource", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `refused_writes_item_annotations_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotationsHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotationsHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_annotations_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem: Codable, Sendable,
    Hashable
  {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_annotations_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotationsWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotationsWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `refused_writes_item_annotations` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotations: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesRefusedWritesItemAnnotationsHeldItem]
    public let written: SessionCacheCasesRefusedWritesItemAnnotationsWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotations")
      self.name = try c.value("name")
      try c.fixed("query", "annotations")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("annotations", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `refused_writes_item_annotation_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotationHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotationHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_annotation_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem: Codable, Sendable,
    Hashable
  {
    public let key: String
    public let value: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_annotation_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotationWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotationWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `refused_writes_item_annotation` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemAnnotation: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesRefusedWritesItemAnnotationHeldItem]
    public let written: SessionCacheCasesRefusedWritesItemAnnotationWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemAnnotation")
      self.name = try c.value("name")
      try c.fixed("query", "annotation")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("annotation", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `refused_writes_item_entity_types_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemEntityTypesHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesRefusedWritesItemEntityTypesHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_entity_types_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem: Codable, Sendable,
    Hashable
  {
    public let key: String
    public let value: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_entity_types_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemEntityTypesWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemEntityTypesWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `refused_writes_item_entity_types` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemEntityTypes: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesRefusedWritesItemEntityTypesHeldItem]
    public let written: SessionCacheCasesRefusedWritesItemEntityTypesWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemEntityTypes")
      self.name = try c.value("name")
      try c.fixed("query", "entityTypes")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("entityTypes", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `refused_writes_item_tag_schemas_held_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemTagSchemasHeldItem: Codable, Sendable, Hashable {
    public let key: String
    public let value: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"], in: "ProtocolData.SessionCacheCasesRefusedWritesItemTagSchemasHeldItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_tag_schemas_written_entries_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem: Codable, Sendable,
    Hashable
  {
    public let key: String
    public let value: [JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["key", "value"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem")
      self.key = try c.value("key")
      self.value = try c.value("value")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.value, as: "value")
    }
  }
  /// `refused_writes_item_tag_schemas_written` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemTagSchemasWritten: Codable, Sendable, Hashable {
    public let version: Int
    public let entries: [SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["version", "entries"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemTagSchemasWritten")
      self.version = try c.value("version")
      self.entries = try c.value("entries")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.version, as: "version")
      try c.encode(self.entries, as: "entries")
    }
  }
  /// `refused_writes_item_tag_schemas` of the model `session_cache_cases`.
  public struct SessionCacheCasesRefusedWritesItemTagSchemas: Codable, Sendable, Hashable {
    public let name: String
    public let held: [SessionCacheCasesRefusedWritesItemTagSchemasHeldItem]
    public let written: SessionCacheCasesRefusedWritesItemTagSchemasWritten
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "query", "held", "written"],
        in: "ProtocolData.SessionCacheCasesRefusedWritesItemTagSchemas")
      self.name = try c.value("name")
      try c.fixed("query", "tagSchemas")
      self.held = try c.value("held")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode("tagSchemas", as: "query")
      try c.encode(self.held, as: "held")
      try c.encode(self.written, as: "written")
    }
  }
  /// `refused_writes_item` of the model `session_cache_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum SessionCacheCasesRefusedWritesItem: Codable, Sendable, Hashable {
    case resource(SessionCacheCasesRefusedWritesItemResource)
    case annotations(SessionCacheCasesRefusedWritesItemAnnotations)
    case annotation(SessionCacheCasesRefusedWritesItemAnnotation)
    case entityTypes(SessionCacheCasesRefusedWritesItemEntityTypes)
    case tagSchemas(SessionCacheCasesRefusedWritesItemTagSchemas)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("resource")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("annotations")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("annotation")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("entityTypes")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["name", "query", "held", "written"],
          allowed: ["name", "query", "held", "written"],
          fixed: [.init(property: "query", values: [.text("tagSchemas")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.SessionCacheCasesRefusedWritesItem",
        members: Self.members,
        variants: [
          (
            "resource",
            { decoder in
              try Self.resource(SessionCacheCasesRefusedWritesItemResource(from: decoder))
            }
          ),
          (
            "annotations",
            { decoder in
              try Self.annotations(SessionCacheCasesRefusedWritesItemAnnotations(from: decoder))
            }
          ),
          (
            "annotation",
            { decoder in
              try Self.annotation(SessionCacheCasesRefusedWritesItemAnnotation(from: decoder))
            }
          ),
          (
            "entityTypes",
            { decoder in
              try Self.entityTypes(SessionCacheCasesRefusedWritesItemEntityTypes(from: decoder))
            }
          ),
          (
            "tagSchemas",
            { decoder in
              try Self.tagSchemas(SessionCacheCasesRefusedWritesItemTagSchemas(from: decoder))
            }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resource(let value): try value.encode(to: encoder)
      case .annotations(let value): try value.encode(to: encoder)
      case .annotation(let value): try value.encode(to: encoder)
      case .entityTypes(let value): try value.encode(to: encoder)
      case .tagSchemas(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `places_item` of the model `session_cache_cases`.
  public struct SessionCacheCasesPlacesItem: Codable, Sendable, Hashable {
    public let name: String
    public let stored: JSONValue?
    public let storedText: String?
    public let kept: [String: String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "stored", "storedText", "kept"], in: "ProtocolData.SessionCacheCasesPlacesItem")
      self.name = try c.value("name")
      self.stored = try c.ifPresent("stored")
      self.storedText = try c.ifPresent("storedText")
      self.kept = try c.value("kept")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encodeIfPresent(self.stored, as: "stored")
      try c.encodeIfPresent(self.storedText, as: "storedText")
      try c.encode(self.kept, as: "kept")
    }
  }
  /// The table, as its schema's model `session_cache_cases` states it.
  public struct SessionCacheCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [SessionCacheCasesCasesItem]
    public let writes: [SessionCacheCasesWritesItem]
    public let refusedWrites: [SessionCacheCasesRefusedWritesItem]
    public let places: [SessionCacheCasesPlacesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cases", "writes", "refusedWrites", "places"],
        in: "ProtocolData.SessionCacheCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
      self.writes = try c.value("writes")
      self.refusedWrites = try c.value("refusedWrites")
      self.places = try c.value("places")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.writes, as: "writes")
      try c.encode(self.refusedWrites, as: "refusedWrites")
      try c.encode(self.places, as: "places")
    }
  }
  /// `claims` of the model `session_cases`.
  public struct SessionCasesClaims: Codable, Sendable, Hashable {
    public let iat: Int?
    public let exp: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["iat", "exp"], in: "ProtocolData.SessionCasesClaims")
      self.iat = try c.ifPresent("iat")
      self.exp = try c.ifPresent("exp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.iat, as: "iat")
      try c.encodeIfPresent(self.exp, as: "exp")
    }
  }
  /// `refresh_schedule_item` of the model `session_cases`.
  public struct SessionCasesRefreshScheduleItem: Codable, Sendable, Hashable {
    public let why: String
    public let claims: SessionCasesClaims?
    public let token: String?
    public let now: Int
    public let delay: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "claims", "token", "now", "delay"],
        in: "ProtocolData.SessionCasesRefreshScheduleItem")
      self.why = try c.value("why")
      self.claims = try c.ifPresent("claims")
      self.token = try c.ifPresent("token")
      self.now = try c.value("now")
      self.delay = try c.value("delay")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encodeIfPresent(self.claims, as: "claims")
      try c.encodeIfPresent(self.token, as: "token")
      try c.encode(self.now, as: "now")
      try c.encode(self.delay, as: "delay")
    }
  }
  /// `token_expiry_item` of the model `session_cases`.
  public struct SessionCasesTokenExpiryItem: Codable, Sendable, Hashable {
    public let why: String
    public let token: String
    public let exp: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "token", "exp"], in: "ProtocolData.SessionCasesTokenExpiryItem")
      self.why = try c.value("why")
      self.token = try c.value("token")
      self.exp = try c.value("exp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.token, as: "token")
      try c.encode(self.exp, as: "exp")
    }
  }
  /// `stored` of the model `session_cases`.
  public enum SessionCasesStored: String, Codable, Sendable, CaseIterable {
    case unexpired = "unexpired"
    case expired = "expired"
    case none = "none"
  }
  /// `gateway_item` of the model `session_cases`.
  public enum SessionCasesGatewayItem: String, Codable, Sendable, CaseIterable {
    case accepts = "accepts"
    case refuses = "refuses"
    case unreachable = "unreachable"
  }
  /// `issuer_item` of the model `session_cases`.
  public enum SessionCasesIssuerItem: String, Codable, Sendable, CaseIterable {
    case renews = "renews"
    case refuses = "refuses"
    case unreachable = "unreachable"
  }
  /// `ends` of the model `session_cases`.
  public enum SessionCasesEnds: String, Codable, Sendable, CaseIterable {
    case signedIn = "signed-in"
    case signedOut = "signed-out"
    case unconfirmed = "unconfirmed"
  }
  /// `session_end_reason` of the model `session_cases`.
  public enum SessionCasesSessionEndReason: String, Codable, Sendable, CaseIterable {
    case expired = "expired"
    case refused = "refused"
  }
  /// `then_` of the model `session_cases`.
  public struct SessionCasesThen: Codable, Sendable, Hashable {
    public let asks: Int
    public let renewals: Int
    public let ends: SessionCasesEnds
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["asks", "renewals", "ends"], in: "ProtocolData.SessionCasesThen")
      self.asks = try c.value("asks")
      self.renewals = try c.value("renewals")
      self.ends = try c.value("ends")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asks, as: "asks")
      try c.encode(self.renewals, as: "renewals")
      try c.encode(self.ends, as: "ends")
    }
  }
  /// `startup_item` of the model `session_cases`.
  public struct SessionCasesStartupItem: Codable, Sendable, Hashable {
    public let why: String
    public let stored: SessionCasesStored
    public let gateway: [SessionCasesGatewayItem]
    public let issuer: [SessionCasesIssuerItem]
    public let asks: Int
    public let renewals: Int
    public let ends: SessionCasesEnds
    public let told: SessionCasesSessionEndReason?
    public let error: String?
    public let kept: Bool
    public let then: SessionCasesThen?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "stored", "gateway", "issuer", "asks", "renewals", "ends", "told", "error", "kept",
          "then",
        ], in: "ProtocolData.SessionCasesStartupItem")
      self.why = try c.value("why")
      self.stored = try c.value("stored")
      self.gateway = try c.value("gateway")
      self.issuer = try c.value("issuer")
      self.asks = try c.value("asks")
      self.renewals = try c.value("renewals")
      self.ends = try c.value("ends")
      self.told = try c.value("told")
      self.error = try c.value("error")
      self.kept = try c.value("kept")
      self.then = try c.ifPresent("then")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.stored, as: "stored")
      try c.encode(self.gateway, as: "gateway")
      try c.encode(self.issuer, as: "issuer")
      try c.encode(self.asks, as: "asks")
      try c.encode(self.renewals, as: "renewals")
      try c.encode(self.ends, as: "ends")
      try c.encode(self.told, as: "told")
      try c.encode(self.error, as: "error")
      try c.encode(self.kept, as: "kept")
      try c.encodeIfPresent(self.then, as: "then")
    }
  }
  /// `refused` of the model `session_cases`.
  public enum SessionCasesRefused: String, Codable, Sendable, CaseIterable {
    case held = "held"
    case replaced = "replaced"
  }
  /// `item_then` of the model `session_cases`.
  public struct SessionCasesItemThen: Codable, Sendable, Hashable {
    public let asks: Int
    public let renewals: Int
    public let ends: SessionCasesEnds
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["asks", "renewals", "ends"], in: "ProtocolData.SessionCasesItemThen")
      self.asks = try c.value("asks")
      self.renewals = try c.value("renewals")
      self.ends = try c.value("ends")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asks, as: "asks")
      try c.encode(self.renewals, as: "renewals")
      try c.encode(self.ends, as: "ends")
    }
  }
  /// `refusal_item` of the model `session_cases`.
  public struct SessionCasesRefusalItem: Codable, Sendable, Hashable {
    public let why: String
    public let refused: SessionCasesRefused
    public let issuer: [SessionCasesIssuerItem]
    public let gateway: [SessionCasesGatewayItem]
    public let asks: Int
    public let renewals: Int
    public let given: Bool
    public let ends: SessionCasesEnds
    public let told: SessionCasesSessionEndReason?
    public let error: String?
    public let kept: Bool
    public let then: SessionCasesItemThen?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "refused", "issuer", "gateway", "asks", "renewals", "given", "ends", "told",
          "error", "kept", "then",
        ], in: "ProtocolData.SessionCasesRefusalItem")
      self.why = try c.value("why")
      self.refused = try c.value("refused")
      self.issuer = try c.value("issuer")
      self.gateway = try c.value("gateway")
      self.asks = try c.value("asks")
      self.renewals = try c.value("renewals")
      self.given = try c.value("given")
      self.ends = try c.value("ends")
      self.told = try c.value("told")
      self.error = try c.value("error")
      self.kept = try c.value("kept")
      self.then = try c.ifPresent("then")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.refused, as: "refused")
      try c.encode(self.issuer, as: "issuer")
      try c.encode(self.gateway, as: "gateway")
      try c.encode(self.asks, as: "asks")
      try c.encode(self.renewals, as: "renewals")
      try c.encode(self.given, as: "given")
      try c.encode(self.ends, as: "ends")
      try c.encode(self.told, as: "told")
      try c.encode(self.error, as: "error")
      try c.encode(self.kept, as: "kept")
      try c.encodeIfPresent(self.then, as: "then")
    }
  }
  /// The table, as its schema's model `session_cases` states it.
  public struct SessionCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let told: JSONValue
    public let refreshSchedule: [SessionCasesRefreshScheduleItem]
    public let tokenExpiry: [SessionCasesTokenExpiryItem]
    public let startup: [SessionCasesStartupItem]
    public let refusal: [SessionCasesRefusalItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "told", "refreshSchedule", "tokenExpiry", "startup", "refusal"],
        in: "ProtocolData.SessionCasesTable")
      self.comment = try c.value("$comment")
      self.told = try c.value("told")
      self.refreshSchedule = try c.value("refreshSchedule")
      self.tokenExpiry = try c.value("tokenExpiry")
      self.startup = try c.value("startup")
      self.refusal = try c.value("refusal")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.told, as: "told")
      try c.encode(self.refreshSchedule, as: "refreshSchedule")
      try c.encode(self.tokenExpiry, as: "tokenExpiry")
      try c.encode(self.startup, as: "startup")
      try c.encode(self.refusal, as: "refusal")
    }
  }
  /// `jwk` of the model `session_client_assertion_cases`.
  public struct SessionClientAssertionCasesJwk: Codable, Sendable, Hashable {
    public let kty: String
    public let n: String
    public let e: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kty", "n", "e"], in: "ProtocolData.SessionClientAssertionCasesJwk")
      self.kty = try c.value("kty")
      self.n = try c.value("n")
      self.e = try c.value("e")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.kty, as: "kty")
      try c.encode(self.n, as: "n")
      try c.encode(self.e, as: "e")
    }
  }
  /// `thumbprints_item` of the model `session_client_assertion_cases`.
  public struct SessionClientAssertionCasesThumbprintsItem: Codable, Sendable, Hashable {
    public let why: String
    public let jwk: SessionClientAssertionCasesJwk
    public let thumbprint: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "jwk", "thumbprint"], in: "ProtocolData.SessionClientAssertionCasesThumbprintsItem")
      self.why = try c.value("why")
      self.jwk = try c.value("jwk")
      self.thumbprint = try c.value("thumbprint")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.jwk, as: "jwk")
      try c.encode(self.thumbprint, as: "thumbprint")
    }
  }
  /// `header` of the model `session_client_assertion_cases`.
  public struct SessionClientAssertionCasesHeader: Codable, Sendable, Hashable {
    public let alg: String
    public let kid: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["alg", "kid"], in: "ProtocolData.SessionClientAssertionCasesHeader")
      self.alg = try c.value("alg")
      self.kid = try c.value("kid")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.alg, as: "alg")
      try c.encode(self.kid, as: "kid")
    }
  }
  /// `claims` of the model `session_client_assertion_cases`.
  public struct SessionClientAssertionCasesClaims: Codable, Sendable, Hashable {
    public let iss: String
    public let sub: String
    public let aud: String
    public let jti: String
    public let iat: Int
    public let exp: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["iss", "sub", "aud", "jti", "iat", "exp"],
        in: "ProtocolData.SessionClientAssertionCasesClaims")
      self.iss = try c.value("iss")
      self.sub = try c.value("sub")
      self.aud = try c.value("aud")
      self.jti = try c.value("jti")
      self.iat = try c.value("iat")
      self.exp = try c.value("exp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.iss, as: "iss")
      try c.encode(self.sub, as: "sub")
      try c.encode(self.aud, as: "aud")
      try c.encode(self.jti, as: "jti")
      try c.encode(self.iat, as: "iat")
      try c.encode(self.exp, as: "exp")
    }
  }
  /// `cases_item` of the model `session_client_assertion_cases`.
  public struct SessionClientAssertionCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let jwk: SessionClientAssertionCasesJwk
    public let clientId: String
    public let tokenEndpoint: String
    public let issuedAt: Int
    public let jti: String
    public let header: SessionClientAssertionCasesHeader
    public let claims: SessionClientAssertionCasesClaims
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "jwk", "clientId", "tokenEndpoint", "issuedAt", "jti", "header", "claims"],
        in: "ProtocolData.SessionClientAssertionCasesCasesItem")
      self.why = try c.value("why")
      self.jwk = try c.value("jwk")
      self.clientId = try c.value("clientId")
      self.tokenEndpoint = try c.value("tokenEndpoint")
      self.issuedAt = try c.value("issuedAt")
      self.jti = try c.value("jti")
      self.header = try c.value("header")
      self.claims = try c.value("claims")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.jwk, as: "jwk")
      try c.encode(self.clientId, as: "clientId")
      try c.encode(self.tokenEndpoint, as: "tokenEndpoint")
      try c.encode(self.issuedAt, as: "issuedAt")
      try c.encode(self.jti, as: "jti")
      try c.encode(self.header, as: "header")
      try c.encode(self.claims, as: "claims")
    }
  }
  /// The table, as its schema's model `session_client_assertion_cases` states it.
  public struct SessionClientAssertionCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let form: [String]
    public let assertionType: String
    public let lifetimeSeconds: Int
    public let thumbprints: [SessionClientAssertionCasesThumbprintsItem]
    public let cases: [SessionClientAssertionCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "form", "grantType", "assertionType", "lifetimeSeconds", "thumbprints",
          "cases",
        ], in: "ProtocolData.SessionClientAssertionCasesTable")
      self.comment = try c.value("$comment")
      self.form = try c.value("form")
      try c.fixed("grantType", "client_credentials")
      self.assertionType = try c.value("assertionType")
      self.lifetimeSeconds = try c.value("lifetimeSeconds")
      self.thumbprints = try c.value("thumbprints")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.form, as: "form")
      try c.encode("client_credentials", as: "grantType")
      try c.encode(self.assertionType, as: "assertionType")
      try c.encode(self.lifetimeSeconds, as: "lifetimeSeconds")
      try c.encode(self.thumbprints, as: "thumbprints")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `session_gateway_url_cases`.
  public struct SessionGatewayUrlCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let endpoint: JSONValue
    public let origin: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "endpoint", "origin"], in: "ProtocolData.SessionGatewayUrlCasesCasesItem")
      self.why = try c.value("why")
      self.endpoint = try c.value("endpoint")
      self.origin = try c.value("origin")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.endpoint, as: "endpoint")
      try c.encode(self.origin, as: "origin")
    }
  }
  /// The table, as its schema's model `session_gateway_url_cases` states it.
  public struct SessionGatewayUrlCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [SessionGatewayUrlCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.SessionGatewayUrlCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `kb` of the model `session_open_resource_cases`.
  public enum SessionOpenResourceCasesKb: String, Codable, Sendable, CaseIterable {
    case itself = "itself"
    case unanswered = "unanswered"
  }
  /// `resources_value` of the model `session_open_resource_cases`.
  public enum SessionOpenResourceCasesResourcesValue: String, Codable, Sendable, CaseIterable {
    case ready = "ready"
    case gone = "gone"
    case unanswered = "unanswered"
  }
  /// `cases_item` of the model `session_open_resource_cases`.
  public struct SessionOpenResourceCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let kb: SessionOpenResourceCasesKb
    public let `open`: [String]
    public let resources: [String: SessionOpenResourceCasesResourcesValue]
    public let asked: [String]
    public let stillOpen: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "kb", "open", "resources", "asked", "stillOpen"],
        in: "ProtocolData.SessionOpenResourceCasesCasesItem")
      self.why = try c.value("why")
      self.kb = try c.value("kb")
      self.`open` = try c.value("open")
      self.resources = try c.value("resources")
      self.asked = try c.value("asked")
      self.stillOpen = try c.value("stillOpen")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.kb, as: "kb")
      try c.encode(self.`open`, as: "open")
      try c.encode(self.resources, as: "resources")
      try c.encode(self.asked, as: "asked")
      try c.encode(self.stillOpen, as: "stillOpen")
    }
  }
  /// The table, as its schema's model `session_open_resource_cases` states it.
  public struct SessionOpenResourceCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [SessionOpenResourceCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.SessionOpenResourceCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `people_value` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesPeopleValue: Codable, Sendable, Hashable {
    public let did: String
    public let personKey: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["did", "personKey"], in: "ProtocolData.SessionPersistedCasesPeopleValue")
      self.did = try c.value("did")
      self.personKey = try c.value("personKey")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.did, as: "did")
      try c.encode(self.personKey, as: "personKey")
    }
  }
  /// `keys_item` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesKeysItem: Codable, Sendable, Hashable {
    public let why: String
    public let kbId: String
    public let did: String
    public let personKey: String
    public let lastEventIdKey: String
    public let cacheKeys: [String: String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "kbId", "did", "personKey", "lastEventIdKey", "cacheKeys"],
        in: "ProtocolData.SessionPersistedCasesKeysItem")
      self.why = try c.value("why")
      self.kbId = try c.value("kbId")
      self.did = try c.value("did")
      self.personKey = try c.value("personKey")
      self.lastEventIdKey = try c.value("lastEventIdKey")
      self.cacheKeys = try c.value("cacheKeys")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.kbId, as: "kbId")
      try c.encode(self.did, as: "did")
      try c.encode(self.personKey, as: "personKey")
      try c.encode(self.lastEventIdKey, as: "lastEventIdKey")
      try c.encode(self.cacheKeys, as: "cacheKeys")
    }
  }
  /// `by` of the model `session_persisted_cases`.
  public enum SessionPersistedCasesBy: String, Codable, Sendable, CaseIterable {
    case signOut = "signOut"
    case removal = "removal"
    case signIn = "signIn"
    case expiry = "expiry"
    case refusal = "refusal"
  }
  /// `stored` of the model `session_persisted_cases`.
  public enum SessionPersistedCasesStored: String, Codable, Sendable, CaseIterable {
    case expired = "expired"
    case unexpired = "unexpired"
  }
  /// `signed_in` of the model `session_persisted_cases`.
  public enum SessionPersistedCasesSignedIn: String, Codable, Sendable, CaseIterable {
    case named = "named"
    case unnamed = "unnamed"
    case none = "none"
  }
  /// `removes` of the model `session_persisted_cases`.
  public enum SessionPersistedCasesRemoves: String, Codable, Sendable, CaseIterable {
    case person = "person"
    case nothing = "nothing"
  }
  /// `forget_item` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesForgetItem: Codable, Sendable, Hashable {
    public let why: String
    public let by: SessionPersistedCasesBy
    public let stored: SessionPersistedCasesStored?
    public let signedIn: SessionPersistedCasesSignedIn
    public let `open`: Bool
    public let removes: SessionPersistedCasesRemoves
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "by", "stored", "signedIn", "open", "removes"],
        in: "ProtocolData.SessionPersistedCasesForgetItem")
      self.why = try c.value("why")
      self.by = try c.value("by")
      self.stored = try c.ifPresent("stored")
      self.signedIn = try c.value("signedIn")
      self.`open` = try c.value("open")
      self.removes = try c.value("removes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.by, as: "by")
      try c.encodeIfPresent(self.stored, as: "stored")
      try c.encode(self.signedIn, as: "signedIn")
      try c.encode(self.`open`, as: "open")
      try c.encode(self.removes, as: "removes")
    }
  }
  /// `gateway` of the model `session_persisted_cases`.
  public enum SessionPersistedCasesGateway: String, Codable, Sendable, CaseIterable {
    case names = "names"
    case unreachable = "unreachable"
  }
  /// `first` of the model `session_persisted_cases`.
  public enum SessionPersistedCasesFirst: String, Codable, Sendable, CaseIterable {
    case kept = "kept"
    case fresh = "fresh"
  }
  /// `startup_item` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesStartupItem: Codable, Sendable, Hashable {
    public let why: String
    public let signedIn: SessionPersistedCasesSignedIn
    public let gateway: SessionPersistedCasesGateway
    public let first: SessionPersistedCasesFirst
    public let then: SessionPersistedCasesFirst
    public let recorded: String?
    public let place: String?
    public let untouched: Bool?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "signedIn", "gateway", "first", "then", "recorded", "place", "untouched"],
        in: "ProtocolData.SessionPersistedCasesStartupItem")
      self.why = try c.value("why")
      self.signedIn = try c.value("signedIn")
      self.gateway = try c.value("gateway")
      self.first = try c.value("first")
      self.then = try c.value("then")
      self.recorded = try c.value("recorded")
      self.place = try c.value("place")
      self.untouched = try c.ifPresent("untouched")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.signedIn, as: "signedIn")
      try c.encode(self.gateway, as: "gateway")
      try c.encode(self.first, as: "first")
      try c.encode(self.then, as: "then")
      try c.encode(self.recorded, as: "recorded")
      try c.encode(self.place, as: "place")
      try c.encodeIfPresent(self.untouched, as: "untouched")
    }
  }
  /// `item_stored` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesItemStored: Codable, Sendable, Hashable {
    public let personKey: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["personKey"], in: "ProtocolData.SessionPersistedCasesItemStored")
      self.personKey = try c.value("personKey")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.personKey, as: "personKey")
    }
  }
  /// `cross_tab_item` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesCrossTabItem: Codable, Sendable, Hashable {
    public let why: String
    public let stored: SessionPersistedCasesItemStored?
    public let saved: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "stored", "saved"], in: "ProtocolData.SessionPersistedCasesCrossTabItem")
      self.why = try c.value("why")
      self.stored = try c.value("stored")
      self.saved = try c.value("saved")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.stored, as: "stored")
      try c.encode(self.saved, as: "saved")
    }
  }
  /// `in_process_item_stored` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesInProcessItemStored: Codable, Sendable, Hashable {
    public let personKey: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["personKey"], in: "ProtocolData.SessionPersistedCasesInProcessItemStored")
      self.personKey = try c.value("personKey")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.personKey, as: "personKey")
    }
  }
  /// `in_process_item` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesInProcessItem: Codable, Sendable, Hashable {
    public let why: String
    public let stored: SessionPersistedCasesInProcessItemStored?
    public let saved: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "stored", "saved"], in: "ProtocolData.SessionPersistedCasesInProcessItem")
      self.why = try c.value("why")
      self.stored = try c.value("stored")
      self.saved = try c.value("saved")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.stored, as: "stored")
      try c.encode(self.saved, as: "saved")
    }
  }
  /// `resume_from_item` of the model `session_persisted_cases`.
  public struct SessionPersistedCasesResumeFromItem: Codable, Sendable, Hashable {
    public let why: String
    public let frames: [String]
    public let resumes: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "frames", "resumes"], in: "ProtocolData.SessionPersistedCasesResumeFromItem")
      self.why = try c.value("why")
      self.frames = try c.value("frames")
      self.resumes = try c.value("resumes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.frames, as: "frames")
      try c.encode(self.resumes, as: "resumes")
    }
  }
  /// The table, as its schema's model `session_persisted_cases` states it.
  public struct SessionPersistedCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let people: [String: SessionPersistedCasesPeopleValue]
    public let keys: [SessionPersistedCasesKeysItem]
    public let forgetStorage: [String: String]
    public let forget: [SessionPersistedCasesForgetItem]
    public let whoAmI: JSONValue
    public let startupStorage: [String: String]
    public let startup: [SessionPersistedCasesStartupItem]
    public let crossTab: [SessionPersistedCasesCrossTabItem]
    public let inProcess: [SessionPersistedCasesInProcessItem]
    public let resumeFrom: [SessionPersistedCasesResumeFromItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "people", "keys", "forgetStorage", "forget", "whoAmI", "startupStorage",
          "startup", "crossTab", "inProcess", "resumeFrom",
        ], in: "ProtocolData.SessionPersistedCasesTable")
      self.comment = try c.value("$comment")
      self.people = try c.value("people")
      self.keys = try c.value("keys")
      self.forgetStorage = try c.value("forgetStorage")
      self.forget = try c.value("forget")
      self.whoAmI = try c.value("whoAmI")
      self.startupStorage = try c.value("startupStorage")
      self.startup = try c.value("startup")
      self.crossTab = try c.value("crossTab")
      self.inProcess = try c.value("inProcess")
      self.resumeFrom = try c.value("resumeFrom")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.people, as: "people")
      try c.encode(self.keys, as: "keys")
      try c.encode(self.forgetStorage, as: "forgetStorage")
      try c.encode(self.forget, as: "forget")
      try c.encode(self.whoAmI, as: "whoAmI")
      try c.encode(self.startupStorage, as: "startupStorage")
      try c.encode(self.startup, as: "startup")
      try c.encode(self.crossTab, as: "crossTab")
      try c.encode(self.inProcess, as: "inProcess")
      try c.encode(self.resumeFrom, as: "resumeFrom")
    }
  }
  /// `cases_item` of the model `session_registry_cases`.
  public struct SessionRegistryCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let one: JSONValue
    public let other: JSONValue
    public let samePlace: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "one", "other", "samePlace"], in: "ProtocolData.SessionRegistryCasesCasesItem")
      self.why = try c.value("why")
      self.one = try c.value("one")
      self.other = try c.value("other")
      self.samePlace = try c.value("samePlace")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.one, as: "one")
      try c.encode(self.other, as: "other")
      try c.encode(self.samePlace, as: "samePlace")
    }
  }
  /// `open_resource_order_item` of the model `session_registry_cases`.
  public struct SessionRegistryCasesOpenResourceOrderItem: Codable, Sendable, Hashable {
    public let why: String
    public let `open`: [JSONValue]
    public let shown: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "open", "shown"], in: "ProtocolData.SessionRegistryCasesOpenResourceOrderItem")
      self.why = try c.value("why")
      self.`open` = try c.value("open")
      self.shown = try c.value("shown")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.`open`, as: "open")
      try c.encode(self.shown, as: "shown")
    }
  }
  /// `activations_item` of the model `session_registry_cases`.
  public struct SessionRegistryCasesActivationsItem: Codable, Sendable, Hashable {
    public let why: String
    public let registered: [String]
    public let active: String?
    public let activates: String
    public let refused: Bool
    public let activeAfter: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "registered", "active", "activates", "refused", "activeAfter"],
        in: "ProtocolData.SessionRegistryCasesActivationsItem")
      self.why = try c.value("why")
      self.registered = try c.value("registered")
      self.active = try c.value("active")
      self.activates = try c.value("activates")
      self.refused = try c.value("refused")
      self.activeAfter = try c.value("activeAfter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.registered, as: "registered")
      try c.encode(self.active, as: "active")
      try c.encode(self.activates, as: "activates")
      try c.encode(self.refused, as: "refused")
      try c.encode(self.activeAfter, as: "activeAfter")
    }
  }
  /// `by` of the model `session_registry_cases`.
  public enum SessionRegistryCasesBy: String, Codable, Sendable, CaseIterable {
    case signOut = "signOut"
    case removal = "removal"
  }
  /// `forgets_item` of the model `session_registry_cases`.
  public struct SessionRegistryCasesForgetsItem: Codable, Sendable, Hashable {
    public let why: String
    public let by: SessionRegistryCasesBy
    public let registered: [String]
    public let stored: [String]
    public let active: String?
    public let forgets: String
    public let refused: Bool
    public let registeredAfter: [String]
    public let storedAfter: [String]
    public let activeAfter: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "by", "registered", "stored", "active", "forgets", "refused", "registeredAfter",
          "storedAfter", "activeAfter",
        ], in: "ProtocolData.SessionRegistryCasesForgetsItem")
      self.why = try c.value("why")
      self.by = try c.value("by")
      self.registered = try c.value("registered")
      self.stored = try c.value("stored")
      self.active = try c.value("active")
      self.forgets = try c.value("forgets")
      self.refused = try c.value("refused")
      self.registeredAfter = try c.value("registeredAfter")
      self.storedAfter = try c.value("storedAfter")
      self.activeAfter = try c.value("activeAfter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.by, as: "by")
      try c.encode(self.registered, as: "registered")
      try c.encode(self.stored, as: "stored")
      try c.encode(self.active, as: "active")
      try c.encode(self.forgets, as: "forgets")
      try c.encode(self.refused, as: "refused")
      try c.encode(self.registeredAfter, as: "registeredAfter")
      try c.encode(self.storedAfter, as: "storedAfter")
      try c.encode(self.activeAfter, as: "activeAfter")
    }
  }
  /// `written_elsewhere_item` of the model `session_registry_cases`.
  public struct SessionRegistryCasesWrittenElsewhereItem: Codable, Sendable, Hashable {
    public let why: String
    public let registered: [String]
    public let stored: [String]
    public let active: String?
    public let registeredThen: [String]
    public let storedThen: [String]
    public let activeThen: String?
    public let rewritten: [String]
    public let registeredAfter: [String]
    public let activeAfter: String?
    public let sessionAfter: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "registered", "stored", "active", "registeredThen", "storedThen", "activeThen",
          "rewritten", "registeredAfter", "activeAfter", "sessionAfter",
        ], in: "ProtocolData.SessionRegistryCasesWrittenElsewhereItem")
      self.why = try c.value("why")
      self.registered = try c.value("registered")
      self.stored = try c.value("stored")
      self.active = try c.value("active")
      self.registeredThen = try c.value("registeredThen")
      self.storedThen = try c.value("storedThen")
      self.activeThen = try c.value("activeThen")
      self.rewritten = try c.value("rewritten")
      self.registeredAfter = try c.value("registeredAfter")
      self.activeAfter = try c.value("activeAfter")
      self.sessionAfter = try c.value("sessionAfter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.registered, as: "registered")
      try c.encode(self.stored, as: "stored")
      try c.encode(self.active, as: "active")
      try c.encode(self.registeredThen, as: "registeredThen")
      try c.encode(self.storedThen, as: "storedThen")
      try c.encode(self.activeThen, as: "activeThen")
      try c.encode(self.rewritten, as: "rewritten")
      try c.encode(self.registeredAfter, as: "registeredAfter")
      try c.encode(self.activeAfter, as: "activeAfter")
      try c.encode(self.sessionAfter, as: "sessionAfter")
    }
  }
  /// `open_written_elsewhere_item` of the model `session_registry_cases`.
  public struct SessionRegistryCasesOpenWrittenElsewhereItem: Codable, Sendable, Hashable {
    public let why: String
    public let `open`: [JSONValue]
    public let written: String?
    public let shown: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "open", "written", "shown"],
        in: "ProtocolData.SessionRegistryCasesOpenWrittenElsewhereItem")
      self.why = try c.value("why")
      self.`open` = try c.value("open")
      self.written = try c.value("written")
      self.shown = try c.value("shown")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.`open`, as: "open")
      try c.encode(self.written, as: "written")
      try c.encode(self.shown, as: "shown")
    }
  }
  /// `viewed_written_elsewhere_item` of the model `session_registry_cases`.
  public struct SessionRegistryCasesViewedWrittenElsewhereItem: Codable, Sendable, Hashable {
    public let why: String
    public let viewed: String?
    public let written: String?
    public let viewedAfter: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "viewed", "written", "viewedAfter"],
        in: "ProtocolData.SessionRegistryCasesViewedWrittenElsewhereItem")
      self.why = try c.value("why")
      self.viewed = try c.value("viewed")
      self.written = try c.value("written")
      self.viewedAfter = try c.value("viewedAfter")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.viewed, as: "viewed")
      try c.encode(self.written, as: "written")
      try c.encode(self.viewedAfter, as: "viewedAfter")
    }
  }
  /// The table, as its schema's model `session_registry_cases` states it.
  public struct SessionRegistryCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [SessionRegistryCasesCasesItem]
    public let openResourceOrder: [SessionRegistryCasesOpenResourceOrderItem]
    public let activations: [SessionRegistryCasesActivationsItem]
    public let forgets: [SessionRegistryCasesForgetsItem]
    public let writtenElsewhere: [SessionRegistryCasesWrittenElsewhereItem]
    public let openWrittenElsewhere: [SessionRegistryCasesOpenWrittenElsewhereItem]
    public let viewedWrittenElsewhere: [SessionRegistryCasesViewedWrittenElsewhereItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "cases", "openResourceOrder", "activations", "forgets", "writtenElsewhere",
          "openWrittenElsewhere", "viewedWrittenElsewhere",
        ], in: "ProtocolData.SessionRegistryCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
      self.openResourceOrder = try c.value("openResourceOrder")
      self.activations = try c.value("activations")
      self.forgets = try c.value("forgets")
      self.writtenElsewhere = try c.value("writtenElsewhere")
      self.openWrittenElsewhere = try c.value("openWrittenElsewhere")
      self.viewedWrittenElsewhere = try c.value("viewedWrittenElsewhere")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.openResourceOrder, as: "openResourceOrder")
      try c.encode(self.activations, as: "activations")
      try c.encode(self.forgets, as: "forgets")
      try c.encode(self.writtenElsewhere, as: "writtenElsewhere")
      try c.encode(self.openWrittenElsewhere, as: "openWrittenElsewhere")
      try c.encode(self.viewedWrittenElsewhere, as: "viewedWrittenElsewhere")
    }
  }
  /// `while_` of the model `session_registry_errors_cases`.
  public enum SessionRegistryErrorsCasesWhile: String, Codable, Sendable, CaseIterable {
    case opening = "opening"
    case active = "active"
  }
  /// `own` of the model `session_registry_errors_cases`.
  public struct SessionRegistryErrorsCasesOwn: Codable, Sendable, Hashable {
    public let own: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["own"], in: "ProtocolData.SessionRegistryErrorsCasesOwn")
      self.own = try c.value("own")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.own, as: "own")
    }
  }
  /// `transport` of the model `session_registry_errors_cases`.
  public struct SessionRegistryErrorsCasesTransport: Codable, Sendable, Hashable {
    public let transport: String
    public let message: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["transport", "message"], in: "ProtocolData.SessionRegistryErrorsCasesTransport")
      self.transport = try c.value("transport")
      self.message = try c.value("message")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.transport, as: "transport")
      try c.encode(self.message, as: "message")
    }
  }
  /// `said_item` of the model `session_registry_errors_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum SessionRegistryErrorsCasesSaidItem: Codable, Sendable, Hashable {
    case own(SessionRegistryErrorsCasesOwn)
    case transport(SessionRegistryErrorsCasesTransport)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .object, required: ["own"], allowed: ["own"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["transport", "message"], allowed: ["transport", "message"],
          fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.SessionRegistryErrorsCasesSaidItem",
        members: Self.members,
        variants: [
          ("own", { decoder in try Self.own(SessionRegistryErrorsCasesOwn(from: decoder)) }),
          (
            "transport",
            { decoder in try Self.transport(SessionRegistryErrorsCasesTransport(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .own(let value): try value.encode(to: encoder)
      case .transport(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `session_registry_errors_cases`.
  public struct SessionRegistryErrorsCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let `while`: SessionRegistryErrorsCasesWhile
    public let said: [SessionRegistryErrorsCasesSaidItem]
    public let registryErrors: [String]
    public let permissionDenied: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "while", "said", "registryErrors", "permissionDenied"],
        in: "ProtocolData.SessionRegistryErrorsCasesCasesItem")
      self.why = try c.value("why")
      self.`while` = try c.value("while")
      self.said = try c.value("said")
      self.registryErrors = try c.value("registryErrors")
      self.permissionDenied = try c.ifPresent("permissionDenied")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.`while`, as: "while")
      try c.encode(self.said, as: "said")
      try c.encode(self.registryErrors, as: "registryErrors")
      try c.encodeIfPresent(self.permissionDenied, as: "permissionDenied")
    }
  }
  /// `closing_item` of the model `session_registry_errors_cases`.
  public struct SessionRegistryErrorsCasesClosingItem: Codable, Sendable, Hashable {
    public let why: String
    public let owed: Bool
    public let registryErrors: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "owed", "registryErrors"], in: "ProtocolData.SessionRegistryErrorsCasesClosingItem")
      self.why = try c.value("why")
      self.owed = try c.value("owed")
      self.registryErrors = try c.value("registryErrors")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.owed, as: "owed")
      try c.encode(self.registryErrors, as: "registryErrors")
    }
  }
  /// The table, as its schema's model `session_registry_errors_cases` states it.
  public struct SessionRegistryErrorsCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [SessionRegistryErrorsCasesCasesItem]
    public let closing: [SessionRegistryErrorsCasesClosingItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cases", "closing"], in: "ProtocolData.SessionRegistryErrorsCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
      self.closing = try c.value("closing")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.closing, as: "closing")
    }
  }
  /// `keys_item` of the model `session_stored`.
  public struct SessionStoredKeysItem: Codable, Sendable, Hashable {
    public let member: String
    public let key: String
    public let docs: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["member", "key", "docs"], in: "ProtocolData.SessionStoredKeysItem")
      self.member = try c.value("member")
      self.key = try c.value("key")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.member, as: "member")
      try c.encode(self.key, as: "key")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// `session_key_prefix` of the model `session_stored`.
  public struct SessionStoredSessionKeyPrefix: Codable, Sendable, Hashable {
    public let prefix: String
    public let docs: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["prefix", "docs"], in: "ProtocolData.SessionStoredSessionKeyPrefix")
      self.prefix = try c.value("prefix")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.prefix, as: "prefix")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// `example` of the model `session_stored`.
  public struct SessionStoredExample: Codable, Sendable, Hashable {
    public let kbId: String
    public let did: String
    public let key: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kbId", "did", "key"], in: "ProtocolData.SessionStoredExample")
      self.kbId = try c.value("kbId")
      self.did = try c.value("did")
      self.key = try c.value("key")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.kbId, as: "kbId")
      try c.encode(self.did, as: "did")
      try c.encode(self.key, as: "key")
    }
  }
  /// `last_event_id_key_prefix` of the model `session_stored`.
  public struct SessionStoredLastEventIdKeyPrefix: Codable, Sendable, Hashable {
    public let prefix: String
    public let docs: String
    public let example: SessionStoredExample
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["prefix", "docs", "example"], in: "ProtocolData.SessionStoredLastEventIdKeyPrefix")
      self.prefix = try c.value("prefix")
      self.docs = try c.value("docs")
      self.example = try c.value("example")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.prefix, as: "prefix")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.example, as: "example")
    }
  }
  /// `cache_key_prefix_example` of the model `session_stored`.
  public struct SessionStoredCacheKeyPrefixExample: Codable, Sendable, Hashable {
    public let kbId: String
    public let did: String
    public let query: String
    public let key: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kbId", "did", "query", "key"], in: "ProtocolData.SessionStoredCacheKeyPrefixExample")
      self.kbId = try c.value("kbId")
      self.did = try c.value("did")
      self.query = try c.value("query")
      self.key = try c.value("key")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.kbId, as: "kbId")
      try c.encode(self.did, as: "did")
      try c.encode(self.query, as: "query")
      try c.encode(self.key, as: "key")
    }
  }
  /// `cache_key_prefix` of the model `session_stored`.
  public struct SessionStoredCacheKeyPrefix: Codable, Sendable, Hashable {
    public let prefix: String
    public let docs: String
    public let example: SessionStoredCacheKeyPrefixExample
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["prefix", "docs", "example"], in: "ProtocolData.SessionStoredCacheKeyPrefix")
      self.prefix = try c.value("prefix")
      self.docs = try c.value("docs")
      self.example = try c.value("example")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.prefix, as: "prefix")
      try c.encode(self.docs, as: "docs")
      try c.encode(self.example, as: "example")
    }
  }
  /// `whole_key` of the model `session_stored`.
  public struct SessionStoredWholeKey: Codable, Sendable, Hashable {
    public let key: String
    public let docs: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["key", "docs"], in: "ProtocolData.SessionStoredWholeKey")
      self.key = try c.value("key")
      self.docs = try c.value("docs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.key, as: "key")
      try c.encode(self.docs, as: "docs")
    }
  }
  /// The table, as its schema's model `session_stored` states it.
  public struct SessionStoredTable: Codable, Sendable, Hashable {
    public let comment: String
    public let keys: [SessionStoredKeysItem]
    public let sessionKeyPrefix: SessionStoredSessionKeyPrefix
    public let lastEventIdKeyPrefix: SessionStoredLastEventIdKeyPrefix
    public let cacheKeyPrefix: SessionStoredCacheKeyPrefix
    public let wholeKey: SessionStoredWholeKey
    public let storedSession: JSONValue
    public let pendingAuthorization: JSONValue
    public let openResource: JSONValue
    public let cacheDocument: JSONValue
    public let lastEventIds: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "keys", "sessionKeyPrefix", "lastEventIdKeyPrefix", "cacheKeyPrefix",
          "wholeKey", "storedSession", "pendingAuthorization", "openResource", "cacheDocument",
          "lastEventIds",
        ], in: "ProtocolData.SessionStoredTable")
      self.comment = try c.value("$comment")
      self.keys = try c.value("keys")
      self.sessionKeyPrefix = try c.value("sessionKeyPrefix")
      self.lastEventIdKeyPrefix = try c.value("lastEventIdKeyPrefix")
      self.cacheKeyPrefix = try c.value("cacheKeyPrefix")
      self.wholeKey = try c.value("wholeKey")
      self.storedSession = try c.value("storedSession")
      self.pendingAuthorization = try c.value("pendingAuthorization")
      self.openResource = try c.value("openResource")
      self.cacheDocument = try c.value("cacheDocument")
      self.lastEventIds = try c.value("lastEventIds")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.keys, as: "keys")
      try c.encode(self.sessionKeyPrefix, as: "sessionKeyPrefix")
      try c.encode(self.lastEventIdKeyPrefix, as: "lastEventIdKeyPrefix")
      try c.encode(self.cacheKeyPrefix, as: "cacheKeyPrefix")
      try c.encode(self.wholeKey, as: "wholeKey")
      try c.encode(self.storedSession, as: "storedSession")
      try c.encode(self.pendingAuthorization, as: "pendingAuthorization")
      try c.encode(self.openResource, as: "openResource")
      try c.encode(self.cacheDocument, as: "cacheDocument")
      try c.encode(self.lastEventIds, as: "lastEventIds")
    }
  }
  /// `system` of the model `sign_in_store_cases`.
  public enum SignInStoreCasesSystem: String, Codable, Sendable, CaseIterable {
    case macos = "macos"
    case windows = "windows"
    case other = "other"
  }
  /// `cases_item` of the model `sign_in_store_cases`.
  public struct SignInStoreCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let os: SignInStoreCasesSystem
    public let home: String?
    public let xdgStateHome: String?
    public let localAppData: String?
    public let dir: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "os", "home", "xdgStateHome", "localAppData", "dir"],
        in: "ProtocolData.SignInStoreCasesCasesItem")
      self.why = try c.value("why")
      self.os = try c.value("os")
      self.home = try c.value("home")
      self.xdgStateHome = try c.value("xdgStateHome")
      self.localAppData = try c.ifPresent("localAppData")
      self.dir = try c.value("dir")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.os, as: "os")
      try c.encode(self.home, as: "home")
      try c.encode(self.xdgStateHome, as: "xdgStateHome")
      try c.encodeIfPresent(self.localAppData, as: "localAppData")
      try c.encode(self.dir, as: "dir")
    }
  }
  /// `kept` of the model `sign_in_store_cases`.
  public struct SignInStoreCasesKept: Codable, Sendable, Hashable {
    public let token: String
    public let refreshToken: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["token", "refreshToken"], in: "ProtocolData.SignInStoreCasesKept")
      self.token = try c.value("token")
      self.refreshToken = try c.value("refreshToken")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.token, as: "token")
      try c.encode(self.refreshToken, as: "refreshToken")
    }
  }
  /// `when_` of the model `sign_in_store_cases`.
  public enum SignInStoreCasesWhen: String, Codable, Sendable, CaseIterable {
    case before = "before"
    case during = "during"
  }
  /// `does` of the model `sign_in_store_cases`.
  public enum SignInStoreCasesDoes: String, Codable, Sendable, CaseIterable {
    case renews = "renews"
    case signsOut = "signs-out"
  }
  /// `meanwhile` of the model `sign_in_store_cases`.
  public struct SignInStoreCasesMeanwhile: Codable, Sendable, Hashable {
    public let when: SignInStoreCasesWhen
    public let does: SignInStoreCasesDoes
    public let theirs: SignInStoreCasesKept?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["when", "does", "theirs"], in: "ProtocolData.SignInStoreCasesMeanwhile")
      self.when = try c.value("when")
      self.does = try c.value("does")
      self.theirs = try c.ifPresent("theirs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.when, as: "when")
      try c.encode(self.does, as: "does")
      try c.encodeIfPresent(self.theirs, as: "theirs")
    }
  }
  /// `issues` of the model `sign_in_store_cases`.
  public struct SignInStoreCasesIssues: Codable, Sendable, Hashable {
    public let token: String
    public let refreshToken: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["token", "refreshToken"], in: "ProtocolData.SignInStoreCasesIssues")
      self.token = try c.value("token")
      self.refreshToken = try c.ifPresent("refreshToken")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.token, as: "token")
      try c.encodeIfPresent(self.refreshToken, as: "refreshToken")
    }
  }
  /// `renewals_item` of the model `sign_in_store_cases`.
  public struct SignInStoreCasesRenewalsItem: Codable, Sendable, Hashable {
    public let why: String
    public let kept: SignInStoreCasesKept
    public let holding: String?
    public let meanwhile: SignInStoreCasesMeanwhile?
    public let expired: [String]
    public let issues: SignInStoreCasesIssues
    public let spends: String?
    public let leaves: SignInStoreCasesKept?
    public let gives: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "kept", "holding", "meanwhile", "expired", "issues", "spends", "leaves", "gives"],
        in: "ProtocolData.SignInStoreCasesRenewalsItem")
      self.why = try c.value("why")
      self.kept = try c.value("kept")
      self.holding = try c.value("holding")
      self.meanwhile = try c.value("meanwhile")
      self.expired = try c.value("expired")
      self.issues = try c.value("issues")
      self.spends = try c.value("spends")
      self.leaves = try c.value("leaves")
      self.gives = try c.value("gives")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.kept, as: "kept")
      try c.encode(self.holding, as: "holding")
      try c.encode(self.meanwhile, as: "meanwhile")
      try c.encode(self.expired, as: "expired")
      try c.encode(self.issues, as: "issues")
      try c.encode(self.spends, as: "spends")
      try c.encode(self.leaves, as: "leaves")
      try c.encode(self.gives, as: "gives")
    }
  }
  /// `layout_item` of the model `sign_in_store_cases`.
  public struct SignInStoreCasesLayoutItem: Codable, Sendable, Hashable {
    public let why: String
    public let read: String
    public let written: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "read", "written"], in: "ProtocolData.SignInStoreCasesLayoutItem")
      self.why = try c.value("why")
      self.read = try c.value("read")
      self.written = try c.value("written")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.read, as: "read")
      try c.encode(self.written, as: "written")
    }
  }
  /// The table, as its schema's model `sign_in_store_cases` states it.
  public struct SignInStoreCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [SignInStoreCasesCasesItem]
    public let renewals: [SignInStoreCasesRenewalsItem]
    public let layout: [SignInStoreCasesLayoutItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cases", "renewals", "layout"], in: "ProtocolData.SignInStoreCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
      self.renewals = try c.value("renewals")
      self.layout = try c.value("layout")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.renewals, as: "renewals")
      try c.encode(self.layout, as: "layout")
    }
  }
  /// `resources_item` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesResourcesItem: Codable, Sendable, Hashable {
    public let id: String
    public let checksum: String?
    public let mediaType: String?
    public let anchoredTextChecksum: String?
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "checksum", "mediaType", "anchoredTextChecksum", "entityTypes"],
        in: "ProtocolData.SmelterReconcileCasesResourcesItem")
      self.id = try c.value("id")
      self.checksum = try c.ifPresent("checksum")
      self.mediaType = try c.ifPresent("mediaType")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encodeIfPresent(self.checksum, as: "checksum")
      try c.encodeIfPresent(self.mediaType, as: "mediaType")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `declined_item` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesDeclinedItem: Codable, Sendable, Hashable {
    public let id: String
    public let checksum: String
    public let mediaType: String
    public let anchoredTextChecksum: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "checksum", "mediaType", "anchoredTextChecksum"],
        in: "ProtocolData.SmelterReconcileCasesDeclinedItem")
      self.id = try c.value("id")
      self.checksum = try c.value("checksum")
      self.mediaType = try c.value("mediaType")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.checksum, as: "checksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
    }
  }
  /// `annotations_item` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesAnnotationsItem: Codable, Sendable, Hashable {
    public let id: String
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "entityTypes"], in: "ProtocolData.SmelterReconcileCasesAnnotationsItem")
      self.id = try c.value("id")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `index` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesIndex: Codable, Sendable, Hashable {
    public let resources: [SmelterReconcileCasesResourcesItem]
    public let declined: [SmelterReconcileCasesDeclinedItem]
    public let annotations: [SmelterReconcileCasesAnnotationsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resources", "declined", "annotations"], in: "ProtocolData.SmelterReconcileCasesIndex")
      self.resources = try c.value("resources")
      self.declined = try c.value("declined")
      self.annotations = try c.value("annotations")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.declined, as: "declined")
      try c.encode(self.annotations, as: "annotations")
    }
  }
  /// `anchored_text` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesAnchoredText: Codable, Sendable, Hashable {
    public let checksum: String
    public let contentChecksum: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["checksum", "contentChecksum"], in: "ProtocolData.SmelterReconcileCasesAnchoredText")
      self.checksum = try c.value("checksum")
      self.contentChecksum = try c.value("contentChecksum")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.checksum, as: "checksum")
      try c.encode(self.contentChecksum, as: "contentChecksum")
    }
  }
  /// `item_annotations_item` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesItemAnnotationsItem: Codable, Sendable, Hashable {
    public let id: String
    public let quote: String
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "quote", "entityTypes"], in: "ProtocolData.SmelterReconcileCasesItemAnnotationsItem")
      self.id = try c.value("id")
      self.quote = try c.value("quote")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encode(self.quote, as: "quote")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `catalog_item` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesCatalogItem: Codable, Sendable, Hashable {
    public let id: String
    public let mediaType: String?
    public let checksum: String?
    public let anchoredText: SmelterReconcileCasesAnchoredText?
    public let entityTypes: [String]
    public let annotations: [SmelterReconcileCasesItemAnnotationsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["id", "mediaType", "checksum", "anchoredText", "entityTypes", "annotations"],
        in: "ProtocolData.SmelterReconcileCasesCatalogItem")
      self.id = try c.value("id")
      self.mediaType = try c.ifPresent("mediaType")
      self.checksum = try c.ifPresent("checksum")
      self.anchoredText = try c.ifPresent("anchoredText")
      self.entityTypes = try c.value("entityTypes")
      self.annotations = try c.value("annotations")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.id, as: "id")
      try c.encodeIfPresent(self.mediaType, as: "mediaType")
      try c.encodeIfPresent(self.checksum, as: "checksum")
      try c.encodeIfPresent(self.anchoredText, as: "anchoredText")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.annotations, as: "annotations")
    }
  }
  /// `embed` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesEmbed: Codable, Sendable, Hashable {
    public let resource: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind", "resource"], in: "ProtocolData.SmelterReconcileCasesEmbed")
      try c.fixed("kind", "embed")
      self.resource = try c.value("resource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("embed", as: "kind")
      try c.encode(self.resource, as: "resource")
    }
  }
  /// `restamp` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesRestamp: Codable, Sendable, Hashable {
    public let resource: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind", "resource"], in: "ProtocolData.SmelterReconcileCasesRestamp")
      try c.fixed("kind", "restamp")
      self.resource = try c.value("resource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("restamp", as: "kind")
      try c.encode(self.resource, as: "resource")
    }
  }
  /// `purge` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesPurge: Codable, Sendable, Hashable {
    public let resource: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["kind", "resource"], in: "ProtocolData.SmelterReconcileCasesPurge")
      try c.fixed("kind", "purge")
      self.resource = try c.value("resource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("purge", as: "kind")
      try c.encode(self.resource, as: "resource")
    }
  }
  /// `embed_annotation` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesEmbedAnnotation: Codable, Sendable, Hashable {
    public let annotation: String
    public let resource: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "annotation", "resource"], in: "ProtocolData.SmelterReconcileCasesEmbedAnnotation")
      try c.fixed("kind", "embed-annotation")
      self.annotation = try c.value("annotation")
      self.resource = try c.value("resource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("embed-annotation", as: "kind")
      try c.encode(self.annotation, as: "annotation")
      try c.encode(self.resource, as: "resource")
    }
  }
  /// `purge_annotation` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesPurgeAnnotation: Codable, Sendable, Hashable {
    public let annotation: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "annotation"], in: "ProtocolData.SmelterReconcileCasesPurgeAnnotation")
      try c.fixed("kind", "purge-annotation")
      self.annotation = try c.value("annotation")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("purge-annotation", as: "kind")
      try c.encode(self.annotation, as: "annotation")
    }
  }
  /// `restamp_annotation` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesRestampAnnotation: Codable, Sendable, Hashable {
    public let annotation: String
    public let resource: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "annotation", "resource"],
        in: "ProtocolData.SmelterReconcileCasesRestampAnnotation")
      try c.fixed("kind", "restamp-annotation")
      self.annotation = try c.value("annotation")
      self.resource = try c.value("resource")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("restamp-annotation", as: "kind")
      try c.encode(self.annotation, as: "annotation")
      try c.encode(self.resource, as: "resource")
    }
  }
  /// `work_item` of the model `smelter_reconcile_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum SmelterReconcileCasesWorkItem: Codable, Sendable, Hashable {
    case embed(SmelterReconcileCasesEmbed)
    case restamp(SmelterReconcileCasesRestamp)
    case purge(SmelterReconcileCasesPurge)
    case embedAnnotation(SmelterReconcileCasesEmbedAnnotation)
    case purgeAnnotation(SmelterReconcileCasesPurgeAnnotation)
    case restampAnnotation(SmelterReconcileCasesRestampAnnotation)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["kind", "resource"], allowed: ["kind", "resource"],
          fixed: [.init(property: "kind", values: [.text("embed")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "resource"], allowed: ["kind", "resource"],
          fixed: [.init(property: "kind", values: [.text("restamp")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "resource"], allowed: ["kind", "resource"],
          fixed: [.init(property: "kind", values: [.text("purge")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "annotation", "resource"],
          allowed: ["kind", "annotation", "resource"],
          fixed: [.init(property: "kind", values: [.text("embed-annotation")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "annotation"], allowed: ["kind", "annotation"],
          fixed: [.init(property: "kind", values: [.text("purge-annotation")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "annotation", "resource"],
          allowed: ["kind", "annotation", "resource"],
          fixed: [.init(property: "kind", values: [.text("restamp-annotation")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.SmelterReconcileCasesWorkItem", members: Self.members,
        variants: [
          ("embed", { decoder in try Self.embed(SmelterReconcileCasesEmbed(from: decoder)) }),
          ("restamp", { decoder in try Self.restamp(SmelterReconcileCasesRestamp(from: decoder)) }),
          ("purge", { decoder in try Self.purge(SmelterReconcileCasesPurge(from: decoder)) }),
          (
            "embedAnnotation",
            { decoder in
              try Self.embedAnnotation(SmelterReconcileCasesEmbedAnnotation(from: decoder))
            }
          ),
          (
            "purgeAnnotation",
            { decoder in
              try Self.purgeAnnotation(SmelterReconcileCasesPurgeAnnotation(from: decoder))
            }
          ),
          (
            "restampAnnotation",
            { decoder in
              try Self.restampAnnotation(SmelterReconcileCasesRestampAnnotation(from: decoder))
            }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .embed(let value): try value.encode(to: encoder)
      case .restamp(let value): try value.encode(to: encoder)
      case .purge(let value): try value.encode(to: encoder)
      case .embedAnnotation(let value): try value.encode(to: encoder)
      case .purgeAnnotation(let value): try value.encode(to: encoder)
      case .restampAnnotation(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `smelter_reconcile_cases`.
  public struct SmelterReconcileCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let index: SmelterReconcileCasesIndex
    public let catalog: [SmelterReconcileCasesCatalogItem]
    public let work: [SmelterReconcileCasesWorkItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "index", "catalog", "work"], in: "ProtocolData.SmelterReconcileCasesCasesItem")
      self.why = try c.value("why")
      self.index = try c.value("index")
      self.catalog = try c.value("catalog")
      self.work = try c.value("work")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.index, as: "index")
      try c.encode(self.catalog, as: "catalog")
      try c.encode(self.work, as: "work")
    }
  }
  /// The table, as its schema's model `smelter_reconcile_cases` states it.
  public struct SmelterReconcileCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [SmelterReconcileCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.SmelterReconcileCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `schema` of the model `stack_cases`.
  public enum StackCasesSchema: String, Codable, Sendable, CaseIterable {
    case inference = "Inference"
    case issuer = "Issuer"
    case knowledgeIndex = "KnowledgeIndex"
    case projectConfig = "ProjectConfig"
    case stackKnowledgeBase = "StackKnowledgeBase"
    case vectorStore = "VectorStore"
    case workerPool = "WorkerPool"
  }
  /// `patch_accepted` of the model `stack_cases`.
  public struct StackCasesPatchAccepted: Codable, Sendable, Hashable {
    public let why: String
    public let schema: StackCasesSchema
    public let base: String
    public let patch: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "schema", "base", "patch", "verdict"], in: "ProtocolData.StackCasesPatchAccepted")
      self.why = try c.value("why")
      self.schema = try c.value("schema")
      self.base = try c.value("base")
      self.patch = try c.value("patch")
      try c.fixed("verdict", "accepted")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.base, as: "base")
      try c.encode(self.patch, as: "patch")
      try c.encode("accepted", as: "verdict")
    }
  }
  /// `reason` of the model `stack_cases`.
  public enum StackCasesReason: String, Codable, Sendable, CaseIterable {
    case unknownField = "unknown-field"
    case missingRequired = "missing-required"
    case wrongType = "wrong-type"
    case notAllowed = "not-allowed"
    case exactlyOne = "exactly-one"
  }
  /// `patch_refused` of the model `stack_cases`.
  public struct StackCasesPatchRefused: Codable, Sendable, Hashable {
    public let why: String
    public let schema: StackCasesSchema
    public let base: String
    public let patch: JSONValue
    public let at: String
    public let reason: StackCasesReason
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "schema", "base", "patch", "verdict", "at", "reason"],
        in: "ProtocolData.StackCasesPatchRefused")
      self.why = try c.value("why")
      self.schema = try c.value("schema")
      self.base = try c.value("base")
      self.patch = try c.value("patch")
      try c.fixed("verdict", "refused")
      self.at = try c.value("at")
      self.reason = try c.value("reason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.base, as: "base")
      try c.encode(self.patch, as: "patch")
      try c.encode("refused", as: "verdict")
      try c.encode(self.at, as: "at")
      try c.encode(self.reason, as: "reason")
    }
  }
  /// `document_accepted` of the model `stack_cases`.
  public struct StackCasesDocumentAccepted: Codable, Sendable, Hashable {
    public let why: String
    public let schema: StackCasesSchema
    public let document: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "schema", "document", "verdict"], in: "ProtocolData.StackCasesDocumentAccepted")
      self.why = try c.value("why")
      self.schema = try c.value("schema")
      self.document = try c.value("document")
      try c.fixed("verdict", "accepted")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.document, as: "document")
      try c.encode("accepted", as: "verdict")
    }
  }
  /// `document_refused` of the model `stack_cases`.
  public struct StackCasesDocumentRefused: Codable, Sendable, Hashable {
    public let why: String
    public let schema: StackCasesSchema
    public let document: String
    public let at: String
    public let reason: StackCasesReason
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "schema", "document", "verdict", "at", "reason"],
        in: "ProtocolData.StackCasesDocumentRefused")
      self.why = try c.value("why")
      self.schema = try c.value("schema")
      self.document = try c.value("document")
      try c.fixed("verdict", "refused")
      self.at = try c.value("at")
      self.reason = try c.value("reason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.schema, as: "schema")
      try c.encode(self.document, as: "document")
      try c.encode("refused", as: "verdict")
      try c.encode(self.at, as: "at")
      try c.encode(self.reason, as: "reason")
    }
  }
  /// `cases_item` of the model `stack_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum StackCasesCasesItem: Codable, Sendable, Hashable {
    case patchAccepted(StackCasesPatchAccepted)
    case patchRefused(StackCasesPatchRefused)
    case documentAccepted(StackCasesDocumentAccepted)
    case documentRefused(StackCasesDocumentRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "schema", "base", "patch", "verdict"],
          allowed: ["why", "schema", "base", "patch", "verdict"],
          fixed: [.init(property: "verdict", values: [.text("accepted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "schema", "base", "patch", "verdict", "at", "reason"],
          allowed: ["why", "schema", "base", "patch", "verdict", "at", "reason"],
          fixed: [.init(property: "verdict", values: [.text("refused")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "schema", "document", "verdict"],
          allowed: ["why", "schema", "document", "verdict"],
          fixed: [.init(property: "verdict", values: [.text("accepted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "schema", "document", "verdict", "at", "reason"],
          allowed: ["why", "schema", "document", "verdict", "at", "reason"],
          fixed: [.init(property: "verdict", values: [.text("refused")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.StackCasesCasesItem", members: Self.members,
        variants: [
          (
            "patchAccepted",
            { decoder in try Self.patchAccepted(StackCasesPatchAccepted(from: decoder)) }
          ),
          (
            "patchRefused",
            { decoder in try Self.patchRefused(StackCasesPatchRefused(from: decoder)) }
          ),
          (
            "documentAccepted",
            { decoder in try Self.documentAccepted(StackCasesDocumentAccepted(from: decoder)) }
          ),
          (
            "documentRefused",
            { decoder in try Self.documentRefused(StackCasesDocumentRefused(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .patchAccepted(let value): try value.encode(to: encoder)
      case .patchRefused(let value): try value.encode(to: encoder)
      case .documentAccepted(let value): try value.encode(to: encoder)
      case .documentRefused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `stack_cases` states it.
  public struct StackCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [StackCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.StackCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `cases_item` of the model `steward_id_cases`.
  public struct StewardIdCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let rule: String
    public let resourceId: String
    public let checksum: String
    public let number: Int
    public let id: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "rule", "resourceId", "checksum", "number", "id"],
        in: "ProtocolData.StewardIdCasesCasesItem")
      self.why = try c.value("why")
      self.rule = try c.value("rule")
      self.resourceId = try c.value("resourceId")
      self.checksum = try c.value("checksum")
      self.number = try c.value("number")
      self.id = try c.value("id")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.rule, as: "rule")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.checksum, as: "checksum")
      try c.encode(self.number, as: "number")
      try c.encode(self.id, as: "id")
    }
  }
  /// The table, as its schema's model `steward_id_cases` states it.
  public struct StewardIdCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [StewardIdCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.StewardIdCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `resource` of the model `steward_look_cases`.
  public struct StewardLookCasesResource: Codable, Sendable, Hashable {
    public let textSource: String
    public let archived: Bool
    public let text: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["textSource", "archived", "text"], in: "ProtocolData.StewardLookCasesResource")
      self.textSource = try c.value("textSource")
      self.archived = try c.value("archived")
      self.text = try c.value("text")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.textSource, as: "textSource")
      try c.encode(self.archived, as: "archived")
      try c.encode(self.text, as: "text")
    }
  }
  /// `status` of the model `steward_look_cases`.
  public enum StewardLookCasesStatus: String, Codable, Sendable, CaseIterable {
    case pending = "pending"
    case running = "running"
    case complete = "complete"
    case failed = "failed"
    case cancelled = "cancelled"
  }
  /// `failure_class` of the model `steward_look_cases`.
  public enum StewardLookCasesFailureClass: String, Codable, Sendable, CaseIterable {
    case transient = "transient"
    case deterministic = "deterministic"
    case withheld = "withheld"
  }
  /// `about` of the model `steward_look_cases`.
  public enum StewardLookCasesAbout: String, Codable, Sendable, CaseIterable {
    case these = "these"
    case others = "others"
  }
  /// `queue_item` of the model `steward_look_cases`.
  public struct StewardLookCasesQueueItem: Codable, Sendable, Hashable {
    public let job: String
    public let status: StewardLookCasesStatus
    public let byName: Bool
    public let byHand: Bool
    public let stopAsked: Bool
    public let completedAt: String?
    public let failureClass: StewardLookCasesFailureClass?
    public let about: StewardLookCasesAbout?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["job", "status", "byName", "byHand", "stopAsked", "completedAt", "failureClass", "about"],
        in: "ProtocolData.StewardLookCasesQueueItem")
      self.job = try c.value("job")
      self.status = try c.value("status")
      self.byName = try c.statesFixed("byName", true)
      self.byHand = try c.statesFixed("byHand", true)
      self.stopAsked = try c.statesFixed("stopAsked", true)
      self.completedAt = try c.ifPresent("completedAt")
      self.failureClass = try c.ifPresent("failureClass")
      self.about = try c.ifPresent("about")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.job, as: "job")
      try c.encode(self.status, as: "status")
      if self.byName { try c.encode(true, as: "byName") }
      if self.byHand { try c.encode(true, as: "byHand") }
      if self.stopAsked { try c.encode(true, as: "stopAsked") }
      try c.encodeIfPresent(self.completedAt, as: "completedAt")
      try c.encodeIfPresent(self.failureClass, as: "failureClass")
      try c.encodeIfPresent(self.about, as: "about")
    }
  }
  /// `event` of the model `steward_look_cases`.
  public enum StewardLookCasesEvent: String, Codable, Sendable, CaseIterable {
    case jobAssigned = "job:assigned"
    case jobReleased = "job:released"
    case jobCompleted = "job:completed"
    case jobFailed = "job:failed"
    case jobCancelled = "job:cancelled"
  }
  /// `log_item` of the model `steward_look_cases`.
  public struct StewardLookCasesLogItem: Codable, Sendable, Hashable {
    public let job: String
    public let event: StewardLookCasesEvent
    public let at: String
    public let failureClass: StewardLookCasesFailureClass?
    public let willRetry: Bool?
    public let about: StewardLookCasesAbout?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["job", "event", "at", "failureClass", "willRetry", "about"],
        in: "ProtocolData.StewardLookCasesLogItem")
      self.job = try c.value("job")
      self.event = try c.value("event")
      self.at = try c.value("at")
      self.failureClass = try c.ifPresent("failureClass")
      self.willRetry = try c.ifPresent("willRetry")
      self.about = try c.ifPresent("about")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.job, as: "job")
      try c.encode(self.event, as: "event")
      try c.encode(self.at, as: "at")
      try c.encodeIfPresent(self.failureClass, as: "failureClass")
      try c.encodeIfPresent(self.willRetry, as: "willRetry")
      try c.encodeIfPresent(self.about, as: "about")
    }
  }
  /// `nothing` of the model `steward_look_cases`.
  public struct StewardLookCasesNothing: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["nothing"], in: "ProtocolData.StewardLookCasesNothing")
      try c.fixed("nothing", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "nothing")
    }
  }
  /// `waits` of the model `steward_look_cases`.
  public struct StewardLookCasesWaits: Codable, Sendable, Hashable {
    public let waits: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["waits"], in: "ProtocolData.StewardLookCasesWaits")
      self.waits = try c.value("waits")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.waits, as: "waits")
    }
  }
  /// `asks` of the model `steward_look_cases`.
  public struct StewardLookCasesAsks: Codable, Sendable, Hashable {
    public let asks: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["asks"], in: "ProtocolData.StewardLookCasesAsks")
      self.asks = try c.value("asks")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.asks, as: "asks")
    }
  }
  /// `later` of the model `steward_look_cases`.
  public struct StewardLookCasesLater: Codable, Sendable, Hashable {
    public let later: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["later"], in: "ProtocolData.StewardLookCasesLater")
      self.later = try c.value("later")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.later, as: "later")
    }
  }
  /// `gives_up` of the model `steward_look_cases`.
  public struct StewardLookCasesGivesUp: Codable, Sendable, Hashable {
    public let givesUp: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["givesUp"], in: "ProtocolData.StewardLookCasesGivesUp")
      self.givesUp = try c.value("givesUp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.givesUp, as: "givesUp")
    }
  }
  /// `does` of the model `steward_look_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum StewardLookCasesDoes: Codable, Sendable, Hashable {
    case nothing(StewardLookCasesNothing)
    case waits(StewardLookCasesWaits)
    case asks(StewardLookCasesAsks)
    case later(StewardLookCasesLater)
    case givesUp(StewardLookCasesGivesUp)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["nothing"], allowed: ["nothing"],
          fixed: [.init(property: "nothing", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["waits"], allowed: ["waits"], fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .object, required: ["asks"], allowed: ["asks"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["later"], allowed: ["later"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["givesUp"], allowed: ["givesUp"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.StewardLookCasesDoes", members: Self.members,
        variants: [
          ("nothing", { decoder in try Self.nothing(StewardLookCasesNothing(from: decoder)) }),
          ("waits", { decoder in try Self.waits(StewardLookCasesWaits(from: decoder)) }),
          ("asks", { decoder in try Self.asks(StewardLookCasesAsks(from: decoder)) }),
          ("later", { decoder in try Self.later(StewardLookCasesLater(from: decoder)) }),
          ("givesUp", { decoder in try Self.givesUp(StewardLookCasesGivesUp(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .nothing(let value): try value.encode(to: encoder)
      case .waits(let value): try value.encode(to: encoder)
      case .asks(let value): try value.encode(to: encoder)
      case .later(let value): try value.encode(to: encoder)
      case .givesUp(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `steward_look_cases`.
  public struct StewardLookCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let rule: String
    public let resource: StewardLookCasesResource?
    public let queue: [StewardLookCasesQueueItem]
    public let log: [StewardLookCasesLogItem]
    public let does: StewardLookCasesDoes
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "rule", "resource", "queue", "log", "does"],
        in: "ProtocolData.StewardLookCasesCasesItem")
      self.why = try c.value("why")
      self.rule = try c.value("rule")
      self.resource = try c.ifPresent("resource")
      self.queue = try c.value("queue")
      self.log = try c.value("log")
      self.does = try c.value("does")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.rule, as: "rule")
      try c.encodeIfPresent(self.resource, as: "resource")
      try c.encode(self.queue, as: "queue")
      try c.encode(self.log, as: "log")
      try c.encode(self.does, as: "does")
    }
  }
  /// The table, as its schema's model `steward_look_cases` states it.
  public struct StewardLookCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let now: String
    public let cases: [StewardLookCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "now", "cases"], in: "ProtocolData.StewardLookCasesTable")
      self.comment = try c.value("$comment")
      self.now = try c.value("now")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.now, as: "now")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `status` of the model `steward_pause_cases`.
  public enum StewardPauseCasesStatus: String, Codable, Sendable, CaseIterable {
    case pending = "pending"
    case running = "running"
    case complete = "complete"
    case failed = "failed"
    case cancelled = "cancelled"
  }
  /// `failure_class` of the model `steward_pause_cases`.
  public enum StewardPauseCasesFailureClass: String, Codable, Sendable, CaseIterable {
    case transient = "transient"
    case deterministic = "deterministic"
    case withheld = "withheld"
  }
  /// `queue_item` of the model `steward_pause_cases`.
  public struct StewardPauseCasesQueueItem: Codable, Sendable, Hashable {
    public let rule: String?
    public let status: StewardPauseCasesStatus
    public let stopAsked: Bool
    public let completedAt: String?
    public let failureClass: StewardPauseCasesFailureClass?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["rule", "status", "stopAsked", "completedAt", "failureClass"],
        in: "ProtocolData.StewardPauseCasesQueueItem")
      self.rule = try c.ifPresent("rule")
      self.status = try c.value("status")
      self.stopAsked = try c.statesFixed("stopAsked", true)
      self.completedAt = try c.ifPresent("completedAt")
      self.failureClass = try c.ifPresent("failureClass")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.rule, as: "rule")
      try c.encode(self.status, as: "status")
      if self.stopAsked { try c.encode(true, as: "stopAsked") }
      try c.encodeIfPresent(self.completedAt, as: "completedAt")
      try c.encodeIfPresent(self.failureClass, as: "failureClass")
    }
  }
  /// `asks_for` of the model `steward_pause_cases`.
  public enum StewardPauseCasesAsksFor: String, Codable, Sendable, CaseIterable {
    case everything = "everything"
    case one = "one"
    case nothing = "nothing"
  }
  /// `rules_item` of the model `steward_pause_cases`.
  public struct StewardPauseCasesRulesItem: Codable, Sendable, Hashable {
    public let rule: String
    public let asksFor: StewardPauseCasesAsksFor
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["rule", "asksFor"], in: "ProtocolData.StewardPauseCasesRulesItem")
      self.rule = try c.value("rule")
      self.asksFor = try c.value("asksFor")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.rule, as: "rule")
      try c.encode(self.asksFor, as: "asksFor")
    }
  }
  /// `cases_item` of the model `steward_pause_cases`.
  public struct StewardPauseCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let queue: [StewardPauseCasesQueueItem]
    public let rules: [StewardPauseCasesRulesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "queue", "rules"], in: "ProtocolData.StewardPauseCasesCasesItem")
      self.why = try c.value("why")
      self.queue = try c.value("queue")
      self.rules = try c.value("rules")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.queue, as: "queue")
      try c.encode(self.rules, as: "rules")
    }
  }
  /// The table, as its schema's model `steward_pause_cases` states it.
  public struct StewardPauseCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [StewardPauseCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.StewardPauseCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `steward_rule_part` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulePart: Codable, Sendable, Hashable {
    public let not: Bool
    public let word: String
    public let of: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["not", "word", "of"], in: "ProtocolData.StewardRuleCasesStewardRulePart")
      self.not = try c.statesFixed("not", true)
      self.word = try c.value("word")
      self.of = try c.value("of")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      if self.not { try c.encode(true, as: "not") }
      try c.encode(self.word, as: "word")
      try c.encode(self.of, as: "of")
    }
  }
  /// `steward_rules_ways_item` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulesWaysItem: Codable, Sendable, Hashable {
    public let name: String
    public let `where`: [StewardRuleCasesStewardRulePart]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "where"], in: "ProtocolData.StewardRuleCasesStewardRulesWaysItem")
      self.name = try c.value("name")
      self.`where` = try c.value("where")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.`where`, as: "where")
    }
  }
  /// `steward_rules_definitions_item` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulesDefinitionsItem: Codable, Sendable, Hashable {
    public let word: String
    public let of: [String]
    public let ways: [StewardRuleCasesStewardRulesWaysItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["word", "of", "ways"], in: "ProtocolData.StewardRuleCasesStewardRulesDefinitionsItem")
      self.word = try c.value("word")
      self.of = try c.value("of")
      self.ways = try c.value("ways")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.word, as: "word")
      try c.encode(self.of, as: "of")
      try c.encode(self.ways, as: "ways")
    }
  }
  /// `steward_rules_holds` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulesHolds: Codable, Sendable, Hashable {
    public let word: String
    public let of: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["word", "of"], in: "ProtocolData.StewardRuleCasesStewardRulesHolds")
      self.word = try c.value("word")
      self.of = try c.value("of")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.word, as: "word")
      try c.encode(self.of, as: "of")
    }
  }
  /// `job_type` of the model `steward_rule_cases`.
  public enum StewardRuleCasesJobType: String, Codable, Sendable, CaseIterable {
    case mark = "mark"
    case yield = "yield"
  }
  /// `job_yield` of the model `steward_rule_cases`.
  public enum StewardRuleCasesJobYield: String, Codable, Sendable, CaseIterable {
    case resource = "resource"
    case anchoredText = "anchored-text"
  }
  /// `steward_rules_make` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulesMake: Codable, Sendable, Hashable {
    public let jobType: StewardRuleCasesJobType
    public let yields: StewardRuleCasesJobYield?
    public let of: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["jobType", "yields", "of"], in: "ProtocolData.StewardRuleCasesStewardRulesMake")
      self.jobType = try c.value("jobType")
      self.yields = try c.ifPresent("yields")
      self.of = try c.value("of")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.jobType, as: "jobType")
      try c.encodeIfPresent(self.yields, as: "yields")
      try c.encode(self.of, as: "of")
    }
  }
  /// `steward_rules_for` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulesFor: Codable, Sendable, Hashable {
    public let of: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["word", "of"], in: "ProtocolData.StewardRuleCasesStewardRulesFor")
      try c.fixed("word", "creator")
      self.of = try c.value("of")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("creator", as: "word")
      try c.encode(self.of, as: "of")
    }
  }
  /// `steward_rules_retry` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulesRetry: Codable, Sendable, Hashable {
    public let count: Int
    public let everyMs: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["count", "everyMs"], in: "ProtocolData.StewardRuleCasesStewardRulesRetry")
      self.count = try c.value("count")
      self.everyMs = try c.value("everyMs")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.count, as: "count")
      try c.encode(self.everyMs, as: "everyMs")
    }
  }
  /// `steward_rules_rules_item` of the model `steward_rule_cases`.
  public struct StewardRuleCasesStewardRulesRulesItem: Codable, Sendable, Hashable {
    public let name: String
    public let `where`: [StewardRuleCasesStewardRulePart]
    public let holds: StewardRuleCasesStewardRulesHolds
    public let make: StewardRuleCasesStewardRulesMake
    public let `for`: StewardRuleCasesStewardRulesFor
    public let retry: StewardRuleCasesStewardRulesRetry
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "where", "holds", "make", "for", "retry"],
        in: "ProtocolData.StewardRuleCasesStewardRulesRulesItem")
      self.name = try c.value("name")
      self.`where` = try c.value("where")
      self.holds = try c.value("holds")
      self.make = try c.value("make")
      self.`for` = try c.value("for")
      self.retry = try c.value("retry")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.name, as: "name")
      try c.encode(self.`where`, as: "where")
      try c.encode(self.holds, as: "holds")
      try c.encode(self.make, as: "make")
      try c.encode(self.`for`, as: "for")
      try c.encode(self.retry, as: "retry")
    }
  }
  /// `display` of the model `steward_rule_cases`.
  public struct StewardRuleCasesDisplay: Codable, Sendable, Hashable {
    public let mediaType: String
    public let checksum: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["mediaType", "checksum"], in: "ProtocolData.StewardRuleCasesDisplay")
      self.mediaType = try c.value("mediaType")
      self.checksum = try c.value("checksum")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.checksum, as: "checksum")
    }
  }
  /// `record_item` of the model `steward_rule_cases`.
  public struct StewardRuleCasesRecordItem: Codable, Sendable, Hashable {
    public let resourceId: String
    public let archived: Bool
    public let creator: String
    public let display: StewardRuleCasesDisplay?
    public let texts: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "archived", "creator", "display", "texts"],
        in: "ProtocolData.StewardRuleCasesRecordItem")
      self.resourceId = try c.value("resourceId")
      self.archived = try c.value("archived")
      self.creator = try c.value("creator")
      self.display = try c.ifPresent("display")
      self.texts = try c.value("texts")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.archived, as: "archived")
      try c.encode(self.creator, as: "creator")
      try c.encodeIfPresent(self.display, as: "display")
      try c.encode(self.texts, as: "texts")
    }
  }
  /// `lacks_item` of the model `steward_rule_cases`.
  public struct StewardRuleCasesLacksItem: Codable, Sendable, Hashable {
    public let rule: String
    public let requester: String
    public let contentChecksum: String
    public let job: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["rule", "requester", "contentChecksum", "job"],
        in: "ProtocolData.StewardRuleCasesLacksItem")
      self.rule = try c.value("rule")
      self.requester = try c.value("requester")
      self.contentChecksum = try c.value("contentChecksum")
      self.job = try c.value("job")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.rule, as: "rule")
      try c.encode(self.requester, as: "requester")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encode(self.job, as: "job")
    }
  }
  /// `cases_item` of the model `steward_rule_cases`.
  public struct StewardRuleCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let record: [StewardRuleCasesRecordItem]
    public let lacks: [StewardRuleCasesLacksItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "record", "lacks"], in: "ProtocolData.StewardRuleCasesCasesItem")
      self.why = try c.value("why")
      self.record = try c.value("record")
      self.lacks = try c.value("lacks")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.record, as: "record")
      try c.encode(self.lacks, as: "lacks")
    }
  }
  /// The table, as its schema's model `steward_rule_cases` states it.
  public struct StewardRuleCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let definitions: [StewardRuleCasesStewardRulesDefinitionsItem]
    public let rules: [StewardRuleCasesStewardRulesRulesItem]
    public let cases: [StewardRuleCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "definitions", "rules", "cases"], in: "ProtocolData.StewardRuleCasesTable")
      self.comment = try c.value("$comment")
      self.definitions = try c.value("definitions")
      self.rules = try c.value("rules")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.definitions, as: "definitions")
      try c.encode(self.rules, as: "rules")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `taken` of the model `text_anchored_text_cases`.
  public struct TextAnchoredTextCasesTaken: Codable, Sendable, Hashable {
    public let why: String
    public let resource: JSONValue
    public let taken: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resource", "taken"], in: "ProtocolData.TextAnchoredTextCasesTaken")
      self.why = try c.value("why")
      self.resource = try c.value("resource")
      self.taken = try c.value("taken")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resource, as: "resource")
      try c.encode(self.taken, as: "taken")
    }
  }
  /// `absent_absent` of the model `text_anchored_text_cases`.
  public enum TextAnchoredTextCasesAbsentAbsent: String, Codable, Sendable, CaseIterable {
    case notYet = "not-yet"
    case noMap = "no-map"
  }
  /// `absent` of the model `text_anchored_text_cases`.
  public struct TextAnchoredTextCasesAbsent: Codable, Sendable, Hashable {
    public let why: String
    public let resource: JSONValue
    public let absent: TextAnchoredTextCasesAbsentAbsent
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resource", "absent"], in: "ProtocolData.TextAnchoredTextCasesAbsent")
      self.why = try c.value("why")
      self.resource = try c.value("resource")
      self.absent = try c.value("absent")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resource, as: "resource")
      try c.encode(self.absent, as: "absent")
    }
  }
  /// `cases_item` of the model `text_anchored_text_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum TextAnchoredTextCasesCasesItem: Codable, Sendable, Hashable {
    case taken(TextAnchoredTextCasesTaken)
    case absent(TextAnchoredTextCasesAbsent)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "resource", "taken"],
          allowed: ["why", "resource", "taken"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "resource", "absent"],
          allowed: ["why", "resource", "absent"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.TextAnchoredTextCasesCasesItem", members: Self.members,
        variants: [
          ("taken", { decoder in try Self.taken(TextAnchoredTextCasesTaken(from: decoder)) }),
          ("absent", { decoder in try Self.absent(TextAnchoredTextCasesAbsent(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .taken(let value): try value.encode(to: encoder)
      case .absent(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `text_anchored_text_cases` states it.
  public struct TextAnchoredTextCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [TextAnchoredTextCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.TextAnchoredTextCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `smelter_chunking` of the model `text_chunk_cases`.
  public struct TextChunkCasesSmelterChunking: Codable, Sendable, Hashable {
    public let chunkSize: Int
    public let overlap: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["chunkSize", "overlap"], in: "ProtocolData.TextChunkCasesSmelterChunking")
      self.chunkSize = try c.value("chunkSize")
      self.overlap = try c.value("overlap")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.chunkSize, as: "chunkSize")
      try c.encode(self.overlap, as: "overlap")
    }
  }
  /// `cuts_item` of the model `text_chunk_cases`.
  public struct TextChunkCasesCutsItem: Codable, Sendable, Hashable {
    public let at: Int
    public let piece: String
    public let next: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["at", "piece", "next"], in: "ProtocolData.TextChunkCasesCutsItem")
      self.at = try c.value("at")
      self.piece = try c.value("piece")
      self.next = try c.value("next")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.at, as: "at")
      try c.encode(self.piece, as: "piece")
      try c.encode(self.next, as: "next")
    }
  }
  /// `cases_item` of the model `text_chunk_cases`.
  public struct TextChunkCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let estimatedTokens: Int
    public let chunking: TextChunkCasesSmelterChunking
    public let chunks: [String]
    public let cuts: [TextChunkCasesCutsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "text", "estimatedTokens", "chunking", "chunks", "cuts"],
        in: "ProtocolData.TextChunkCasesCasesItem")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.estimatedTokens = try c.value("estimatedTokens")
      self.chunking = try c.value("chunking")
      self.chunks = try c.value("chunks")
      self.cuts = try c.value("cuts")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.estimatedTokens, as: "estimatedTokens")
      try c.encode(self.chunking, as: "chunking")
      try c.encode(self.chunks, as: "chunks")
      try c.encode(self.cuts, as: "cuts")
    }
  }
  /// `chunking` of the model `text_chunk_cases`.
  public struct TextChunkCasesChunking: Codable, Sendable, Hashable {
    public let chunkSize: Int
    public let overlap: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["chunkSize", "overlap"], in: "ProtocolData.TextChunkCasesChunking")
      self.chunkSize = try c.value("chunkSize")
      self.overlap = try c.value("overlap")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.chunkSize, as: "chunkSize")
      try c.encode(self.overlap, as: "overlap")
    }
  }
  /// `refused_item` of the model `text_chunk_cases`.
  public struct TextChunkCasesRefusedItem: Codable, Sendable, Hashable {
    public let why: String
    public let chunking: TextChunkCasesChunking
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "chunking"], in: "ProtocolData.TextChunkCasesRefusedItem")
      self.why = try c.value("why")
      self.chunking = try c.value("chunking")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.chunking, as: "chunking")
    }
  }
  /// The table, as its schema's model `text_chunk_cases` states it.
  public struct TextChunkCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let defaults: TextChunkCasesSmelterChunking
    public let cases: [TextChunkCasesCasesItem]
    public let refused: [TextChunkCasesRefusedItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "defaults", "cases", "refused"], in: "ProtocolData.TextChunkCasesTable")
      self.comment = try c.value("$comment")
      self.defaults = try c.value("defaults")
      self.cases = try c.value("cases")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.defaults, as: "defaults")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `text` of the model `text_decode_cases`.
  public struct TextDecodeCasesText: Codable, Sendable, Hashable {
    public let why: String
    public let contentType: String
    public let bytes: String
    public let text: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "contentType", "bytes", "text"], in: "ProtocolData.TextDecodeCasesText")
      self.why = try c.value("why")
      self.contentType = try c.value("contentType")
      self.bytes = try c.value("bytes")
      self.text = try c.value("text")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.contentType, as: "contentType")
      try c.encode(self.bytes, as: "bytes")
      try c.encode(self.text, as: "text")
    }
  }
  /// `refused` of the model `text_decode_cases`.
  public struct TextDecodeCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let contentType: String
    public let bytes: String
    public let refused: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "contentType", "bytes", "refused"], in: "ProtocolData.TextDecodeCasesRefused")
      self.why = try c.value("why")
      self.contentType = try c.value("contentType")
      self.bytes = try c.value("bytes")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.contentType, as: "contentType")
      try c.encode(self.bytes, as: "bytes")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `cases_item` of the model `text_decode_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum TextDecodeCasesCasesItem: Codable, Sendable, Hashable {
    case text(TextDecodeCasesText)
    case refused(TextDecodeCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "contentType", "bytes", "text"],
          allowed: ["why", "contentType", "bytes", "text"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "contentType", "bytes", "refused"],
          allowed: ["why", "contentType", "bytes", "refused"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.TextDecodeCasesCasesItem", members: Self.members,
        variants: [
          ("text", { decoder in try Self.text(TextDecodeCasesText(from: decoder)) }),
          ("refused", { decoder in try Self.refused(TextDecodeCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .text(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `text_decode_cases` states it.
  public struct TextDecodeCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [TextDecodeCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.TextDecodeCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `every_byte` of the model `text_encoding_cases`.
  public struct TextEncodingCasesEveryByte: Codable, Sendable, Hashable {
    public let encoding: String
    public let labels: [String]
    public let everyByte: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["encoding", "labels", "everyByte"], in: "ProtocolData.TextEncodingCasesEveryByte")
      self.encoding = try c.value("encoding")
      self.labels = try c.value("labels")
      self.everyByte = try c.value("everyByte")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.encoding, as: "encoding")
      try c.encode(self.labels, as: "labels")
      try c.encode(self.everyByte, as: "everyByte")
    }
  }
  /// `bytes` of the model `text_encoding_cases`.
  public struct TextEncodingCasesBytes: Codable, Sendable, Hashable {
    public let encoding: String
    public let labels: [String]
    public let bytes: String
    public let text: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["encoding", "labels", "bytes", "text"], in: "ProtocolData.TextEncodingCasesBytes")
      self.encoding = try c.value("encoding")
      self.labels = try c.value("labels")
      self.bytes = try c.value("bytes")
      self.text = try c.value("text")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.encoding, as: "encoding")
      try c.encode(self.labels, as: "labels")
      try c.encode(self.bytes, as: "bytes")
      try c.encode(self.text, as: "text")
    }
  }
  /// `refused` of the model `text_encoding_cases`.
  public struct TextEncodingCasesRefused: Codable, Sendable, Hashable {
    public let encoding: String
    public let labels: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["encoding", "labels", "refused"], in: "ProtocolData.TextEncodingCasesRefused")
      self.encoding = try c.value("encoding")
      self.labels = try c.value("labels")
      try c.fixed("refused", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.encoding, as: "encoding")
      try c.encode(self.labels, as: "labels")
      try c.encode(true, as: "refused")
    }
  }
  /// `cases_item` of the model `text_encoding_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum TextEncodingCasesCasesItem: Codable, Sendable, Hashable {
    case everyByte(TextEncodingCasesEveryByte)
    case bytes(TextEncodingCasesBytes)
    case refused(TextEncodingCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["encoding", "labels", "everyByte"],
          allowed: ["encoding", "labels", "everyByte"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["encoding", "labels", "bytes", "text"],
          allowed: ["encoding", "labels", "bytes", "text"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["encoding", "labels", "refused"],
          allowed: ["encoding", "labels", "refused"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.TextEncodingCasesCasesItem", members: Self.members,
        variants: [
          (
            "everyByte",
            { decoder in try Self.everyByte(TextEncodingCasesEveryByte(from: decoder)) }
          ),
          ("bytes", { decoder in try Self.bytes(TextEncodingCasesBytes(from: decoder)) }),
          ("refused", { decoder in try Self.refused(TextEncodingCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .everyByte(let value): try value.encode(to: encoder)
      case .bytes(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `text_encoding_cases` states it.
  public struct TextEncodingCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [TextEncodingCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.TextEncodingCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `spans_item` of the model `text_offset_cases`.
  public struct TextOffsetCasesSpansItem: Codable, Sendable, Hashable {
    public let exact: String
    public let occurrence: Int
    public let start: Int
    public let end: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["exact", "occurrence", "start", "end"], in: "ProtocolData.TextOffsetCasesSpansItem")
      self.exact = try c.value("exact")
      self.occurrence = try c.value("occurrence")
      self.start = try c.value("start")
      self.end = try c.value("end")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.exact, as: "exact")
      try c.encode(self.occurrence, as: "occurrence")
      try c.encode(self.start, as: "start")
      try c.encode(self.end, as: "end")
    }
  }
  /// `cases_item` of the model `text_offset_cases`.
  public struct TextOffsetCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let codePoints: Int
    public let spans: [TextOffsetCasesSpansItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "text", "codePoints", "spans"], in: "ProtocolData.TextOffsetCasesCasesItem")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.codePoints = try c.value("codePoints")
      self.spans = try c.value("spans")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.codePoints, as: "codePoints")
      try c.encode(self.spans, as: "spans")
    }
  }
  /// The table, as its schema's model `text_offset_cases` states it.
  public struct TextOffsetCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [TextOffsetCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.TextOffsetCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `unpacked` of the model `text_unpack_cases`.
  public struct TextUnpackCasesUnpacked: Codable, Sendable, Hashable {
    public let why: String
    public let packed: String
    public let unpacked: JSONValue
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "packed", "unpacked"], in: "ProtocolData.TextUnpackCasesUnpacked")
      self.why = try c.value("why")
      self.packed = try c.value("packed")
      self.unpacked = try c.value("unpacked")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.packed, as: "packed")
      try c.encode(self.unpacked, as: "unpacked")
    }
  }
  /// `refused` of the model `text_unpack_cases`.
  public struct TextUnpackCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let packed: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "packed", "refused"], in: "ProtocolData.TextUnpackCasesRefused")
      self.why = try c.value("why")
      self.packed = try c.value("packed")
      try c.fixed("refused", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.packed, as: "packed")
      try c.encode(true, as: "refused")
    }
  }
  /// `cases_item` of the model `text_unpack_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum TextUnpackCasesCasesItem: Codable, Sendable, Hashable {
    case unpacked(TextUnpackCasesUnpacked)
    case refused(TextUnpackCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "packed", "unpacked"],
          allowed: ["why", "packed", "unpacked"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "packed", "refused"],
          allowed: ["why", "packed", "refused"],
          fixed: [.init(property: "refused", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.TextUnpackCasesCasesItem", members: Self.members,
        variants: [
          ("unpacked", { decoder in try Self.unpacked(TextUnpackCasesUnpacked(from: decoder)) }),
          ("refused", { decoder in try Self.refused(TextUnpackCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .unpacked(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `text_unpack_cases` states it.
  public struct TextUnpackCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [TextUnpackCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.TextUnpackCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `resources` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResources: Codable, Sendable, Hashable {
    public let indexes: [String: String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["distance", "indexes"], in: "ProtocolData.VectorsPayloadCasesResources")
      try c.fixed("distance", "Cosine")
      self.indexes = try c.value("indexes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("Cosine", as: "distance")
      try c.encode(self.indexes, as: "indexes")
    }
  }
  /// `declined` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesDeclined: Codable, Sendable, Hashable {
    public let indexes: [String: String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["distance", "size", "indexes"], in: "ProtocolData.VectorsPayloadCasesDeclined")
      try c.fixed("distance", "Dot")
      try c.fixed("size", 1)
      self.indexes = try c.value("indexes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("Dot", as: "distance")
      try c.encode(1, as: "size")
      try c.encode(self.indexes, as: "indexes")
    }
  }
  /// `collections` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesCollections: Codable, Sendable, Hashable {
    public let resources: VectorsPayloadCasesResources
    public let annotations: VectorsPayloadCasesResources
    public let declined: VectorsPayloadCasesDeclined
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resources", "annotations", "declined"], in: "ProtocolData.VectorsPayloadCasesCollections")
      self.resources = try c.value("resources")
      self.annotations = try c.value("annotations")
      self.declined = try c.value("declined")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.declined, as: "declined")
    }
  }
  /// `chunks_item` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesChunksItem: Codable, Sendable, Hashable {
    public let index: Int
    public let text: String
    public let embedding: [Double]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["index", "text", "embedding"], in: "ProtocolData.VectorsPayloadCasesChunksItem")
      self.index = try c.value("index")
      self.text = try c.value("text")
      self.embedding = try c.value("embedding")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.index, as: "index")
      try c.encode(self.text, as: "text")
      try c.encode(self.embedding, as: "embedding")
    }
  }
  /// `payload` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesPayload: Codable, Sendable, Hashable {
    public let resourceId: String
    public let chunkIndex: Int
    public let text: String
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "resourceId", "chunkIndex", "text", "contentChecksum", "anchoredTextChecksum",
          "mediaType", "entityTypes", "machineRead",
        ], in: "ProtocolData.VectorsPayloadCasesPayload")
      self.resourceId = try c.value("resourceId")
      self.chunkIndex = try c.value("chunkIndex")
      self.text = try c.value("text")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.chunkIndex, as: "chunkIndex")
      try c.encode(self.text, as: "text")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `result` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResult: Codable, Sendable, Hashable {
    public let score: Double
    public let resourceId: String
    public let text: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["score", "resourceId", "text", "entityTypes", "machineRead"],
        in: "ProtocolData.VectorsPayloadCasesResult")
      self.score = try c.value("score")
      self.resourceId = try c.value("resourceId")
      self.text = try c.value("text")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.score, as: "score")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.text, as: "text")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `points_item` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesPointsItem: Codable, Sendable, Hashable {
    public let qdrantId: String
    public let payload: VectorsPayloadCasesPayload
    public let result: VectorsPayloadCasesResult
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["qdrantId", "payload", "result"], in: "ProtocolData.VectorsPayloadCasesPointsItem")
      self.qdrantId = try c.value("qdrantId")
      self.payload = try c.value("payload")
      self.result = try c.value("result")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.qdrantId, as: "qdrantId")
      try c.encode(self.payload, as: "payload")
      try c.encode(self.result, as: "result")
    }
  }
  /// `stamp_` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesStamp: Codable, Sendable, Hashable {
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["contentChecksum", "anchoredTextChecksum", "mediaType", "entityTypes", "machineRead"],
        in: "ProtocolData.VectorsPayloadCasesStamp")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `resource_stored_resource_stored` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResourceStoredResourceStored: Codable, Sendable, Hashable {
    public let resourceId: String
    public let chunks: [VectorsPayloadCasesChunksItem]
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let entityTypes: [String]
    public let machineRead: Bool?
    public let points: [VectorsPayloadCasesPointsItem]
    public let stamp: VectorsPayloadCasesStamp
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "resourceId", "chunks", "contentChecksum", "anchoredTextChecksum", "mediaType",
          "entityTypes", "machineRead", "points", "stamp",
        ], in: "ProtocolData.VectorsPayloadCasesResourceStoredResourceStored")
      self.resourceId = try c.value("resourceId")
      self.chunks = try c.value("chunks")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.ifPresent("machineRead")
      self.points = try c.value("points")
      self.stamp = try c.value("stamp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.chunks, as: "chunks")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.machineRead, as: "machineRead")
      try c.encode(self.points, as: "points")
      try c.encode(self.stamp, as: "stamp")
    }
  }
  /// `resource_stored` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResourceStored: Codable, Sendable, Hashable {
    public let why: String
    public let resourceStored: VectorsPayloadCasesResourceStoredResourceStored
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "resourceStored"], in: "ProtocolData.VectorsPayloadCasesResourceStored")
      self.why = try c.value("why")
      self.resourceStored = try c.value("resourceStored")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resourceStored, as: "resourceStored")
    }
  }
  /// `motivation` of the model `vectors_payload_cases`.
  public enum VectorsPayloadCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `point_payload` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesPointPayload: Codable, Sendable, Hashable {
    public let annotationId: String
    public let resourceId: String
    public let motivation: VectorsPayloadCasesMotivation
    public let entityTypes: [String]
    public let text: String
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["annotationId", "resourceId", "motivation", "entityTypes", "text", "machineRead"],
        in: "ProtocolData.VectorsPayloadCasesPointPayload")
      self.annotationId = try c.value("annotationId")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.entityTypes = try c.value("entityTypes")
      self.text = try c.value("text")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.annotationId, as: "annotationId")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.text, as: "text")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `point_result` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesPointResult: Codable, Sendable, Hashable {
    public let score: Double
    public let resourceId: String
    public let annotationId: String
    public let text: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["score", "resourceId", "annotationId", "text", "entityTypes", "machineRead"],
        in: "ProtocolData.VectorsPayloadCasesPointResult")
      self.score = try c.value("score")
      self.resourceId = try c.value("resourceId")
      self.annotationId = try c.value("annotationId")
      self.text = try c.value("text")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.score, as: "score")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.annotationId, as: "annotationId")
      try c.encode(self.text, as: "text")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `point` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesPoint: Codable, Sendable, Hashable {
    public let qdrantId: String
    public let payload: VectorsPayloadCasesPointPayload
    public let result: VectorsPayloadCasesPointResult
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["qdrantId", "payload", "result"], in: "ProtocolData.VectorsPayloadCasesPoint")
      self.qdrantId = try c.value("qdrantId")
      self.payload = try c.value("payload")
      self.result = try c.value("result")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.qdrantId, as: "qdrantId")
      try c.encode(self.payload, as: "payload")
      try c.encode(self.result, as: "result")
    }
  }
  /// `annotation_stored_annotation_stored` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesAnnotationStoredAnnotationStored: Codable, Sendable, Hashable {
    public let annotationId: String
    public let resourceId: String
    public let motivation: VectorsPayloadCasesMotivation
    public let entityTypes: [String]
    public let text: String
    public let embedding: [Double]
    public let machineRead: Bool?
    public let point: VectorsPayloadCasesPoint
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding",
          "machineRead", "point",
        ], in: "ProtocolData.VectorsPayloadCasesAnnotationStoredAnnotationStored")
      self.annotationId = try c.value("annotationId")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.entityTypes = try c.value("entityTypes")
      self.text = try c.value("text")
      self.embedding = try c.value("embedding")
      self.machineRead = try c.ifPresent("machineRead")
      self.point = try c.value("point")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.annotationId, as: "annotationId")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.text, as: "text")
      try c.encode(self.embedding, as: "embedding")
      try c.encodeIfPresent(self.machineRead, as: "machineRead")
      try c.encode(self.point, as: "point")
    }
  }
  /// `annotation_stored` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesAnnotationStored: Codable, Sendable, Hashable {
    public let why: String
    public let annotationStored: VectorsPayloadCasesAnnotationStoredAnnotationStored
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "annotationStored"], in: "ProtocolData.VectorsPayloadCasesAnnotationStored")
      self.why = try c.value("why")
      self.annotationStored = try c.value("annotationStored")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.annotationStored, as: "annotationStored")
    }
  }
  /// `decline_stored_point_payload` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesDeclineStoredPointPayload: Codable, Sendable, Hashable {
    public let resourceId: String
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let reason: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "contentChecksum", "anchoredTextChecksum", "mediaType", "reason"],
        in: "ProtocolData.VectorsPayloadCasesDeclineStoredPointPayload")
      self.resourceId = try c.value("resourceId")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.reason = try c.value("reason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.reason, as: "reason")
    }
  }
  /// `decline_stored_point` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesDeclineStoredPoint: Codable, Sendable, Hashable {
    public let qdrantId: String
    public let payload: VectorsPayloadCasesDeclineStoredPointPayload
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["qdrantId", "payload"], in: "ProtocolData.VectorsPayloadCasesDeclineStoredPoint")
      self.qdrantId = try c.value("qdrantId")
      self.payload = try c.value("payload")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.qdrantId, as: "qdrantId")
      try c.encode(self.payload, as: "payload")
    }
  }
  /// `decline_stored_decline_stored` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesDeclineStoredDeclineStored: Codable, Sendable, Hashable {
    public let resourceId: String
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let reason: String
    public let point: VectorsPayloadCasesDeclineStoredPoint
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "contentChecksum", "anchoredTextChecksum", "mediaType", "reason", "point"],
        in: "ProtocolData.VectorsPayloadCasesDeclineStoredDeclineStored")
      self.resourceId = try c.value("resourceId")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.reason = try c.value("reason")
      self.point = try c.value("point")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.reason, as: "reason")
      try c.encode(self.point, as: "point")
    }
  }
  /// `decline_stored` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesDeclineStored: Codable, Sendable, Hashable {
    public let why: String
    public let declineStored: VectorsPayloadCasesDeclineStoredDeclineStored
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "declineStored"], in: "ProtocolData.VectorsPayloadCasesDeclineStored")
      self.why = try c.value("why")
      self.declineStored = try c.value("declineStored")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.declineStored, as: "declineStored")
    }
  }
  /// `stamp_read_payload` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesStampReadPayload: Codable, Sendable, Hashable {
    public let resourceId: String?
    public let chunkIndex: Int
    public let text: String
    public let contentChecksum: String?
    public let anchoredTextChecksum: String?
    public let mediaType: String?
    public let entityTypes: [String]?
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "resourceId", "chunkIndex", "text", "contentChecksum", "anchoredTextChecksum",
          "mediaType", "entityTypes", "machineRead",
        ], in: "ProtocolData.VectorsPayloadCasesStampReadPayload")
      self.resourceId = try c.ifPresent("resourceId")
      self.chunkIndex = try c.value("chunkIndex")
      self.text = try c.value("text")
      self.contentChecksum = try c.ifPresent("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.ifPresent("mediaType")
      self.entityTypes = try c.ifPresent("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
      try c.encode(self.chunkIndex, as: "chunkIndex")
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encodeIfPresent(self.mediaType, as: "mediaType")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `stamp_read_stamp` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesStampReadStamp: Codable, Sendable, Hashable {
    public let contentChecksum: String?
    public let anchoredTextChecksum: String?
    public let mediaType: String?
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["contentChecksum", "anchoredTextChecksum", "mediaType", "entityTypes", "machineRead"],
        in: "ProtocolData.VectorsPayloadCasesStampReadStamp")
      self.contentChecksum = try c.ifPresent("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.ifPresent("mediaType")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encodeIfPresent(self.mediaType, as: "mediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `stamp_read_stamp_read` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesStampReadStampRead: Codable, Sendable, Hashable {
    public let payload: VectorsPayloadCasesStampReadPayload
    public let stamp: VectorsPayloadCasesStampReadStamp?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["payload", "stamp"], in: "ProtocolData.VectorsPayloadCasesStampReadStampRead")
      self.payload = try c.value("payload")
      self.stamp = try c.ifPresent("stamp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.payload, as: "payload")
      try c.encodeIfPresent(self.stamp, as: "stamp")
    }
  }
  /// `stamp_read` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesStampRead: Codable, Sendable, Hashable {
    public let why: String
    public let stampRead: VectorsPayloadCasesStampReadStampRead
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "stampRead"], in: "ProtocolData.VectorsPayloadCasesStampRead")
      self.why = try c.value("why")
      self.stampRead = try c.value("stampRead")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.stampRead, as: "stampRead")
    }
  }
  /// `annotation_stamp_read_payload` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesAnnotationStampReadPayload: Codable, Sendable, Hashable {
    public let annotationId: String?
    public let resourceId: String?
    public let motivation: VectorsPayloadCasesMotivation
    public let entityTypes: [String]?
    public let text: String
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["annotationId", "resourceId", "motivation", "entityTypes", "text", "machineRead"],
        in: "ProtocolData.VectorsPayloadCasesAnnotationStampReadPayload")
      self.annotationId = try c.ifPresent("annotationId")
      self.resourceId = try c.ifPresent("resourceId")
      self.motivation = try c.value("motivation")
      self.entityTypes = try c.ifPresent("entityTypes")
      self.text = try c.value("text")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.annotationId, as: "annotationId")
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
      try c.encode(self.text, as: "text")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `annotation_stamp_read_stamp` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesAnnotationStampReadStamp: Codable, Sendable, Hashable {
    public let resourceId: String?
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "entityTypes"],
        in: "ProtocolData.VectorsPayloadCasesAnnotationStampReadStamp")
      self.resourceId = try c.ifPresent("resourceId")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `annotation_stamp_read_annotation_stamp_read` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesAnnotationStampReadAnnotationStampRead: Codable, Sendable,
    Hashable
  {
    public let payload: VectorsPayloadCasesAnnotationStampReadPayload
    public let stamp: VectorsPayloadCasesAnnotationStampReadStamp?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["payload", "stamp"],
        in: "ProtocolData.VectorsPayloadCasesAnnotationStampReadAnnotationStampRead")
      self.payload = try c.value("payload")
      self.stamp = try c.ifPresent("stamp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.payload, as: "payload")
      try c.encodeIfPresent(self.stamp, as: "stamp")
    }
  }
  /// `annotation_stamp_read` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesAnnotationStampRead: Codable, Sendable, Hashable {
    public let why: String
    public let annotationStampRead: VectorsPayloadCasesAnnotationStampReadAnnotationStampRead
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "annotationStampRead"], in: "ProtocolData.VectorsPayloadCasesAnnotationStampRead")
      self.why = try c.value("why")
      self.annotationStampRead = try c.value("annotationStampRead")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.annotationStampRead, as: "annotationStampRead")
    }
  }
  /// `collection` of the model `vectors_payload_cases`.
  public enum VectorsPayloadCasesCollection: String, Codable, Sendable, CaseIterable {
    case resources = "resources"
    case annotations = "annotations"
  }
  /// `result_read_payload` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResultReadPayload: Codable, Sendable, Hashable {
    public let resourceId: String
    public let chunkIndex: Int?
    public let text: String
    public let contentChecksum: String?
    public let anchoredTextChecksum: String?
    public let mediaType: String?
    public let entityTypes: [String]
    public let annotationId: String?
    public let motivation: VectorsPayloadCasesMotivation?
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "resourceId", "chunkIndex", "text", "contentChecksum", "anchoredTextChecksum",
          "mediaType", "entityTypes", "annotationId", "motivation", "machineRead",
        ], in: "ProtocolData.VectorsPayloadCasesResultReadPayload")
      self.resourceId = try c.value("resourceId")
      self.chunkIndex = try c.ifPresent("chunkIndex")
      self.text = try c.value("text")
      self.contentChecksum = try c.ifPresent("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.ifPresent("mediaType")
      self.entityTypes = try c.value("entityTypes")
      self.annotationId = try c.ifPresent("annotationId")
      self.motivation = try c.ifPresent("motivation")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.chunkIndex, as: "chunkIndex")
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encodeIfPresent(self.mediaType, as: "mediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.annotationId, as: "annotationId")
      try c.encodeIfPresent(self.motivation, as: "motivation")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `result_read_result` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResultReadResult: Codable, Sendable, Hashable {
    public let score: Double
    public let resourceId: String
    public let text: String
    public let entityTypes: [String]
    public let annotationId: String?
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["score", "resourceId", "text", "entityTypes", "annotationId", "machineRead"],
        in: "ProtocolData.VectorsPayloadCasesResultReadResult")
      self.score = try c.value("score")
      self.resourceId = try c.value("resourceId")
      self.text = try c.value("text")
      self.entityTypes = try c.value("entityTypes")
      self.annotationId = try c.ifPresent("annotationId")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.score, as: "score")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.text, as: "text")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.annotationId, as: "annotationId")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `result_read_result_read` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResultReadResultRead: Codable, Sendable, Hashable {
    public let collection: VectorsPayloadCasesCollection
    public let payload: VectorsPayloadCasesResultReadPayload
    public let score: Double
    public let result: VectorsPayloadCasesResultReadResult
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["collection", "payload", "score", "result"],
        in: "ProtocolData.VectorsPayloadCasesResultReadResultRead")
      self.collection = try c.value("collection")
      self.payload = try c.value("payload")
      self.score = try c.value("score")
      self.result = try c.value("result")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.collection, as: "collection")
      try c.encode(self.payload, as: "payload")
      try c.encode(self.score, as: "score")
      try c.encode(self.result, as: "result")
    }
  }
  /// `result_read` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesResultRead: Codable, Sendable, Hashable {
    public let why: String
    public let resultRead: VectorsPayloadCasesResultReadResultRead
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "resultRead"], in: "ProtocolData.VectorsPayloadCasesResultRead")
      self.why = try c.value("why")
      self.resultRead = try c.value("resultRead")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.resultRead, as: "resultRead")
    }
  }
  /// `names` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesNames: Codable, Sendable, Hashable {
    public let resources: String
    public let annotations: String
    public let declined: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resources", "annotations", "declined"], in: "ProtocolData.VectorsPayloadCasesNames")
      self.resources = try c.value("resources")
      self.annotations = try c.value("annotations")
      self.declined = try c.value("declined")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.declined, as: "declined")
    }
  }
  /// `collections_named_collections_named` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesCollectionsNamedCollectionsNamed: Codable, Sendable, Hashable {
    public let kb: String
    public let names: VectorsPayloadCasesNames
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kb", "names"], in: "ProtocolData.VectorsPayloadCasesCollectionsNamedCollectionsNamed")
      self.kb = try c.value("kb")
      self.names = try c.value("names")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.kb, as: "kb")
      try c.encode(self.names, as: "names")
    }
  }
  /// `collections_named` of the model `vectors_payload_cases`.
  public struct VectorsPayloadCasesCollectionsNamed: Codable, Sendable, Hashable {
    public let why: String
    public let collectionsNamed: VectorsPayloadCasesCollectionsNamedCollectionsNamed
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "collectionsNamed"], in: "ProtocolData.VectorsPayloadCasesCollectionsNamed")
      self.why = try c.value("why")
      self.collectionsNamed = try c.value("collectionsNamed")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.collectionsNamed, as: "collectionsNamed")
    }
  }
  /// `cases_item` of the model `vectors_payload_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum VectorsPayloadCasesCasesItem: Codable, Sendable, Hashable {
    case resourceStored(VectorsPayloadCasesResourceStored)
    case annotationStored(VectorsPayloadCasesAnnotationStored)
    case declineStored(VectorsPayloadCasesDeclineStored)
    case stampRead(VectorsPayloadCasesStampRead)
    case annotationStampRead(VectorsPayloadCasesAnnotationStampRead)
    case resultRead(VectorsPayloadCasesResultRead)
    case collectionsNamed(VectorsPayloadCasesCollectionsNamed)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "resourceStored"], allowed: ["why", "resourceStored"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "annotationStored"],
          allowed: ["why", "annotationStored"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "declineStored"], allowed: ["why", "declineStored"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "stampRead"], allowed: ["why", "stampRead"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "annotationStampRead"],
          allowed: ["why", "annotationStampRead"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "resultRead"], allowed: ["why", "resultRead"], fixed: [],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "collectionsNamed"],
          allowed: ["why", "collectionsNamed"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.VectorsPayloadCasesCasesItem", members: Self.members,
        variants: [
          (
            "resourceStored",
            { decoder in try Self.resourceStored(VectorsPayloadCasesResourceStored(from: decoder)) }
          ),
          (
            "annotationStored",
            { decoder in
              try Self.annotationStored(VectorsPayloadCasesAnnotationStored(from: decoder))
            }
          ),
          (
            "declineStored",
            { decoder in try Self.declineStored(VectorsPayloadCasesDeclineStored(from: decoder)) }
          ),
          (
            "stampRead",
            { decoder in try Self.stampRead(VectorsPayloadCasesStampRead(from: decoder)) }
          ),
          (
            "annotationStampRead",
            { decoder in
              try Self.annotationStampRead(VectorsPayloadCasesAnnotationStampRead(from: decoder))
            }
          ),
          (
            "resultRead",
            { decoder in try Self.resultRead(VectorsPayloadCasesResultRead(from: decoder)) }
          ),
          (
            "collectionsNamed",
            { decoder in
              try Self.collectionsNamed(VectorsPayloadCasesCollectionsNamed(from: decoder))
            }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resourceStored(let value): try value.encode(to: encoder)
      case .annotationStored(let value): try value.encode(to: encoder)
      case .declineStored(let value): try value.encode(to: encoder)
      case .stampRead(let value): try value.encode(to: encoder)
      case .annotationStampRead(let value): try value.encode(to: encoder)
      case .resultRead(let value): try value.encode(to: encoder)
      case .collectionsNamed(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `vectors_payload_cases` states it.
  public struct VectorsPayloadCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let collections: VectorsPayloadCasesCollections
    public let cases: [VectorsPayloadCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "collections", "cases"], in: "ProtocolData.VectorsPayloadCasesTable")
      self.comment = try c.value("$comment")
      self.collections = try c.value("collections")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.collections, as: "collections")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `chunks_item` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesChunksItem: Codable, Sendable, Hashable {
    public let index: Int
    public let text: String
    public let embedding: [Double]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["index", "text", "embedding"], in: "ProtocolData.VectorsStoreCasesChunksItem")
      self.index = try c.value("index")
      self.text = try c.value("text")
      self.embedding = try c.value("embedding")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.index, as: "index")
      try c.encode(self.text, as: "text")
      try c.encode(self.embedding, as: "embedding")
    }
  }
  /// `resource_put` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesResourcePut: Codable, Sendable, Hashable {
    public let resourceId: String
    public let chunks: [VectorsStoreCasesChunksItem]
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "write", "resourceId", "chunks", "contentChecksum", "anchoredTextChecksum", "mediaType",
          "entityTypes", "machineRead",
        ], in: "ProtocolData.VectorsStoreCasesResourcePut")
      try c.fixed("write", "resourcePut")
      self.resourceId = try c.value("resourceId")
      self.chunks = try c.value("chunks")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourcePut", as: "write")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.chunks, as: "chunks")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `motivation` of the model `vectors_store_cases`.
  public enum VectorsStoreCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `annotation_put` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationPut: Codable, Sendable, Hashable {
    public let annotationId: String
    public let resourceId: String
    public let motivation: VectorsStoreCasesMotivation
    public let entityTypes: [String]
    public let text: String
    public let embedding: [Double]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding",
          "machineRead",
        ], in: "ProtocolData.VectorsStoreCasesAnnotationPut")
      try c.fixed("write", "annotationPut")
      self.annotationId = try c.value("annotationId")
      self.resourceId = try c.value("resourceId")
      self.motivation = try c.value("motivation")
      self.entityTypes = try c.value("entityTypes")
      self.text = try c.value("text")
      self.embedding = try c.value("embedding")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationPut", as: "write")
      try c.encode(self.annotationId, as: "annotationId")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.entityTypes, as: "entityTypes")
      try c.encode(self.text, as: "text")
      try c.encode(self.embedding, as: "embedding")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `entity_types_rewritten` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesEntityTypesRewritten: Codable, Sendable, Hashable {
    public let resourceId: String
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "resourceId", "entityTypes"],
        in: "ProtocolData.VectorsStoreCasesEntityTypesRewritten")
      try c.fixed("write", "entityTypesRewritten")
      self.resourceId = try c.value("resourceId")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("entityTypesRewritten", as: "write")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `annotation_entity_types_rewritten` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationEntityTypesRewritten: Codable, Sendable, Hashable {
    public let annotationId: String
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "annotationId", "entityTypes"],
        in: "ProtocolData.VectorsStoreCasesAnnotationEntityTypesRewritten")
      try c.fixed("write", "annotationEntityTypesRewritten")
      self.annotationId = try c.value("annotationId")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationEntityTypesRewritten", as: "write")
      try c.encode(self.annotationId, as: "annotationId")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `resource_deleted` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesResourceDeleted: Codable, Sendable, Hashable {
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "resourceId"], in: "ProtocolData.VectorsStoreCasesResourceDeleted")
      try c.fixed("write", "resourceDeleted")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourceDeleted", as: "write")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// `annotation_deleted` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationDeleted: Codable, Sendable, Hashable {
    public let annotationId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "annotationId"], in: "ProtocolData.VectorsStoreCasesAnnotationDeleted")
      try c.fixed("write", "annotationDeleted")
      self.annotationId = try c.value("annotationId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationDeleted", as: "write")
      try c.encode(self.annotationId, as: "annotationId")
    }
  }
  /// `annotations_of_resource_deleted` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationsOfResourceDeleted: Codable, Sendable, Hashable {
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "resourceId"], in: "ProtocolData.VectorsStoreCasesAnnotationsOfResourceDeleted")
      try c.fixed("write", "annotationsOfResourceDeleted")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationsOfResourceDeleted", as: "write")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// `resource_declined` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesResourceDeclined: Codable, Sendable, Hashable {
    public let resourceId: String
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let reason: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["write", "resourceId", "contentChecksum", "anchoredTextChecksum", "mediaType", "reason"],
        in: "ProtocolData.VectorsStoreCasesResourceDeclined")
      try c.fixed("write", "resourceDeclined")
      self.resourceId = try c.value("resourceId")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.reason = try c.value("reason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourceDeclined", as: "write")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.reason, as: "reason")
    }
  }
  /// `made_anew` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesMadeAnew: Codable, Sendable, Hashable {
    public let stamp: [String: JSONValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["write", "stamp"], in: "ProtocolData.VectorsStoreCasesMadeAnew")
      try c.fixed("write", "madeAnew")
      self.stamp = try c.value("stamp")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("madeAnew", as: "write")
      try c.encode(self.stamp, as: "stamp")
    }
  }
  /// `writes_item` of the model `vectors_store_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum VectorsStoreCasesWritesItem: Codable, Sendable, Hashable {
    case resourcePut(VectorsStoreCasesResourcePut)
    case annotationPut(VectorsStoreCasesAnnotationPut)
    case entityTypesRewritten(VectorsStoreCasesEntityTypesRewritten)
    case annotationEntityTypesRewritten(VectorsStoreCasesAnnotationEntityTypesRewritten)
    case resourceDeleted(VectorsStoreCasesResourceDeleted)
    case annotationDeleted(VectorsStoreCasesAnnotationDeleted)
    case annotationsOfResourceDeleted(VectorsStoreCasesAnnotationsOfResourceDeleted)
    case resourceDeclined(VectorsStoreCasesResourceDeclined)
    case madeAnew(VectorsStoreCasesMadeAnew)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: [
            "write", "resourceId", "chunks", "contentChecksum", "mediaType", "entityTypes",
          ],
          allowed: [
            "write", "resourceId", "chunks", "contentChecksum", "anchoredTextChecksum", "mediaType",
            "entityTypes", "machineRead",
          ],
          fixed: [
            .init(property: "write", values: [.text("resourcePut")]),
            .init(property: "machineRead", values: [.boolean(true)]),
          ], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: [
            "write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding",
          ],
          allowed: [
            "write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding",
            "machineRead",
          ],
          fixed: [
            .init(property: "write", values: [.text("annotationPut")]),
            .init(property: "machineRead", values: [.boolean(true)]),
          ], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "resourceId", "entityTypes"],
          allowed: ["write", "resourceId", "entityTypes"],
          fixed: [.init(property: "write", values: [.text("entityTypesRewritten")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "annotationId", "entityTypes"],
          allowed: ["write", "annotationId", "entityTypes"],
          fixed: [.init(property: "write", values: [.text("annotationEntityTypesRewritten")])],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "resourceId"], allowed: ["write", "resourceId"],
          fixed: [.init(property: "write", values: [.text("resourceDeleted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "annotationId"], allowed: ["write", "annotationId"],
          fixed: [.init(property: "write", values: [.text("annotationDeleted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "resourceId"], allowed: ["write", "resourceId"],
          fixed: [.init(property: "write", values: [.text("annotationsOfResourceDeleted")])],
          values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["write", "resourceId", "contentChecksum", "mediaType", "reason"],
          allowed: [
            "write", "resourceId", "contentChecksum", "anchoredTextChecksum", "mediaType", "reason",
          ], fixed: [.init(property: "write", values: [.text("resourceDeclined")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["write", "stamp"], allowed: ["write", "stamp"],
          fixed: [.init(property: "write", values: [.text("madeAnew")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.VectorsStoreCasesWritesItem", members: Self.members,
        variants: [
          (
            "resourcePut",
            { decoder in try Self.resourcePut(VectorsStoreCasesResourcePut(from: decoder)) }
          ),
          (
            "annotationPut",
            { decoder in try Self.annotationPut(VectorsStoreCasesAnnotationPut(from: decoder)) }
          ),
          (
            "entityTypesRewritten",
            { decoder in
              try Self.entityTypesRewritten(VectorsStoreCasesEntityTypesRewritten(from: decoder))
            }
          ),
          (
            "annotationEntityTypesRewritten",
            { decoder in
              try Self.annotationEntityTypesRewritten(
                VectorsStoreCasesAnnotationEntityTypesRewritten(from: decoder))
            }
          ),
          (
            "resourceDeleted",
            { decoder in try Self.resourceDeleted(VectorsStoreCasesResourceDeleted(from: decoder)) }
          ),
          (
            "annotationDeleted",
            { decoder in
              try Self.annotationDeleted(VectorsStoreCasesAnnotationDeleted(from: decoder))
            }
          ),
          (
            "annotationsOfResourceDeleted",
            { decoder in
              try Self.annotationsOfResourceDeleted(
                VectorsStoreCasesAnnotationsOfResourceDeleted(from: decoder))
            }
          ),
          (
            "resourceDeclined",
            { decoder in try Self.resourceDeclined(VectorsStoreCasesResourceDeclined(from: decoder))
            }
          ),
          ("madeAnew", { decoder in try Self.madeAnew(VectorsStoreCasesMadeAnew(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resourcePut(let value): try value.encode(to: encoder)
      case .annotationPut(let value): try value.encode(to: encoder)
      case .entityTypesRewritten(let value): try value.encode(to: encoder)
      case .annotationEntityTypesRewritten(let value): try value.encode(to: encoder)
      case .resourceDeleted(let value): try value.encode(to: encoder)
      case .annotationDeleted(let value): try value.encode(to: encoder)
      case .annotationsOfResourceDeleted(let value): try value.encode(to: encoder)
      case .resourceDeclined(let value): try value.encode(to: encoder)
      case .madeAnew(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `filter` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesFilter: Codable, Sendable, Hashable {
    public let entityTypes: [String]?
    public let excludeEntityTypes: [String]?
    public let resourceId: String?
    public let excludeResourceId: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["entityTypes", "excludeEntityTypes", "resourceId", "excludeResourceId"],
        in: "ProtocolData.VectorsStoreCasesFilter")
      self.entityTypes = try c.ifPresent("entityTypes")
      self.excludeEntityTypes = try c.ifPresent("excludeEntityTypes")
      self.resourceId = try c.ifPresent("resourceId")
      self.excludeResourceId = try c.ifPresent("excludeResourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.excludeEntityTypes, as: "excludeEntityTypes")
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.excludeResourceId, as: "excludeResourceId")
    }
  }
  /// `answers_item` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnswersItem: Codable, Sendable, Hashable {
    public let score: Double
    public let resourceId: String
    public let text: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["score", "resourceId", "text", "entityTypes", "machineRead"],
        in: "ProtocolData.VectorsStoreCasesAnswersItem")
      self.score = try c.value("score")
      self.resourceId = try c.value("resourceId")
      self.text = try c.value("text")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.score, as: "score")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.text, as: "text")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `resources_searched` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesResourcesSearched: Codable, Sendable, Hashable {
    public let embedding: [Double]
    public let limit: Int
    public let scoreThreshold: Double?
    public let filter: VectorsStoreCasesFilter?
    public let answers: [VectorsStoreCasesAnswersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"],
        in: "ProtocolData.VectorsStoreCasesResourcesSearched")
      try c.fixed("read", "resourcesSearched")
      self.embedding = try c.value("embedding")
      self.limit = try c.value("limit")
      self.scoreThreshold = try c.ifPresent("scoreThreshold")
      self.filter = try c.ifPresent("filter")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("resourcesSearched", as: "read")
      try c.encode(self.embedding, as: "embedding")
      try c.encode(self.limit, as: "limit")
      try c.encodeIfPresent(self.scoreThreshold, as: "scoreThreshold")
      try c.encodeIfPresent(self.filter, as: "filter")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `annotations_searched_filter` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationsSearchedFilter: Codable, Sendable, Hashable {
    public let motivation: VectorsStoreCasesMotivation?
    public let entityTypes: [String]?
    public let excludeEntityTypes: [String]?
    public let resourceId: String?
    public let excludeResourceId: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["motivation", "entityTypes", "excludeEntityTypes", "resourceId", "excludeResourceId"],
        in: "ProtocolData.VectorsStoreCasesAnnotationsSearchedFilter")
      self.motivation = try c.ifPresent("motivation")
      self.entityTypes = try c.ifPresent("entityTypes")
      self.excludeEntityTypes = try c.ifPresent("excludeEntityTypes")
      self.resourceId = try c.ifPresent("resourceId")
      self.excludeResourceId = try c.ifPresent("excludeResourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.motivation, as: "motivation")
      try c.encodeIfPresent(self.entityTypes, as: "entityTypes")
      try c.encodeIfPresent(self.excludeEntityTypes, as: "excludeEntityTypes")
      try c.encodeIfPresent(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.excludeResourceId, as: "excludeResourceId")
    }
  }
  /// `annotations_searched_answers_item` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationsSearchedAnswersItem: Codable, Sendable, Hashable {
    public let score: Double
    public let resourceId: String
    public let annotationId: String
    public let text: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["score", "resourceId", "annotationId", "text", "entityTypes", "machineRead"],
        in: "ProtocolData.VectorsStoreCasesAnnotationsSearchedAnswersItem")
      self.score = try c.value("score")
      self.resourceId = try c.value("resourceId")
      self.annotationId = try c.value("annotationId")
      self.text = try c.value("text")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.score, as: "score")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.annotationId, as: "annotationId")
      try c.encode(self.text, as: "text")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `annotations_searched` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationsSearched: Codable, Sendable, Hashable {
    public let embedding: [Double]
    public let limit: Int
    public let scoreThreshold: Double?
    public let filter: VectorsStoreCasesAnnotationsSearchedFilter?
    public let answers: [VectorsStoreCasesAnnotationsSearchedAnswersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"],
        in: "ProtocolData.VectorsStoreCasesAnnotationsSearched")
      try c.fixed("read", "annotationsSearched")
      self.embedding = try c.value("embedding")
      self.limit = try c.value("limit")
      self.scoreThreshold = try c.ifPresent("scoreThreshold")
      self.filter = try c.ifPresent("filter")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationsSearched", as: "read")
      try c.encode(self.embedding, as: "embedding")
      try c.encode(self.limit, as: "limit")
      try c.encodeIfPresent(self.scoreThreshold, as: "scoreThreshold")
      try c.encodeIfPresent(self.filter, as: "filter")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `searched_by_resource` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesSearchedByResource: Codable, Sendable, Hashable {
    public let resourceId: String
    public let limit: Int
    public let scoreThreshold: Double?
    public let filter: VectorsStoreCasesFilter?
    public let answers: [VectorsStoreCasesAnswersItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "resourceId", "limit", "scoreThreshold", "filter", "answers"],
        in: "ProtocolData.VectorsStoreCasesSearchedByResource")
      try c.fixed("read", "searchedByResource")
      self.resourceId = try c.value("resourceId")
      self.limit = try c.value("limit")
      self.scoreThreshold = try c.ifPresent("scoreThreshold")
      self.filter = try c.ifPresent("filter")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("searchedByResource", as: "read")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.limit, as: "limit")
      try c.encodeIfPresent(self.scoreThreshold, as: "scoreThreshold")
      try c.encodeIfPresent(self.filter, as: "filter")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `counted` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesCounted: Codable, Sendable, Hashable {
    public let answers: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["read", "answers"], in: "ProtocolData.VectorsStoreCasesCounted")
      try c.fixed("read", "counted")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("counted", as: "read")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `answers_value` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnswersValue: Codable, Sendable, Hashable {
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let entityTypes: [String]
    public let machineRead: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["contentChecksum", "anchoredTextChecksum", "mediaType", "entityTypes", "machineRead"],
        in: "ProtocolData.VectorsStoreCasesAnswersValue")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.entityTypes = try c.value("entityTypes")
      self.machineRead = try c.statesFixed("machineRead", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.entityTypes, as: "entityTypes")
      if self.machineRead { try c.encode(true, as: "machineRead") }
    }
  }
  /// `stamps_listed` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesStampsListed: Codable, Sendable, Hashable {
    public let answers: [String: VectorsStoreCasesAnswersValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["read", "answers"], in: "ProtocolData.VectorsStoreCasesStampsListed")
      try c.fixed("read", "stampsListed")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("stampsListed", as: "read")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `stamp_read` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesStampRead: Codable, Sendable, Hashable {
    public let resourceId: String
    public let answers: VectorsStoreCasesAnswersValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "resourceId", "answers"], in: "ProtocolData.VectorsStoreCasesStampRead")
      try c.fixed("read", "stampRead")
      self.resourceId = try c.value("resourceId")
      self.answers = try c.ifPresent("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("stampRead", as: "read")
      try c.encode(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.answers, as: "answers")
    }
  }
  /// `annotation_stamps_listed_answers_value` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationStampsListedAnswersValue: Codable, Sendable, Hashable {
    public let resourceId: String
    public let entityTypes: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "entityTypes"],
        in: "ProtocolData.VectorsStoreCasesAnnotationStampsListedAnswersValue")
      self.resourceId = try c.value("resourceId")
      self.entityTypes = try c.value("entityTypes")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encode(self.entityTypes, as: "entityTypes")
    }
  }
  /// `annotation_stamps_listed` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesAnnotationStampsListed: Codable, Sendable, Hashable {
    public let answers: [String: VectorsStoreCasesAnnotationStampsListedAnswersValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["read", "answers"], in: "ProtocolData.VectorsStoreCasesAnnotationStampsListed")
      try c.fixed("read", "annotationStampsListed")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("annotationStampsListed", as: "read")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `declined_listed_answers_value` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesDeclinedListedAnswersValue: Codable, Sendable, Hashable {
    public let contentChecksum: String
    public let anchoredTextChecksum: String?
    public let mediaType: String
    public let reason: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["contentChecksum", "anchoredTextChecksum", "mediaType", "reason"],
        in: "ProtocolData.VectorsStoreCasesDeclinedListedAnswersValue")
      self.contentChecksum = try c.value("contentChecksum")
      self.anchoredTextChecksum = try c.ifPresent("anchoredTextChecksum")
      self.mediaType = try c.value("mediaType")
      self.reason = try c.value("reason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.contentChecksum, as: "contentChecksum")
      try c.encodeIfPresent(self.anchoredTextChecksum, as: "anchoredTextChecksum")
      try c.encode(self.mediaType, as: "mediaType")
      try c.encode(self.reason, as: "reason")
    }
  }
  /// `declined_listed` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesDeclinedListed: Codable, Sendable, Hashable {
    public let answers: [String: VectorsStoreCasesDeclinedListedAnswersValue]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["read", "answers"], in: "ProtocolData.VectorsStoreCasesDeclinedListed")
      try c.fixed("read", "declinedListed")
      self.answers = try c.value("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("declinedListed", as: "read")
      try c.encode(self.answers, as: "answers")
    }
  }
  /// `index_stamp_read` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesIndexStampRead: Codable, Sendable, Hashable {
    public let answers: [String: JSONValue]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["read", "answers"], in: "ProtocolData.VectorsStoreCasesIndexStampRead")
      try c.fixed("read", "indexStampRead")
      self.answers = try c.ifPresent("answers")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("indexStampRead", as: "read")
      try c.encodeIfPresent(self.answers, as: "answers")
    }
  }
  /// `reads_item` of the model `vectors_store_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum VectorsStoreCasesReadsItem: Codable, Sendable, Hashable {
    case resourcesSearched(VectorsStoreCasesResourcesSearched)
    case annotationsSearched(VectorsStoreCasesAnnotationsSearched)
    case searchedByResource(VectorsStoreCasesSearchedByResource)
    case counted(VectorsStoreCasesCounted)
    case stampsListed(VectorsStoreCasesStampsListed)
    case stampRead(VectorsStoreCasesStampRead)
    case annotationStampsListed(VectorsStoreCasesAnnotationStampsListed)
    case declinedListed(VectorsStoreCasesDeclinedListed)
    case indexStampRead(VectorsStoreCasesIndexStampRead)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["read", "embedding", "limit", "answers"],
          allowed: ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"],
          fixed: [.init(property: "read", values: [.text("resourcesSearched")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "embedding", "limit", "answers"],
          allowed: ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"],
          fixed: [.init(property: "read", values: [.text("annotationsSearched")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "resourceId", "limit", "answers"],
          allowed: ["read", "resourceId", "limit", "scoreThreshold", "filter", "answers"],
          fixed: [.init(property: "read", values: [.text("searchedByResource")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "answers"], allowed: ["read", "answers"],
          fixed: [.init(property: "read", values: [.text("counted")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "answers"], allowed: ["read", "answers"],
          fixed: [.init(property: "read", values: [.text("stampsListed")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "resourceId"],
          allowed: ["read", "resourceId", "answers"],
          fixed: [.init(property: "read", values: [.text("stampRead")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "answers"], allowed: ["read", "answers"],
          fixed: [.init(property: "read", values: [.text("annotationStampsListed")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read", "answers"], allowed: ["read", "answers"],
          fixed: [.init(property: "read", values: [.text("declinedListed")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["read"], allowed: ["read", "answers"],
          fixed: [.init(property: "read", values: [.text("indexStampRead")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.VectorsStoreCasesReadsItem", members: Self.members,
        variants: [
          (
            "resourcesSearched",
            { decoder in
              try Self.resourcesSearched(VectorsStoreCasesResourcesSearched(from: decoder))
            }
          ),
          (
            "annotationsSearched",
            { decoder in
              try Self.annotationsSearched(VectorsStoreCasesAnnotationsSearched(from: decoder))
            }
          ),
          (
            "searchedByResource",
            { decoder in
              try Self.searchedByResource(VectorsStoreCasesSearchedByResource(from: decoder))
            }
          ),
          ("counted", { decoder in try Self.counted(VectorsStoreCasesCounted(from: decoder)) }),
          (
            "stampsListed",
            { decoder in try Self.stampsListed(VectorsStoreCasesStampsListed(from: decoder)) }
          ),
          (
            "stampRead",
            { decoder in try Self.stampRead(VectorsStoreCasesStampRead(from: decoder)) }
          ),
          (
            "annotationStampsListed",
            { decoder in
              try Self.annotationStampsListed(
                VectorsStoreCasesAnnotationStampsListed(from: decoder))
            }
          ),
          (
            "declinedListed",
            { decoder in try Self.declinedListed(VectorsStoreCasesDeclinedListed(from: decoder)) }
          ),
          (
            "indexStampRead",
            { decoder in try Self.indexStampRead(VectorsStoreCasesIndexStampRead(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .resourcesSearched(let value): try value.encode(to: encoder)
      case .annotationsSearched(let value): try value.encode(to: encoder)
      case .searchedByResource(let value): try value.encode(to: encoder)
      case .counted(let value): try value.encode(to: encoder)
      case .stampsListed(let value): try value.encode(to: encoder)
      case .stampRead(let value): try value.encode(to: encoder)
      case .annotationStampsListed(let value): try value.encode(to: encoder)
      case .declinedListed(let value): try value.encode(to: encoder)
      case .indexStampRead(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `cases_item` of the model `vectors_store_cases`.
  public struct VectorsStoreCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let writes: [VectorsStoreCasesWritesItem]
    public let reads: [VectorsStoreCasesReadsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "writes", "reads"], in: "ProtocolData.VectorsStoreCasesCasesItem")
      self.why = try c.value("why")
      self.writes = try c.value("writes")
      self.reads = try c.value("reads")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.writes, as: "writes")
      try c.encode(self.reads, as: "reads")
    }
  }
  /// The table, as its schema's model `vectors_store_cases` states it.
  public struct VectorsStoreCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [VectorsStoreCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.VectorsStoreCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `smelter` of the model `vectors_token_cases`.
  public struct VectorsTokenCasesSmelter: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["access"], in: "ProtocolData.VectorsTokenCasesSmelter")
      try c.fixed("access", "m")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("m", as: "access")
    }
  }
  /// `access_item` of the model `vectors_token_cases`.
  public struct VectorsTokenCasesAccessItem: Codable, Sendable, Hashable {
    public let collection: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["collection", "access"], in: "ProtocolData.VectorsTokenCasesAccessItem")
      self.collection = try c.value("collection")
      try c.fixed("access", "r")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.collection, as: "collection")
      try c.encode("r", as: "access")
    }
  }
  /// `librarian` of the model `vectors_token_cases`.
  public struct VectorsTokenCasesLibrarian: Codable, Sendable, Hashable {
    public let access: [VectorsTokenCasesAccessItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["access"], in: "ProtocolData.VectorsTokenCasesLibrarian")
      self.access = try c.value("access")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.access, as: "access")
    }
  }
  /// `claims` of the model `vectors_token_cases`.
  public struct VectorsTokenCasesClaims: Codable, Sendable, Hashable {
    public let smelter: VectorsTokenCasesSmelter
    public let librarian: VectorsTokenCasesLibrarian
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["smelter", "librarian"], in: "ProtocolData.VectorsTokenCasesClaims")
      self.smelter = try c.value("smelter")
      self.librarian = try c.value("librarian")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.smelter, as: "smelter")
      try c.encode(self.librarian, as: "librarian")
    }
  }
  /// `cases_item` of the model `vectors_token_cases`.
  public struct VectorsTokenCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let kb: String
    public let claims: VectorsTokenCasesClaims
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["why", "kb", "claims"], in: "ProtocolData.VectorsTokenCasesCasesItem")
      self.why = try c.value("why")
      self.kb = try c.value("kb")
      self.claims = try c.value("claims")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.kb, as: "kb")
      try c.encode(self.claims, as: "claims")
    }
  }
  /// The table, as its schema's model `vectors_token_cases` states it.
  public struct VectorsTokenCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [VectorsTokenCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.VectorsTokenCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `turns_item` of the model `weaver_fold_cases`.
  public struct WeaverFoldCasesTurnsItem: Codable, Sendable, Hashable {
    public let turnId: String
    public let priorTurnId: String?
    public let resourceId: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["turnId", "priorTurnId", "resourceId"], in: "ProtocolData.WeaverFoldCasesTurnsItem")
      self.turnId = try c.value("turnId")
      self.priorTurnId = try c.ifPresent("priorTurnId")
      self.resourceId = try c.value("resourceId")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.turnId, as: "turnId")
      try c.encodeIfPresent(self.priorTurnId, as: "priorTurnId")
      try c.encode(self.resourceId, as: "resourceId")
    }
  }
  /// `conversations_item` of the model `weaver_fold_cases`.
  public struct WeaverFoldCasesConversationsItem: Codable, Sendable, Hashable {
    public let conversationId: String
    public let created: String
    public let turns: [WeaverFoldCasesTurnsItem]
    public let given: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["conversationId", "created", "turns", "given"],
        in: "ProtocolData.WeaverFoldCasesConversationsItem")
      self.conversationId = try c.value("conversationId")
      self.created = try c.value("created")
      self.turns = try c.value("turns")
      self.given = try c.value("given")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.conversationId, as: "conversationId")
      try c.encode(self.created, as: "created")
      try c.encode(self.turns, as: "turns")
      try c.encode(self.given, as: "given")
    }
  }
  /// `graph` of the model `weaver_fold_cases`.
  public struct WeaverFoldCasesGraph: Codable, Sendable, Hashable {
    public let resources: [JSONValue]
    public let annotations: [JSONValue]
    public let conversations: [WeaverFoldCasesConversationsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resources", "annotations", "conversations"], in: "ProtocolData.WeaverFoldCasesGraph")
      self.resources = try c.value("resources")
      self.annotations = try c.value("annotations")
      self.conversations = try c.value("conversations")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resources, as: "resources")
      try c.encode(self.annotations, as: "annotations")
      try c.encode(self.conversations, as: "conversations")
    }
  }
  /// `cases_item` of the model `weaver_fold_cases`.
  public struct WeaverFoldCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let history: [JSONValue]
    public let graph: WeaverFoldCasesGraph
    public let applied: [String: Int]
    public let refused: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "history", "graph", "applied", "refused"],
        in: "ProtocolData.WeaverFoldCasesCasesItem")
      self.why = try c.value("why")
      self.history = try c.value("history")
      self.graph = try c.value("graph")
      self.applied = try c.value("applied")
      self.refused = try c.ifPresent("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.history, as: "history")
      try c.encode(self.graph, as: "graph")
      try c.encode(self.applied, as: "applied")
      try c.encodeIfPresent(self.refused, as: "refused")
    }
  }
  /// The table, as its schema's model `weaver_fold_cases` states it.
  public struct WeaverFoldCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [WeaverFoldCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.WeaverFoldCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `sizing` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesSizing: Codable, Sendable, Hashable {
    public let growBelow: Double
    public let shrinkAbove: Double
    public let growFactor: Double
    public let shrinkFactor: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["growBelow", "shrinkAbove", "growFactor", "shrinkFactor"],
        in: "ProtocolData.WorkerChunkPlanCasesSizing")
      self.growBelow = try c.value("growBelow")
      self.shrinkAbove = try c.value("shrinkAbove")
      self.growFactor = try c.value("growFactor")
      self.shrinkFactor = try c.value("shrinkFactor")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.growBelow, as: "growBelow")
      try c.encode(self.shrinkAbove, as: "shrinkAbove")
      try c.encode(self.growFactor, as: "growFactor")
      try c.encode(self.shrinkFactor, as: "shrinkFactor")
    }
  }
  /// `limits` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesLimits: Codable, Sendable, Hashable {
    public let contextTokens: Int
    public let maxOutputTokens: Int
    public let outputTokensPerHour: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["contextTokens", "maxOutputTokens", "outputTokensPerHour"],
        in: "ProtocolData.WorkerChunkPlanCasesLimits")
      self.contextTokens = try c.value("contextTokens")
      self.maxOutputTokens = try c.value("maxOutputTokens")
      self.outputTokensPerHour = try c.ifPresent("outputTokensPerHour")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.contextTokens, as: "contextTokens")
      try c.encode(self.maxOutputTokens, as: "maxOutputTokens")
      try c.encodeIfPresent(self.outputTokensPerHour, as: "outputTokensPerHour")
    }
  }
  /// `budget_budget` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesBudgetBudget: Codable, Sendable, Hashable {
    public let size: Int
    public let overlap: Int
    public let floor: Int
    public let ceiling: Int
    public let outputBudget: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["size", "overlap", "floor", "ceiling", "outputBudget"],
        in: "ProtocolData.WorkerChunkPlanCasesBudgetBudget")
      self.size = try c.value("size")
      self.overlap = try c.value("overlap")
      self.floor = try c.value("floor")
      self.ceiling = try c.value("ceiling")
      self.outputBudget = try c.value("outputBudget")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.size, as: "size")
      try c.encode(self.overlap, as: "overlap")
      try c.encode(self.floor, as: "floor")
      try c.encode(self.ceiling, as: "ceiling")
      try c.encode(self.outputBudget, as: "outputBudget")
    }
  }
  /// `budget` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesBudget: Codable, Sendable, Hashable {
    public let why: String
    public let limits: WorkerChunkPlanCasesLimits
    public let scaffoldTokens: Int
    public let typesPerCall: Int
    public let budget: WorkerChunkPlanCasesBudgetBudget
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"],
        in: "ProtocolData.WorkerChunkPlanCasesBudget")
      try c.fixed("kind", "budget")
      self.why = try c.value("why")
      self.limits = try c.value("limits")
      self.scaffoldTokens = try c.value("scaffoldTokens")
      self.typesPerCall = try c.value("typesPerCall")
      self.budget = try c.value("budget")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("budget", as: "kind")
      try c.encode(self.why, as: "why")
      try c.encode(self.limits, as: "limits")
      try c.encode(self.scaffoldTokens, as: "scaffoldTokens")
      try c.encode(self.typesPerCall, as: "typesPerCall")
      try c.encode(self.budget, as: "budget")
    }
  }
  /// `worker_failure_class_cases_status` of the model `worker_chunk_plan_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerChunkPlanCasesWorkerFailureClassCasesStatus: Codable, Sendable,
    Hashable
  {
    case integer(Int)
    case string(String)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .integer, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerChunkPlanCasesWorkerFailureClassCasesStatus",
        members: Self.members,
        variants: [
          ("integer", { decoder in try Self.integer(Int(from: decoder)) }),
          ("string", { decoder in try Self.string(String(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .integer(let value): try value.encode(to: encoder)
      case .string(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `worker_failure_class_cases_verdict` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesWorkerFailureClassCasesVerdict: Codable, Sendable, Hashable {
    public let found: Int
    public let counted: Int
    public let pieceChars: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["found", "counted", "pieceChars"],
        in: "ProtocolData.WorkerChunkPlanCasesWorkerFailureClassCasesVerdict")
      self.found = try c.value("found")
      self.counted = try c.value("counted")
      self.pieceChars = try c.value("pieceChars")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.found, as: "found")
      try c.encode(self.counted, as: "counted")
      try c.encode(self.pieceChars, as: "pieceChars")
    }
  }
  /// `worker_failure_class_cases_failure` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesWorkerFailureClassCasesFailure: Codable, Sendable, Hashable {
    public let name: String?
    public let stopReason: String?
    public let aborted: Bool
    public let status: WorkerChunkPlanCasesWorkerFailureClassCasesStatus?
    public let salvage: [String]?
    public let verdict: WorkerChunkPlanCasesWorkerFailureClassCasesVerdict?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "stopReason", "aborted", "status", "salvage", "verdict"],
        in: "ProtocolData.WorkerChunkPlanCasesWorkerFailureClassCasesFailure")
      self.name = try c.ifPresent("name")
      self.stopReason = try c.ifPresent("stopReason")
      self.aborted = try c.statesFixed("aborted", true)
      self.status = try c.ifPresent("status")
      self.salvage = try c.ifPresent("salvage")
      self.verdict = try c.ifPresent("verdict")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.name, as: "name")
      try c.encodeIfPresent(self.stopReason, as: "stopReason")
      if self.aborted { try c.encode(true, as: "aborted") }
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.salvage, as: "salvage")
      try c.encodeIfPresent(self.verdict, as: "verdict")
    }
  }
  /// `refused` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let limits: WorkerChunkPlanCasesLimits
    public let scaffoldTokens: Int
    public let typesPerCall: Int
    public let refused: WorkerChunkPlanCasesWorkerFailureClassCasesFailure
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"],
        in: "ProtocolData.WorkerChunkPlanCasesRefused")
      try c.fixed("kind", "budget")
      self.why = try c.value("why")
      self.limits = try c.value("limits")
      self.scaffoldTokens = try c.value("scaffoldTokens")
      self.typesPerCall = try c.value("typesPerCall")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("budget", as: "kind")
      try c.encode(self.why, as: "why")
      try c.encode(self.limits, as: "limits")
      try c.encode(self.scaffoldTokens, as: "scaffoldTokens")
      try c.encode(self.typesPerCall, as: "typesPerCall")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `recovered` of the model `worker_chunk_plan_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerChunkPlanCasesRecovered: Codable, Sendable, Hashable {
    case integer(Int)
    case string
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .integer, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: [.text("uncut")])
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerChunkPlanCasesRecovered", members: Self.members,
        variants: [
          ("integer", { decoder in try Self.integer(Int(from: decoder)) }),
          ("string", { _ in Self.string }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .integer(let value): try value.encode(to: encoder)
      case .string:
        var c = encoder.singleValueContainer()
        try c.encode("uncut")
      }
    }
  }
  /// `outcome` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesOutcome: Codable, Sendable, Hashable {
    public let recovered: WorkerChunkPlanCasesRecovered?
    public let outputTokens: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["recovered", "outputTokens"], in: "ProtocolData.WorkerChunkPlanCasesOutcome")
      self.recovered = try c.ifPresent("recovered")
      self.outputTokens = try c.ifPresent("outputTokens")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.recovered, as: "recovered")
      try c.encodeIfPresent(self.outputTokens, as: "outputTokens")
    }
  }
  /// `bounds` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesBounds: Codable, Sendable, Hashable {
    public let floor: Int
    public let ceiling: Int
    public let outputBudget: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["floor", "ceiling", "outputBudget"], in: "ProtocolData.WorkerChunkPlanCasesBounds")
      self.floor = try c.value("floor")
      self.ceiling = try c.value("ceiling")
      self.outputBudget = try c.value("outputBudget")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.floor, as: "floor")
      try c.encode(self.ceiling, as: "ceiling")
      try c.encode(self.outputBudget, as: "outputBudget")
    }
  }
  /// `next_size` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesNextSize: Codable, Sendable, Hashable {
    public let why: String
    public let size: Int
    public let outcome: WorkerChunkPlanCasesOutcome
    public let bounds: WorkerChunkPlanCasesBounds
    public let nextSize: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "why", "size", "outcome", "bounds", "nextSize"],
        in: "ProtocolData.WorkerChunkPlanCasesNextSize")
      try c.fixed("kind", "step")
      self.why = try c.value("why")
      self.size = try c.value("size")
      self.outcome = try c.value("outcome")
      self.bounds = try c.value("bounds")
      self.nextSize = try c.value("nextSize")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("step", as: "kind")
      try c.encode(self.why, as: "why")
      try c.encode(self.size, as: "size")
      try c.encode(self.outcome, as: "outcome")
      try c.encode(self.bounds, as: "bounds")
      try c.encode(self.nextSize, as: "nextSize")
    }
  }
  /// `outcomes_item` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesOutcomesItem: Codable, Sendable, Hashable {
    public let recovered: WorkerChunkPlanCasesRecovered?
    public let outputTokens: Int?
    public let fails: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["recovered", "outputTokens", "fails"], in: "ProtocolData.WorkerChunkPlanCasesOutcomesItem")
      self.recovered = try c.ifPresent("recovered")
      self.outputTokens = try c.ifPresent("outputTokens")
      self.fails = try c.statesFixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.recovered, as: "recovered")
      try c.encodeIfPresent(self.outputTokens, as: "outputTokens")
      if self.fails { try c.encode(true, as: "fails") }
    }
  }
  /// `pieces_item` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesPiecesItem: Codable, Sendable, Hashable {
    public let at: Int
    public let to: Int
    public let size: Int
    public let next: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["at", "to", "size", "next"], in: "ProtocolData.WorkerChunkPlanCasesPiecesItem")
      self.at = try c.value("at")
      self.to = try c.value("to")
      self.size = try c.value("size")
      self.next = try c.value("next")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.at, as: "at")
      try c.encode(self.to, as: "to")
      try c.encode(self.size, as: "size")
      try c.encode(self.next, as: "next")
    }
  }
  /// `pieces` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesPieces: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let budget: WorkerChunkPlanCasesBudgetBudget
    public let outcomes: [WorkerChunkPlanCasesOutcomesItem]
    public let pieces: [WorkerChunkPlanCasesPiecesItem]
    public let completes: Bool
    public let resume: JSONValue?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "why", "text", "budget", "outcomes", "pieces", "completes", "resume"],
        in: "ProtocolData.WorkerChunkPlanCasesPieces")
      try c.fixed("kind", "walk")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.budget = try c.value("budget")
      self.outcomes = try c.value("outcomes")
      self.pieces = try c.value("pieces")
      self.completes = try c.value("completes")
      self.resume = try c.ifPresent("resume")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("walk", as: "kind")
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.budget, as: "budget")
      try c.encode(self.outcomes, as: "outcomes")
      try c.encode(self.pieces, as: "pieces")
      try c.encode(self.completes, as: "completes")
      try c.encodeIfPresent(self.resume, as: "resume")
    }
  }
  /// `items` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesItems: Codable, Sendable, Hashable {
    public let items: [String]
    public let outputTokens: Int?
    public let counted: Int?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["items", "outputTokens", "counted"], in: "ProtocolData.WorkerChunkPlanCasesItems")
      self.items = try c.value("items")
      self.outputTokens = try c.ifPresent("outputTokens")
      self.counted = try c.ifPresent("counted")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.items, as: "items")
      try c.encodeIfPresent(self.outputTokens, as: "outputTokens")
      try c.encodeIfPresent(self.counted, as: "counted")
    }
  }
  /// `fails` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesFails: Codable, Sendable, Hashable {
    public let fails: WorkerChunkPlanCasesWorkerFailureClassCasesFailure
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.WorkerChunkPlanCasesFails")
      self.fails = try c.value("fails")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.fails, as: "fails")
    }
  }
  /// `replies_item` of the model `worker_chunk_plan_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerChunkPlanCasesRepliesItem: Codable, Sendable, Hashable {
    case items(WorkerChunkPlanCasesItems)
    case fails(WorkerChunkPlanCasesFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["items"], allowed: ["items", "outputTokens", "counted"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerChunkPlanCasesRepliesItem", members: Self.members,
        variants: [
          ("items", { decoder in try Self.items(WorkerChunkPlanCasesItems(from: decoder)) }),
          ("fails", { decoder in try Self.fails(WorkerChunkPlanCasesFails(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .items(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `asked_item` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesAskedItem: Codable, Sendable, Hashable {
    public let from: Int
    public let to: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["from", "to"], in: "ProtocolData.WorkerChunkPlanCasesAskedItem")
      self.from = try c.value("from")
      self.to = try c.value("to")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.from, as: "from")
      try c.encode(self.to, as: "to")
    }
  }
  /// `result_result` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesResultResult: Codable, Sendable, Hashable {
    public let items: [String]
    public let recovered: WorkerChunkPlanCasesRecovered?
    public let outputTokens: Int?
    public let counted: [Int]
    public let underReported: [WorkerChunkPlanCasesWorkerFailureClassCasesVerdict]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["items", "recovered", "outputTokens", "counted", "underReported"],
        in: "ProtocolData.WorkerChunkPlanCasesResultResult")
      self.items = try c.value("items")
      self.recovered = try c.ifPresent("recovered")
      self.outputTokens = try c.ifPresent("outputTokens")
      self.counted = try c.value("counted")
      self.underReported = try c.value("underReported")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.items, as: "items")
      try c.encodeIfPresent(self.recovered, as: "recovered")
      try c.encodeIfPresent(self.outputTokens, as: "outputTokens")
      try c.encode(self.counted, as: "counted")
      try c.encode(self.underReported, as: "underReported")
    }
  }
  /// `result` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesResult: Codable, Sendable, Hashable {
    public let why: String
    public let piece: String
    public let overlap: Int
    public let replies: [WorkerChunkPlanCasesRepliesItem]
    public let asked: [WorkerChunkPlanCasesAskedItem]
    public let result: WorkerChunkPlanCasesResultResult
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "why", "piece", "overlap", "replies", "asked", "result"],
        in: "ProtocolData.WorkerChunkPlanCasesResult")
      try c.fixed("kind", "descent")
      self.why = try c.value("why")
      self.piece = try c.value("piece")
      self.overlap = try c.value("overlap")
      self.replies = try c.value("replies")
      self.asked = try c.value("asked")
      self.result = try c.value("result")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("descent", as: "kind")
      try c.encode(self.why, as: "why")
      try c.encode(self.piece, as: "piece")
      try c.encode(self.overlap, as: "overlap")
      try c.encode(self.replies, as: "replies")
      try c.encode(self.asked, as: "asked")
      try c.encode(self.result, as: "result")
    }
  }
  /// `raises` of the model `worker_chunk_plan_cases`.
  public struct WorkerChunkPlanCasesRaises: Codable, Sendable, Hashable {
    public let why: String
    public let piece: String
    public let overlap: Int
    public let replies: [WorkerChunkPlanCasesRepliesItem]
    public let asked: [WorkerChunkPlanCasesAskedItem]
    public let raises: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["kind", "why", "piece", "overlap", "replies", "asked", "raises"],
        in: "ProtocolData.WorkerChunkPlanCasesRaises")
      try c.fixed("kind", "descent")
      self.why = try c.value("why")
      self.piece = try c.value("piece")
      self.overlap = try c.value("overlap")
      self.replies = try c.value("replies")
      self.asked = try c.value("asked")
      self.raises = try c.value("raises")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("descent", as: "kind")
      try c.encode(self.why, as: "why")
      try c.encode(self.piece, as: "piece")
      try c.encode(self.overlap, as: "overlap")
      try c.encode(self.replies, as: "replies")
      try c.encode(self.asked, as: "asked")
      try c.encode(self.raises, as: "raises")
    }
  }
  /// `cases_item` of the model `worker_chunk_plan_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerChunkPlanCasesCasesItem: Codable, Sendable, Hashable {
    case budget(WorkerChunkPlanCasesBudget)
    case refused(WorkerChunkPlanCasesRefused)
    case nextSize(WorkerChunkPlanCasesNextSize)
    case pieces(WorkerChunkPlanCasesPieces)
    case result(WorkerChunkPlanCasesResult)
    case raises(WorkerChunkPlanCasesRaises)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"],
          allowed: ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"],
          fixed: [.init(property: "kind", values: [.text("budget")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"],
          allowed: ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"],
          fixed: [.init(property: "kind", values: [.text("budget")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["kind", "why", "size", "outcome", "bounds", "nextSize"],
          allowed: ["kind", "why", "size", "outcome", "bounds", "nextSize"],
          fixed: [.init(property: "kind", values: [.text("step")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["kind", "why", "text", "budget", "outcomes", "pieces", "completes"],
          allowed: ["kind", "why", "text", "budget", "outcomes", "pieces", "completes", "resume"],
          fixed: [.init(property: "kind", values: [.text("walk")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["kind", "why", "piece", "overlap", "replies", "asked", "result"],
          allowed: ["kind", "why", "piece", "overlap", "replies", "asked", "result"],
          fixed: [.init(property: "kind", values: [.text("descent")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["kind", "why", "piece", "overlap", "replies", "asked", "raises"],
          allowed: ["kind", "why", "piece", "overlap", "replies", "asked", "raises"],
          fixed: [.init(property: "kind", values: [.text("descent")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerChunkPlanCasesCasesItem", members: Self.members,
        variants: [
          ("budget", { decoder in try Self.budget(WorkerChunkPlanCasesBudget(from: decoder)) }),
          ("refused", { decoder in try Self.refused(WorkerChunkPlanCasesRefused(from: decoder)) }),
          (
            "nextSize",
            { decoder in try Self.nextSize(WorkerChunkPlanCasesNextSize(from: decoder)) }
          ),
          ("pieces", { decoder in try Self.pieces(WorkerChunkPlanCasesPieces(from: decoder)) }),
          ("result", { decoder in try Self.result(WorkerChunkPlanCasesResult(from: decoder)) }),
          ("raises", { decoder in try Self.raises(WorkerChunkPlanCasesRaises(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .budget(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      case .nextSize(let value): try value.encode(to: encoder)
      case .pieces(let value): try value.encode(to: encoder)
      case .result(let value): try value.encode(to: encoder)
      case .raises(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `worker_chunk_plan_cases` states it.
  public struct WorkerChunkPlanCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let sizing: WorkerChunkPlanCasesSizing
    public let cases: [WorkerChunkPlanCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "sizing", "cases"], in: "ProtocolData.WorkerChunkPlanCasesTable")
      self.comment = try c.value("$comment")
      self.sizing = try c.value("sizing")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.sizing, as: "sizing")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `format` of the model `worker_citation_cases`.
  public enum WorkerCitationCasesFormat: String, Codable, Sendable, CaseIterable {
    case textPlain = "text/plain"
    case textMarkdown = "text/markdown"
    case applicationPdf = "application/pdf"
  }
  /// `citations_item` of the model `worker_citation_cases`.
  public struct WorkerCitationCasesCitationsItem: Codable, Sendable, Hashable {
    public let resourceId: String
    public let annotationId: String?
    public let start: Int
    public let end: Int
    public let exact: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["resourceId", "annotationId", "start", "end", "exact"],
        in: "ProtocolData.WorkerCitationCasesCitationsItem")
      self.resourceId = try c.value("resourceId")
      self.annotationId = try c.ifPresent("annotationId")
      self.start = try c.value("start")
      self.end = try c.value("end")
      self.exact = try c.value("exact")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.resourceId, as: "resourceId")
      try c.encodeIfPresent(self.annotationId, as: "annotationId")
      try c.encode(self.start, as: "start")
      try c.encode(self.end, as: "end")
      try c.encode(self.exact, as: "exact")
    }
  }
  /// `resolved` of the model `worker_citation_cases`.
  public struct WorkerCitationCasesResolved: Codable, Sendable, Hashable {
    public let text: String
    public let citations: [WorkerCitationCasesCitationsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["text", "citations"], in: "ProtocolData.WorkerCitationCasesResolved")
      self.text = try c.value("text")
      self.citations = try c.value("citations")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.text, as: "text")
      try c.encode(self.citations, as: "citations")
    }
  }
  /// `cases_item` of the model `worker_citation_cases`.
  public struct WorkerCitationCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let text: String
    public let format: WorkerCitationCasesFormat
    public let contextResourceIds: [String]
    public let contextAnnotationIds: [String]
    public let contextNames: [String: String]
    public let resolved: WorkerCitationCasesResolved
    public let dropped: [String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "text", "format", "contextResourceIds", "contextAnnotationIds", "contextNames",
          "resolved", "dropped",
        ], in: "ProtocolData.WorkerCitationCasesCasesItem")
      self.why = try c.value("why")
      self.text = try c.value("text")
      self.format = try c.value("format")
      self.contextResourceIds = try c.value("contextResourceIds")
      self.contextAnnotationIds = try c.value("contextAnnotationIds")
      self.contextNames = try c.value("contextNames")
      self.resolved = try c.value("resolved")
      self.dropped = try c.value("dropped")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.text, as: "text")
      try c.encode(self.format, as: "format")
      try c.encode(self.contextResourceIds, as: "contextResourceIds")
      try c.encode(self.contextAnnotationIds, as: "contextAnnotationIds")
      try c.encode(self.contextNames, as: "contextNames")
      try c.encode(self.resolved, as: "resolved")
      try c.encode(self.dropped, as: "dropped")
    }
  }
  /// `contexts_item` of the model `worker_citation_cases`.
  public struct WorkerCitationCasesContextsItem: Codable, Sendable, Hashable {
    public let why: String
    public let context: JSONValue
    public let resourceIds: [String]
    public let annotationIds: [String]
    public let names: [String: String]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "context", "resourceIds", "annotationIds", "names"],
        in: "ProtocolData.WorkerCitationCasesContextsItem")
      self.why = try c.value("why")
      self.context = try c.value("context")
      self.resourceIds = try c.value("resourceIds")
      self.annotationIds = try c.value("annotationIds")
      self.names = try c.value("names")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.context, as: "context")
      try c.encode(self.resourceIds, as: "resourceIds")
      try c.encode(self.annotationIds, as: "annotationIds")
      try c.encode(self.names, as: "names")
    }
  }
  /// The table, as its schema's model `worker_citation_cases` states it.
  public struct WorkerCitationCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [WorkerCitationCasesCasesItem]
    public let contexts: [WorkerCitationCasesContextsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["$comment", "cases", "contexts"], in: "ProtocolData.WorkerCitationCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
      self.contexts = try c.value("contexts")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
      try c.encode(self.contexts, as: "contexts")
    }
  }
  /// `held_beside` of the model `worker_extraction_cases`.
  public struct WorkerExtractionCasesHeldBeside: Codable, Sendable, Hashable {
    public let encrypted: String
    public let legibleScan: String
    public let legibleGermanScan: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["encrypted", "legibleScan", "legibleGermanScan"],
        in: "ProtocolData.WorkerExtractionCasesHeldBeside")
      self.encrypted = try c.value("encrypted")
      self.legibleScan = try c.value("legibleScan")
      self.legibleGermanScan = try c.value("legibleGermanScan")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.encrypted, as: "encrypted")
      try c.encode(self.legibleScan, as: "legibleScan")
      try c.encode(self.legibleGermanScan, as: "legibleGermanScan")
    }
  }
  /// `pdf_class` of the model `worker_extraction_cases`.
  public enum WorkerExtractionCasesPdfClass: String, Codable, Sendable, CaseIterable {
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"
    case e = "E"
  }
  /// `extraction_method` of the model `worker_extraction_cases`.
  public enum WorkerExtractionCasesExtractionMethod: String, Codable, Sendable, CaseIterable {
    case pdfTextLayer = "pdf-text-layer"
    case table = "table"
    case form = "form"
    case ocr = "ocr"
    case transcribed = "transcribed"
  }
  /// `read` of the model `worker_extraction_cases`.
  public struct WorkerExtractionCasesRead: Codable, Sendable, Hashable {
    public let why: String
    public let fixture: String
    public let language: String?
    public let pdfClass: WorkerExtractionCasesPdfClass
    public let method: WorkerExtractionCasesExtractionMethod
    public let pagesWithItems: Int
    public let words: [String]
    public let onPage: [String: Int]?
    public let absent: [String]?
    public let rows: [[String]]?
    public let unreadPages: [Int]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "fixture", "language", "pdfClass", "method", "pagesWithItems", "words", "onPage",
          "absent", "rows", "unreadPages",
        ], in: "ProtocolData.WorkerExtractionCasesRead")
      self.why = try c.value("why")
      self.fixture = try c.value("fixture")
      self.language = try c.ifPresent("language")
      self.pdfClass = try c.value("pdfClass")
      self.method = try c.value("method")
      self.pagesWithItems = try c.value("pagesWithItems")
      self.words = try c.value("words")
      self.onPage = try c.ifPresent("onPage")
      self.absent = try c.ifPresent("absent")
      self.rows = try c.ifPresent("rows")
      self.unreadPages = try c.ifPresent("unreadPages")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.fixture, as: "fixture")
      try c.encodeIfPresent(self.language, as: "language")
      try c.encode(self.pdfClass, as: "pdfClass")
      try c.encode(self.method, as: "method")
      try c.encode(self.pagesWithItems, as: "pagesWithItems")
      try c.encode(self.words, as: "words")
      try c.encodeIfPresent(self.onPage, as: "onPage")
      try c.encodeIfPresent(self.absent, as: "absent")
      try c.encodeIfPresent(self.rows, as: "rows")
      try c.encodeIfPresent(self.unreadPages, as: "unreadPages")
    }
  }
  /// `extraction_declined_reason` of the model `worker_extraction_cases`.
  public enum WorkerExtractionCasesExtractionDeclinedReason: String, Codable, Sendable, CaseIterable
  {
    case noTextLayer = "no-text-layer"
    case encrypted = "encrypted"
    case corrupt = "corrupt"
    case tooLarge = "too-large"
    case languageNotTaken = "language-not-taken"
  }
  /// `file_declined` of the model `worker_extraction_cases`.
  public struct WorkerExtractionCasesFileDeclined: Codable, Sendable, Hashable {
    public let why: String
    public let fixture: String
    public let language: String?
    public let declined: WorkerExtractionCasesExtractionDeclinedReason
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "fixture", "language", "declined"],
        in: "ProtocolData.WorkerExtractionCasesFileDeclined")
      self.why = try c.value("why")
      self.fixture = try c.value("fixture")
      self.language = try c.ifPresent("language")
      self.declined = try c.value("declined")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.fixture, as: "fixture")
      try c.encodeIfPresent(self.language, as: "language")
      try c.encode(self.declined, as: "declined")
    }
  }
  /// `utf8` of the model `worker_extraction_cases`.
  public struct WorkerExtractionCasesUtf8: Codable, Sendable, Hashable {
    public let utf8: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["utf8"], in: "ProtocolData.WorkerExtractionCasesUtf8")
      self.utf8 = try c.value("utf8")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.utf8, as: "utf8")
    }
  }
  /// `length` of the model `worker_extraction_cases`.
  public struct WorkerExtractionCasesLength: Codable, Sendable, Hashable {
    public let length: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["length"], in: "ProtocolData.WorkerExtractionCasesLength")
      self.length = try c.value("length")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.length, as: "length")
    }
  }
  /// `bytes` of the model `worker_extraction_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerExtractionCasesBytes: Codable, Sendable, Hashable {
    case utf8(WorkerExtractionCasesUtf8)
    case length(WorkerExtractionCasesLength)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .object, required: ["utf8"], allowed: ["utf8"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["length"], allowed: ["length"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerExtractionCasesBytes", members: Self.members,
        variants: [
          ("utf8", { decoder in try Self.utf8(WorkerExtractionCasesUtf8(from: decoder)) }),
          ("length", { decoder in try Self.length(WorkerExtractionCasesLength(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .utf8(let value): try value.encode(to: encoder)
      case .length(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `bytes_declined` of the model `worker_extraction_cases`.
  public struct WorkerExtractionCasesBytesDeclined: Codable, Sendable, Hashable {
    public let why: String
    public let bytes: WorkerExtractionCasesBytes
    public let declined: WorkerExtractionCasesExtractionDeclinedReason
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "bytes", "declined"], in: "ProtocolData.WorkerExtractionCasesBytesDeclined")
      self.why = try c.value("why")
      self.bytes = try c.value("bytes")
      self.declined = try c.value("declined")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.bytes, as: "bytes")
      try c.encode(self.declined, as: "declined")
    }
  }
  /// `cases_item` of the model `worker_extraction_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerExtractionCasesCasesItem: Codable, Sendable, Hashable {
    case read(WorkerExtractionCasesRead)
    case fileDeclined(WorkerExtractionCasesFileDeclined)
    case bytesDeclined(WorkerExtractionCasesBytesDeclined)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: ["why", "fixture", "pdfClass", "method", "pagesWithItems", "words"],
          allowed: [
            "why", "fixture", "language", "pdfClass", "method", "pagesWithItems", "words", "onPage",
            "absent", "rows", "unreadPages",
          ], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "fixture", "declined"],
          allowed: ["why", "fixture", "language", "declined"], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "bytes", "declined"],
          allowed: ["why", "bytes", "declined"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerExtractionCasesCasesItem", members: Self.members,
        variants: [
          ("read", { decoder in try Self.read(WorkerExtractionCasesRead(from: decoder)) }),
          (
            "fileDeclined",
            { decoder in try Self.fileDeclined(WorkerExtractionCasesFileDeclined(from: decoder)) }
          ),
          (
            "bytesDeclined",
            { decoder in try Self.bytesDeclined(WorkerExtractionCasesBytesDeclined(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .read(let value): try value.encode(to: encoder)
      case .fileDeclined(let value): try value.encode(to: encoder)
      case .bytesDeclined(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `worker_extraction_cases` states it.
  public struct WorkerExtractionCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let fixtures: String
    public let heldBeside: WorkerExtractionCasesHeldBeside
    public let largestPdfBytes: Int
    public let largestTextWords: Int
    public let largestTextCharacters: Int
    public let cases: [WorkerExtractionCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "$comment", "fixtures", "heldBeside", "largestPdfBytes", "largestTextWords",
          "largestTextCharacters", "cases",
        ], in: "ProtocolData.WorkerExtractionCasesTable")
      self.comment = try c.value("$comment")
      self.fixtures = try c.value("fixtures")
      self.heldBeside = try c.value("heldBeside")
      self.largestPdfBytes = try c.value("largestPdfBytes")
      self.largestTextWords = try c.value("largestTextWords")
      self.largestTextCharacters = try c.value("largestTextCharacters")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.fixtures, as: "fixtures")
      try c.encode(self.heldBeside, as: "heldBeside")
      try c.encode(self.largestPdfBytes, as: "largestPdfBytes")
      try c.encode(self.largestTextWords, as: "largestTextWords")
      try c.encode(self.largestTextCharacters, as: "largestTextCharacters")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `status` of the model `worker_failure_class_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerFailureClassCasesStatus: Codable, Sendable, Hashable {
    case integer(Int)
    case string(String)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .integer, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerFailureClassCasesStatus", members: Self.members,
        variants: [
          ("integer", { decoder in try Self.integer(Int(from: decoder)) }),
          ("string", { decoder in try Self.string(String(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .integer(let value): try value.encode(to: encoder)
      case .string(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `verdict` of the model `worker_failure_class_cases`.
  public struct WorkerFailureClassCasesVerdict: Codable, Sendable, Hashable {
    public let found: Int
    public let counted: Int
    public let pieceChars: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["found", "counted", "pieceChars"], in: "ProtocolData.WorkerFailureClassCasesVerdict")
      self.found = try c.value("found")
      self.counted = try c.value("counted")
      self.pieceChars = try c.value("pieceChars")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.found, as: "found")
      try c.encode(self.counted, as: "counted")
      try c.encode(self.pieceChars, as: "pieceChars")
    }
  }
  /// `object_` of the model `worker_failure_class_cases`.
  public struct WorkerFailureClassCasesObject: Codable, Sendable, Hashable {
    public let name: String?
    public let stopReason: String?
    public let aborted: Bool
    public let status: WorkerFailureClassCasesStatus?
    public let salvage: [String]?
    public let verdict: WorkerFailureClassCasesVerdict?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "stopReason", "aborted", "status", "salvage", "verdict"],
        in: "ProtocolData.WorkerFailureClassCasesObject")
      self.name = try c.ifPresent("name")
      self.stopReason = try c.ifPresent("stopReason")
      self.aborted = try c.statesFixed("aborted", true)
      self.status = try c.ifPresent("status")
      self.salvage = try c.ifPresent("salvage")
      self.verdict = try c.ifPresent("verdict")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.name, as: "name")
      try c.encodeIfPresent(self.stopReason, as: "stopReason")
      if self.aborted { try c.encode(true, as: "aborted") }
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.salvage, as: "salvage")
      try c.encodeIfPresent(self.verdict, as: "verdict")
    }
  }
  /// `failure` of the model `worker_failure_class_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerFailureClassCasesFailure: Codable, Sendable, Hashable {
    case object(WorkerFailureClassCasesObject)
    case string(String)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: [],
          allowed: ["name", "stopReason", "aborted", "status", "salvage", "verdict"],
          fixed: [.init(property: "aborted", values: [.boolean(true)])], values: nil)
      ],
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerFailureClassCasesFailure", members: Self.members,
        variants: [
          ("object", { decoder in try Self.object(WorkerFailureClassCasesObject(from: decoder)) }),
          ("string", { decoder in try Self.string(String(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .object(let value): try value.encode(to: encoder)
      case .string(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `failure_class` of the model `worker_failure_class_cases`.
  public enum WorkerFailureClassCasesFailureClass: String, Codable, Sendable, CaseIterable {
    case transient = "transient"
    case deterministic = "deterministic"
    case withheld = "withheld"
  }
  /// `cases_item` of the model `worker_failure_class_cases`.
  public struct WorkerFailureClassCasesCasesItem: Codable, Sendable, Hashable {
    public let why: String
    public let failure: WorkerFailureClassCasesFailure?
    public let failureClass: WorkerFailureClassCasesFailureClass?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "failure", "failureClass"], in: "ProtocolData.WorkerFailureClassCasesCasesItem")
      self.why = try c.value("why")
      self.failure = try c.value("failure")
      self.failureClass = try c.value("failureClass")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.failure, as: "failure")
      try c.encode(self.failureClass, as: "failureClass")
    }
  }
  /// The table, as its schema's model `worker_failure_class_cases` states it.
  public struct WorkerFailureClassCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [WorkerFailureClassCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.WorkerFailureClassCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `motivation` of the model `worker_parser_cases`.
  public enum WorkerParserCasesMotivation: String, Codable, Sendable, CaseIterable {
    case assessing = "assessing"
    case commenting = "commenting"
    case highlighting = "highlighting"
    case linking = "linking"
    case tagging = "tagging"
  }
  /// `elements` of the model `worker_parser_cases`.
  public struct WorkerParserCasesElements: Codable, Sendable, Hashable {
    public let elements: [JSONValue]
    public let stopReason: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["elements", "stopReason"], in: "ProtocolData.WorkerParserCasesElements")
      self.elements = try c.value("elements")
      self.stopReason = try c.value("stopReason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.elements, as: "elements")
      try c.encode(self.stopReason, as: "stopReason")
    }
  }
  /// `text` of the model `worker_parser_cases`.
  public struct WorkerParserCasesText: Codable, Sendable, Hashable {
    public let text: String
    public let stopReason: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["text", "stopReason"], in: "ProtocolData.WorkerParserCasesText")
      self.text = try c.value("text")
      self.stopReason = try c.value("stopReason")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.text, as: "text")
      try c.encode(self.stopReason, as: "stopReason")
    }
  }
  /// `reply` of the model `worker_parser_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerParserCasesReply: Codable, Sendable, Hashable {
    case elements(WorkerParserCasesElements)
    case text(WorkerParserCasesText)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["elements", "stopReason"], allowed: ["elements", "stopReason"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["text", "stopReason"], allowed: ["text", "stopReason"],
          fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerParserCasesReply", members: Self.members,
        variants: [
          ("elements", { decoder in try Self.elements(WorkerParserCasesElements(from: decoder)) }),
          ("text", { decoder in try Self.text(WorkerParserCasesText(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .elements(let value): try value.encode(to: encoder)
      case .text(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `fails` of the model `worker_parser_cases`.
  public struct WorkerParserCasesFails: Codable, Sendable, Hashable {
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["fails"], in: "ProtocolData.WorkerParserCasesFails")
      try c.fixed("fails", true)
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(true, as: "fails")
    }
  }
  /// `count` of the model `worker_parser_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerParserCasesCount: Codable, Sendable, Hashable {
    case elements(WorkerParserCasesElements)
    case text(WorkerParserCasesText)
    case fails(WorkerParserCasesFails)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["elements", "stopReason"], allowed: ["elements", "stopReason"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["text", "stopReason"], allowed: ["text", "stopReason"],
          fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["fails"], allowed: ["fails"],
          fixed: [.init(property: "fails", values: [.boolean(true)])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerParserCasesCount", members: Self.members,
        variants: [
          ("elements", { decoder in try Self.elements(WorkerParserCasesElements(from: decoder)) }),
          ("text", { decoder in try Self.text(WorkerParserCasesText(from: decoder)) }),
          ("fails", { decoder in try Self.fails(WorkerParserCasesFails(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .elements(let value): try value.encode(to: encoder)
      case .text(let value): try value.encode(to: encoder)
      case .fails(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `passage` of the model `worker_parser_cases`.
  public struct WorkerParserCasesPassage: Codable, Sendable, Hashable {
    public let exact: String
    public let start: Int
    public let end: Int
    public let prefix: String?
    public let suffix: String?
    public let comment: String?
    public let assessment: String?
    public let category: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["exact", "start", "end", "prefix", "suffix", "comment", "assessment", "category"],
        in: "ProtocolData.WorkerParserCasesPassage")
      self.exact = try c.value("exact")
      self.start = try c.value("start")
      self.end = try c.value("end")
      self.prefix = try c.ifPresent("prefix")
      self.suffix = try c.ifPresent("suffix")
      self.comment = try c.ifPresent("comment")
      self.assessment = try c.ifPresent("assessment")
      self.category = try c.ifPresent("category")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.exact, as: "exact")
      try c.encode(self.start, as: "start")
      try c.encode(self.end, as: "end")
      try c.encodeIfPresent(self.prefix, as: "prefix")
      try c.encodeIfPresent(self.suffix, as: "suffix")
      try c.encodeIfPresent(self.comment, as: "comment")
      try c.encodeIfPresent(self.assessment, as: "assessment")
      try c.encodeIfPresent(self.category, as: "category")
    }
  }
  /// `mention` of the model `worker_parser_cases`.
  public struct WorkerParserCasesMention: Codable, Sendable, Hashable {
    public let exact: String
    public let entityType: String
    public let prefix: String?
    public let suffix: String?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["exact", "entityType", "prefix", "suffix"], in: "ProtocolData.WorkerParserCasesMention")
      self.exact = try c.value("exact")
      self.entityType = try c.value("entityType")
      self.prefix = try c.ifPresent("prefix")
      self.suffix = try c.ifPresent("suffix")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.exact, as: "exact")
      try c.encode(self.entityType, as: "entityType")
      try c.encodeIfPresent(self.prefix, as: "prefix")
      try c.encodeIfPresent(self.suffix, as: "suffix")
    }
  }
  /// `items_item` of the model `worker_parser_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerParserCasesItemsItem: Codable, Sendable, Hashable {
    case passage(WorkerParserCasesPassage)
    case mention(WorkerParserCasesMention)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["exact", "start", "end"],
          allowed: [
            "exact", "start", "end", "prefix", "suffix", "comment", "assessment", "category",
          ], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["exact", "entityType"],
          allowed: ["exact", "entityType", "prefix", "suffix"], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerParserCasesItemsItem", members: Self.members,
        variants: [
          ("passage", { decoder in try Self.passage(WorkerParserCasesPassage(from: decoder)) }),
          ("mention", { decoder in try Self.mention(WorkerParserCasesMention(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .passage(let value): try value.encode(to: encoder)
      case .mention(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `worker_failure_class_cases_verdict` of the model `worker_parser_cases`.
  public struct WorkerParserCasesWorkerFailureClassCasesVerdict: Codable, Sendable, Hashable {
    public let found: Int
    public let counted: Int
    public let pieceChars: Int
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["found", "counted", "pieceChars"],
        in: "ProtocolData.WorkerParserCasesWorkerFailureClassCasesVerdict")
      self.found = try c.value("found")
      self.counted = try c.value("counted")
      self.pieceChars = try c.value("pieceChars")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.found, as: "found")
      try c.encode(self.counted, as: "counted")
      try c.encode(self.pieceChars, as: "pieceChars")
    }
  }
  /// `read_read` of the model `worker_parser_cases`.
  public struct WorkerParserCasesReadRead: Codable, Sendable, Hashable {
    public let items: [WorkerParserCasesItemsItem]
    public let dropped: Int
    public let counted: [Int]?
    public let unchecked: Int?
    public let underReported: [WorkerParserCasesWorkerFailureClassCasesVerdict]?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["items", "dropped", "counted", "unchecked", "underReported"],
        in: "ProtocolData.WorkerParserCasesReadRead")
      self.items = try c.value("items")
      self.dropped = try c.value("dropped")
      self.counted = try c.ifPresent("counted")
      self.unchecked = try c.ifPresent("unchecked")
      self.underReported = try c.ifPresent("underReported")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.items, as: "items")
      try c.encode(self.dropped, as: "dropped")
      try c.encodeIfPresent(self.counted, as: "counted")
      try c.encodeIfPresent(self.unchecked, as: "unchecked")
      try c.encodeIfPresent(self.underReported, as: "underReported")
    }
  }
  /// `read` of the model `worker_parser_cases`.
  public struct WorkerParserCasesRead: Codable, Sendable, Hashable {
    public let why: String
    public let motivation: WorkerParserCasesMotivation
    public let text: String
    public let category: String?
    public let entityType: String?
    public let reply: WorkerParserCasesReply
    public let count: WorkerParserCasesCount?
    public let countCalls: Int?
    public let calls: Int
    public let read: WorkerParserCasesReadRead
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls",
          "calls", "read",
        ], in: "ProtocolData.WorkerParserCasesRead")
      self.why = try c.value("why")
      self.motivation = try c.value("motivation")
      self.text = try c.value("text")
      self.category = try c.ifPresent("category")
      self.entityType = try c.ifPresent("entityType")
      self.reply = try c.value("reply")
      self.count = try c.ifPresent("count")
      self.countCalls = try c.ifPresent("countCalls")
      self.calls = try c.value("calls")
      self.read = try c.value("read")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.category, as: "category")
      try c.encodeIfPresent(self.entityType, as: "entityType")
      try c.encode(self.reply, as: "reply")
      try c.encodeIfPresent(self.count, as: "count")
      try c.encodeIfPresent(self.countCalls, as: "countCalls")
      try c.encode(self.calls, as: "calls")
      try c.encode(self.read, as: "read")
    }
  }
  /// `worker_failure_class_cases_status` of the model `worker_parser_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerParserCasesWorkerFailureClassCasesStatus: Codable, Sendable, Hashable {
    case integer(Int)
    case string(String)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(kind: .integer, required: [], allowed: nil, fixed: [], values: nil)
      ],
      [
        UnionSignature(kind: .text, required: [], allowed: nil, fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerParserCasesWorkerFailureClassCasesStatus",
        members: Self.members,
        variants: [
          ("integer", { decoder in try Self.integer(Int(from: decoder)) }),
          ("string", { decoder in try Self.string(String(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .integer(let value): try value.encode(to: encoder)
      case .string(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `worker_failure_class_cases_failure` of the model `worker_parser_cases`.
  public struct WorkerParserCasesWorkerFailureClassCasesFailure: Codable, Sendable, Hashable {
    public let name: String?
    public let stopReason: String?
    public let aborted: Bool
    public let status: WorkerParserCasesWorkerFailureClassCasesStatus?
    public let salvage: [String]?
    public let verdict: WorkerParserCasesWorkerFailureClassCasesVerdict?
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["name", "stopReason", "aborted", "status", "salvage", "verdict"],
        in: "ProtocolData.WorkerParserCasesWorkerFailureClassCasesFailure")
      self.name = try c.ifPresent("name")
      self.stopReason = try c.ifPresent("stopReason")
      self.aborted = try c.statesFixed("aborted", true)
      self.status = try c.ifPresent("status")
      self.salvage = try c.ifPresent("salvage")
      self.verdict = try c.ifPresent("verdict")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encodeIfPresent(self.name, as: "name")
      try c.encodeIfPresent(self.stopReason, as: "stopReason")
      if self.aborted { try c.encode(true, as: "aborted") }
      try c.encodeIfPresent(self.status, as: "status")
      try c.encodeIfPresent(self.salvage, as: "salvage")
      try c.encodeIfPresent(self.verdict, as: "verdict")
    }
  }
  /// `refused` of the model `worker_parser_cases`.
  public struct WorkerParserCasesRefused: Codable, Sendable, Hashable {
    public let why: String
    public let motivation: WorkerParserCasesMotivation
    public let text: String
    public let category: String?
    public let entityType: String?
    public let reply: WorkerParserCasesReply
    public let count: WorkerParserCasesCount?
    public let countCalls: Int?
    public let calls: Int
    public let refused: WorkerParserCasesWorkerFailureClassCasesFailure
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        [
          "why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls",
          "calls", "refused",
        ], in: "ProtocolData.WorkerParserCasesRefused")
      self.why = try c.value("why")
      self.motivation = try c.value("motivation")
      self.text = try c.value("text")
      self.category = try c.ifPresent("category")
      self.entityType = try c.ifPresent("entityType")
      self.reply = try c.value("reply")
      self.count = try c.ifPresent("count")
      self.countCalls = try c.ifPresent("countCalls")
      self.calls = try c.value("calls")
      self.refused = try c.value("refused")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.motivation, as: "motivation")
      try c.encode(self.text, as: "text")
      try c.encodeIfPresent(self.category, as: "category")
      try c.encodeIfPresent(self.entityType, as: "entityType")
      try c.encode(self.reply, as: "reply")
      try c.encodeIfPresent(self.count, as: "count")
      try c.encodeIfPresent(self.countCalls, as: "countCalls")
      try c.encode(self.calls, as: "calls")
      try c.encode(self.refused, as: "refused")
    }
  }
  /// `cases_item` of the model `worker_parser_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerParserCasesCasesItem: Codable, Sendable, Hashable {
    case read(WorkerParserCasesRead)
    case refused(WorkerParserCasesRefused)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["why", "motivation", "text", "reply", "calls", "read"],
          allowed: [
            "why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls",
            "calls", "read",
          ], fixed: [], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "motivation", "text", "reply", "calls", "refused"],
          allowed: [
            "why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls",
            "calls", "refused",
          ], fixed: [], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerParserCasesCasesItem", members: Self.members,
        variants: [
          ("read", { decoder in try Self.read(WorkerParserCasesRead(from: decoder)) }),
          ("refused", { decoder in try Self.refused(WorkerParserCasesRefused(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .read(let value): try value.encode(to: encoder)
      case .refused(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `worker_parser_cases` states it.
  public struct WorkerParserCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [WorkerParserCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.WorkerParserCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
  /// `options` of the model `worker_prompt_cases`.
  public struct WorkerPromptCasesOptions: Codable, Sendable, Hashable {
    public let numPredict: Int
    public let numCtx: Int
    public let temperature: Double
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["num_predict", "num_ctx", "temperature"], in: "ProtocolData.WorkerPromptCasesOptions")
      self.numPredict = try c.value("num_predict")
      self.numCtx = try c.value("num_ctx")
      self.temperature = try c.value("temperature")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.numPredict, as: "num_predict")
      try c.encode(self.numCtx, as: "num_ctx")
      try c.encode(self.temperature, as: "temperature")
    }
  }
  /// `ollama` of the model `worker_prompt_cases`.
  public struct WorkerPromptCasesOllama: Codable, Sendable, Hashable {
    public let contextLength: Int
    public let options: WorkerPromptCasesOptions
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["provider", "contextLength", "options"], in: "ProtocolData.WorkerPromptCasesOllama")
      try c.fixed("provider", "ollama")
      self.contextLength = try c.value("contextLength")
      self.options = try c.value("options")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("ollama", as: "provider")
      try c.encode(self.contextLength, as: "contextLength")
      try c.encode(self.options, as: "options")
    }
  }
  /// `anthropic` of the model `worker_prompt_cases`.
  public struct WorkerPromptCasesAnthropic: Codable, Sendable, Hashable {
    public let maxInputTokens: Int
    public let maxOutputTokens: Int
    public let maxTokens: Int
    public let stream: Bool
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"],
        in: "ProtocolData.WorkerPromptCasesAnthropic")
      try c.fixed("provider", "anthropic")
      self.maxInputTokens = try c.value("maxInputTokens")
      self.maxOutputTokens = try c.value("maxOutputTokens")
      self.maxTokens = try c.value("maxTokens")
      self.stream = try c.value("stream")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode("anthropic", as: "provider")
      try c.encode(self.maxInputTokens, as: "maxInputTokens")
      try c.encode(self.maxOutputTokens, as: "maxOutputTokens")
      try c.encode(self.maxTokens, as: "maxTokens")
      try c.encode(self.stream, as: "stream")
    }
  }
  /// `requests_item` of the model `worker_prompt_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerPromptCasesRequestsItem: Codable, Sendable, Hashable {
    case ollama(WorkerPromptCasesOllama)
    case anthropic(WorkerPromptCasesAnthropic)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object, required: ["provider", "contextLength", "options"],
          allowed: ["provider", "contextLength", "options"],
          fixed: [.init(property: "provider", values: [.text("ollama")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object,
          required: ["provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"],
          allowed: ["provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"],
          fixed: [.init(property: "provider", values: [.text("anthropic")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerPromptCasesRequestsItem", members: Self.members,
        variants: [
          ("ollama", { decoder in try Self.ollama(WorkerPromptCasesOllama(from: decoder)) }),
          (
            "anthropic",
            { decoder in try Self.anthropic(WorkerPromptCasesAnthropic(from: decoder)) }
          ),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .ollama(let value): try value.encode(to: encoder)
      case .anthropic(let value): try value.encode(to: encoder)
      }
    }
  }
  /// `mark` of the model `worker_prompt_cases`.
  public struct WorkerPromptCasesMark: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let params: JSONValue
    public let schema: JSONValue?
    public let asks: String
    public let about: String?
    public let piece: String
    public let prompt: String
    public let requests: [WorkerPromptCasesRequestsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "name", "job", "params", "schema", "asks", "about", "piece", "prompt", "requests"],
        in: "ProtocolData.WorkerPromptCasesMark")
      self.why = try c.value("why")
      self.name = try c.value("name")
      try c.fixed("job", "mark")
      self.params = try c.value("params")
      self.schema = try c.ifPresent("schema")
      self.asks = try c.value("asks")
      self.about = try c.ifPresent("about")
      self.piece = try c.value("piece")
      self.prompt = try c.value("prompt")
      self.requests = try c.value("requests")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode("mark", as: "job")
      try c.encode(self.params, as: "params")
      try c.encodeIfPresent(self.schema, as: "schema")
      try c.encode(self.asks, as: "asks")
      try c.encodeIfPresent(self.about, as: "about")
      try c.encode(self.piece, as: "piece")
      try c.encode(self.prompt, as: "prompt")
      try c.encode(self.requests, as: "requests")
    }
  }
  /// `repair` of the model `worker_prompt_cases`.
  public struct WorkerPromptCasesRepair: Codable, Sendable, Hashable {
    public let error: String
    public let source: String
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["error", "source"], in: "ProtocolData.WorkerPromptCasesRepair")
      self.error = try c.value("error")
      self.source = try c.value("source")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.error, as: "error")
      try c.encode(self.source, as: "source")
    }
  }
  /// `yield` of the model `worker_prompt_cases`.
  public struct WorkerPromptCasesYield: Codable, Sendable, Hashable {
    public let why: String
    public let name: String
    public let params: JSONValue
    public let repair: WorkerPromptCasesRepair?
    public let piece: String
    public let prompt: String
    public let requests: [WorkerPromptCasesRequestsItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(
        ["why", "name", "job", "params", "repair", "piece", "prompt", "requests"],
        in: "ProtocolData.WorkerPromptCasesYield")
      self.why = try c.value("why")
      self.name = try c.value("name")
      try c.fixed("job", "yield")
      self.params = try c.value("params")
      self.repair = try c.ifPresent("repair")
      self.piece = try c.value("piece")
      self.prompt = try c.value("prompt")
      self.requests = try c.value("requests")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.why, as: "why")
      try c.encode(self.name, as: "name")
      try c.encode("yield", as: "job")
      try c.encode(self.params, as: "params")
      try c.encodeIfPresent(self.repair, as: "repair")
      try c.encode(self.piece, as: "piece")
      try c.encode(self.prompt, as: "prompt")
      try c.encode(self.requests, as: "requests")
    }
  }
  /// `cases_item` of the model `worker_prompt_cases`: one of its members, read as the one UnionSignature finds.
  public indirect enum WorkerPromptCasesCasesItem: Codable, Sendable, Hashable {
    case mark(WorkerPromptCasesMark)
    case yield(WorkerPromptCasesYield)
    static let members: [[UnionSignature]] = [
      [
        UnionSignature(
          kind: .object,
          required: ["why", "name", "job", "params", "asks", "piece", "prompt", "requests"],
          allowed: [
            "why", "name", "job", "params", "schema", "asks", "about", "piece", "prompt",
            "requests",
          ], fixed: [.init(property: "job", values: [.text("mark")])], values: nil)
      ],
      [
        UnionSignature(
          kind: .object, required: ["why", "name", "job", "params", "piece", "prompt", "requests"],
          allowed: ["why", "name", "job", "params", "repair", "piece", "prompt", "requests"],
          fixed: [.init(property: "job", values: [.text("yield")])], values: nil)
      ],
    ]
    public init(from decoder: any Decoder) throws {
      self = try UnionSignature.decode(
        from: decoder, union: "ProtocolData.WorkerPromptCasesCasesItem", members: Self.members,
        variants: [
          ("mark", { decoder in try Self.mark(WorkerPromptCasesMark(from: decoder)) }),
          ("yield", { decoder in try Self.yield(WorkerPromptCasesYield(from: decoder)) }),
        ])
    }
    public func encode(to encoder: any Encoder) throws {
      switch self {
      case .mark(let value): try value.encode(to: encoder)
      case .yield(let value): try value.encode(to: encoder)
      }
    }
  }
  /// The table, as its schema's model `worker_prompt_cases` states it.
  public struct WorkerPromptCasesTable: Codable, Sendable, Hashable {
    public let comment: String
    public let cases: [WorkerPromptCasesCasesItem]
    public init(from decoder: any Decoder) throws {
      let c = try decoder.container(keyedBy: WireKey.self)
      try c.refuseUnknown(["$comment", "cases"], in: "ProtocolData.WorkerPromptCasesTable")
      self.comment = try c.value("$comment")
      self.cases = try c.value("cases")
    }
    public func encode(to encoder: any Encoder) throws {
      var c = encoder.container(keyedBy: WireKey.self)
      try c.encode(self.comment, as: "$comment")
      try c.encode(self.cases, as: "cases")
    }
  }
}
