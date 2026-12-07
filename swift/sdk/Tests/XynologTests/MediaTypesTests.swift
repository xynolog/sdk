import Foundation
import Testing

@testable import Xynolog

@Test func mediaTypesRunEverySharedCase() throws {
  let table = try ProtocolData.mediaTypesCases(Checkout.tree)
  for row in table.cloneFormat {
    #expect(cloneFormat(row.source) == row.format, "\(row.why)")
  }
  for row in table.storageFileName {
    #expect(storageFileName(row.name, format: row.format) == row.fileName, "\(row.why)")
  }
  for row in table.textSource {
    #expect(textSourceOf(row.format).rawValue == row.textSource, "\(row.why)")
    #expect(yieldsGeometryOf(row.format) == row.yieldsGeometry, "\(row.why)")
    #expect(derivesTextOf(row.format) == row.derivesText, "\(row.why)")
  }
  #expect(Set(mediaTypes.map(\.textSource)) == Set(TextSource.allCases))
  #expect(Set(mediaTypes.map(\.mediaType)) == Set(SupportedMediaType.allCases.map(\.rawValue)))
  for (suffix, type) in extensionAliases {
    #expect(mediaTypeForExtension(suffix) == type)
    #expect(mediaTypeForExtension(String(suffix.dropFirst()).uppercased()) == type)
  }
  #expect(mediaTypeForExtension("unknown-xynolog-format") == nil)
  for row in mediaTypes {
    #expect(isSupportedMediaType(row.mediaType))
    #expect(extensionForMediaType(row.mediaType) == row.extension)
  }
}
