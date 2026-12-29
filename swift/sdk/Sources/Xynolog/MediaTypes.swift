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
/// A file name made from a resource's title, for whoever proposes where its content goes, or nil for a format the registry has no row for. A title with no letter a to z and no digit gives the extension alone, a hidden file's name, which a knowledge base refuses.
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
public func textSourceOf(_ format: String) -> TextSource {
  let base = baseMediaType(format)
  if let row = mediaTypes.first(where: { $0.mediaType == base }) { return row.textSource }
  return base.hasPrefix("text/") ? .decode : TextSource.none
}
/// Whether the anchored text of a file of a format says where each word is on its page: whether its
/// text is derived, and it is annotated by place.
public func yieldsGeometryOf(_ format: String) -> Bool {
  let base = baseMediaType(format)
  return mediaTypes.contains {
    $0.mediaType == base && $0.textSource == .derived && $0.anchoring == .spatial
  }
}
/// Whether a file of a format has its text in another, its anchored text: its bytes are not it.
public func derivesTextOf(_ format: String) -> Bool { textSourceOf(format) == .derived }
