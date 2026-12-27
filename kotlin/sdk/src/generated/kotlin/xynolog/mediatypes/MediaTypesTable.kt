// Generated from protocol/specs/src/media-types/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/media_types/kotlin.ml)

package xynolog.mediatypes

/** Where a type's text comes from: decoded from its own bytes, derived by reading them, or nowhere. */
internal enum class TextSource(
    /** The word as the registry spells it. */
    val word: String,
) {
    Decode("decode"),
    Derived("derived"),
    None("none"),
}

/** How an annotation is anchored in a type: by character offsets, by geometry, by time, or not at all. */
internal enum class AnchoringModel(
    /** The word as the registry spells it. */
    val word: String,
) {
    TextSelector("text-selector"),
    Spatial("spatial"),
    MediaFragment("media-fragment"),
    None("none"),
}

/** The registry, in its own order: 66 media types. */
internal val MEDIA_TYPES: List<MediaType> = listOf(
    MediaType("text/markdown", ".md", TextSource.Decode, AnchoringModel.TextSelector, true, true),
    MediaType("text/plain", ".txt", TextSource.Decode, AnchoringModel.TextSelector, true, true),
    MediaType("text/html", ".html", TextSource.Decode, AnchoringModel.TextSelector, true, false),
    MediaType("application/json", ".json", TextSource.Decode, AnchoringModel.TextSelector, false, false),
    MediaType("image/png", ".png", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("image/jpeg", ".jpg", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("application/pdf", ".pdf", TextSource.Derived, AnchoringModel.Spatial, false, true),
    MediaType("text/css", ".css", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/csv", ".csv", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/xml", ".xml", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("application/xml", ".xml", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("application/yaml", ".yaml", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("application/x-yaml", ".yaml", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/javascript", ".js", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("application/javascript", ".js", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-typescript", ".ts", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("application/typescript", ".ts", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-python", ".py", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-java", ".java", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-c", ".c", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-c++", ".cpp", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-csharp", ".cs", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-go", ".go", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-rust", ".rs", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-ruby", ".rb", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-php", ".php", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-swift", ".swift", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-kotlin", ".kt", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("text/x-shell", ".sh", TextSource.Decode, AnchoringModel.None, false, false),
    MediaType("application/msword", ".doc", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/vnd.openxmlformats-officedocument.wordprocessingml.document", ".docx", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/vnd.ms-excel", ".xls", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", ".xlsx", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/vnd.ms-powerpoint", ".ppt", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/vnd.openxmlformats-officedocument.presentationml.presentation", ".pptx", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/zip", ".zip", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/gzip", ".gz", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/x-tar", ".tar", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/x-7z-compressed", ".7z", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/octet-stream", ".bin", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/wasm", ".wasm", TextSource.None, AnchoringModel.None, false, false),
    MediaType("image/gif", ".gif", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("image/webp", ".webp", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("image/svg+xml", ".svg", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("image/bmp", ".bmp", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("image/tiff", ".tiff", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("image/x-icon", ".ico", TextSource.None, AnchoringModel.Spatial, false, false),
    MediaType("application/vnd.apple.drawing", ".drawing", TextSource.None, AnchoringModel.None, false, false),
    MediaType("application/vnd.xynolog.anchored-text+json", ".json", TextSource.None, AnchoringModel.None, false, false),
    MediaType("video/mp4", ".mp4", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("video/mpeg", ".mpeg", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("video/webm", ".webm", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("video/ogg", ".ogv", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("video/quicktime", ".mov", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("video/x-msvideo", ".avi", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("audio/mpeg", ".mp3", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("audio/wav", ".wav", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("audio/ogg", ".ogg", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("audio/webm", ".webm", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("audio/aac", ".aac", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("audio/flac", ".flac", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("audio/mp4", ".m4a", TextSource.None, AnchoringModel.MediaFragment, false, false),
    MediaType("font/woff", ".woff", TextSource.None, AnchoringModel.None, false, false),
    MediaType("font/woff2", ".woff2", TextSource.None, AnchoringModel.None, false, false),
    MediaType("font/ttf", ".ttf", TextSource.None, AnchoringModel.None, false, false),
    MediaType("font/otf", ".otf", TextSource.None, AnchoringModel.None, false, false),
)
