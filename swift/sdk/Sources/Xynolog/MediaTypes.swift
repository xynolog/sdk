import Foundation

public func baseMediaType(_ format: String) -> String {
  String(format.prefix { $0 != ";" }).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
}
public func isSupportedMediaType(_ format: String) -> Bool {
  mediaTypes.contains { $0.mediaType == format }
}
public func cloneFormat(_ source: String?) -> String {
  let base = baseMediaType(source ?? "text/plain")
  return mediaTypes.contains { $0.mediaType == base && $0.authorable } ? base : "text/plain"
}
/// The extension a file of a format takes, with its dot, or nil for a type the registry has no row for.
public func extensionForMediaType(_ format: String) -> String? {
  mediaTypes.first { $0.mediaType == baseMediaType(format) }?.extension
}
public func mediaTypeForExtension(_ ext: String) -> String? {
  let lower = ext.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
  let dotted = lower.hasPrefix(".") ? lower : "." + lower
  // An alias, keyed with its leading dot, names the extension a row states.
  let stated = extensionAliases[dotted] ?? dotted
  return mediaTypes.first { $0.extension == stated }?.mediaType
}
/// The name content is stored under, or nil for a format the registry has no row for.
public func storageFileName(_ name: String, format: String) -> String? {
  guard let fileExtension = extensionForMediaType(format) else { return nil }
  var slug = ""
  var separated = true
  for point in name.lowercased().unicodeScalars {
    if (97...122).contains(point.value) || (48...57).contains(point.value) {
      slug.unicodeScalars.append(point)
      separated = false
    } else if !separated {
      slug += "-"
      separated = true
    }
  }
  if slug.hasSuffix("-") { slug.removeLast() }
  return slug + fileExtension
}
/// Where content is stored, at the root of the working tree, or nil for a format the registry has no row for.
public func storageURI(_ name: String, format: String) -> String? {
  storageFileName(name, format: format).map { "file://" + $0 }
}
public func textSourceOf(_ format: String) -> TextSource {
  let base = baseMediaType(format)
  if let row = mediaTypes.first(where: { $0.mediaType == base }) { return row.textSource }
  return base.hasPrefix("text/") ? .decode : TextSource.none
}
public func yieldsGeometryOf(_ format: String) -> Bool {
  switch textSourceOf(format) {
  case .decode, TextSource.none: false
  case .pdfTextLayer: true
  }
}
public func derivesTextOf(_ format: String) -> Bool {
  switch textSourceOf(format) {
  case .decode, TextSource.none: false
  case .pdfTextLayer: true
  }
}
