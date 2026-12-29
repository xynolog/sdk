import Foundation
import Testing
import XynologProtocolData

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
  #expect(Set(mediaTypes.map(\.render)) == Set(RenderMode.allCases))
  #expect(Set(mediaTypes.map(\.mediaType)) == Set(SupportedMediaType.allCases.map(\.rawValue)))
  for row in mediaTypes {
    #expect(isSupportedMediaType(row.mediaType))
    #expect(extensionForMediaType(row.mediaType) == row.extension)
  }
}

@Test func aTypeTheRegistryHasNoRowForNamesNoFile() {
  for format in ["application/x-proprietary", ""] {
    #expect(extensionForMediaType(format) == nil)
    #expect(storageFileName("Notes", format: format) == nil)
  }
}

@Test func eachExtensionAliasNamesTheMediaTypeOfTheExtensionItSpells() throws {
  for (alias, stated) in extensionAliases {
    let row = try #require(mediaTypes.first { $0.extension == stated }, "\(alias) spells \(stated)")
    #expect(mediaTypeForExtension(alias) == row.mediaType, "\(alias) spells \(stated)")
    #expect(
      mediaTypeForExtension(String(alias.dropFirst()).uppercased()) == row.mediaType,
      "\(alias) spells \(stated)")
  }
  #expect(mediaTypeForExtension("unknown-xynolog-format") == nil)
}
