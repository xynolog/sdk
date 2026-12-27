// Code generated from protocol/specs/src/media-types/registry.json — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/media_types/media_types.ml)
// The TypeScript (typescript/core/src/media-type-registry.ts) and Rust
// (xynolog::media_types) SDKs generate from the same registry.

package mediatypes

const (
	TextSourceDecode  TextSource = "decode"
	TextSourceDerived TextSource = "derived"
	TextSourceNone    TextSource = "none"
)

const (
	AnchoringTextSelector  Anchoring = "text-selector"
	AnchoringSpatial       Anchoring = "spatial"
	AnchoringMediaFragment Anchoring = "media-fragment"
	AnchoringNone          Anchoring = "none"
)

// Rows is the registry, in its own order: 66 media types. The order is
// read: two types that share an extension resolve, from the extension, to the
// first row that states it.
var Rows = []Row{
	{MediaType: "text/markdown", Extension: ".md", TextSource: TextSourceDecode, Anchoring: AnchoringTextSelector, Authorable: true},
	{MediaType: "text/plain", Extension: ".txt", TextSource: TextSourceDecode, Anchoring: AnchoringTextSelector, Authorable: true},
	{MediaType: "text/html", Extension: ".html", TextSource: TextSourceDecode, Anchoring: AnchoringTextSelector, Authorable: true},
	{MediaType: "application/json", Extension: ".json", TextSource: TextSourceDecode, Anchoring: AnchoringTextSelector, Authorable: false},
	{MediaType: "image/png", Extension: ".png", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "image/jpeg", Extension: ".jpg", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "application/pdf", Extension: ".pdf", TextSource: TextSourceDerived, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "text/css", Extension: ".css", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/csv", Extension: ".csv", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/xml", Extension: ".xml", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/xml", Extension: ".xml", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/yaml", Extension: ".yaml", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/x-yaml", Extension: ".yaml", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/javascript", Extension: ".js", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/javascript", Extension: ".js", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-typescript", Extension: ".ts", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/typescript", Extension: ".ts", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-python", Extension: ".py", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-java", Extension: ".java", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-c", Extension: ".c", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-c++", Extension: ".cpp", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-csharp", Extension: ".cs", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-go", Extension: ".go", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-rust", Extension: ".rs", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-ruby", Extension: ".rb", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-php", Extension: ".php", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-swift", Extension: ".swift", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-kotlin", Extension: ".kt", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "text/x-shell", Extension: ".sh", TextSource: TextSourceDecode, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/msword", Extension: ".doc", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/vnd.openxmlformats-officedocument.wordprocessingml.document", Extension: ".docx", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/vnd.ms-excel", Extension: ".xls", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", Extension: ".xlsx", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/vnd.ms-powerpoint", Extension: ".ppt", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/vnd.openxmlformats-officedocument.presentationml.presentation", Extension: ".pptx", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/zip", Extension: ".zip", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/gzip", Extension: ".gz", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/x-tar", Extension: ".tar", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/x-7z-compressed", Extension: ".7z", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/octet-stream", Extension: ".bin", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/wasm", Extension: ".wasm", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "image/gif", Extension: ".gif", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "image/webp", Extension: ".webp", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "image/svg+xml", Extension: ".svg", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "image/bmp", Extension: ".bmp", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "image/tiff", Extension: ".tiff", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "image/x-icon", Extension: ".ico", TextSource: TextSourceNone, Anchoring: AnchoringSpatial, Authorable: false},
	{MediaType: "application/vnd.apple.drawing", Extension: ".drawing", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "application/vnd.xynolog.anchored-text+json", Extension: ".json", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "video/mp4", Extension: ".mp4", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "video/mpeg", Extension: ".mpeg", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "video/webm", Extension: ".webm", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "video/ogg", Extension: ".ogv", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "video/quicktime", Extension: ".mov", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "video/x-msvideo", Extension: ".avi", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "audio/mpeg", Extension: ".mp3", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "audio/wav", Extension: ".wav", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "audio/ogg", Extension: ".ogg", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "audio/webm", Extension: ".webm", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "audio/aac", Extension: ".aac", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "audio/flac", Extension: ".flac", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "audio/mp4", Extension: ".m4a", TextSource: TextSourceNone, Anchoring: AnchoringMediaFragment, Authorable: false},
	{MediaType: "font/woff", Extension: ".woff", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "font/woff2", Extension: ".woff2", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "font/ttf", Extension: ".ttf", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
	{MediaType: "font/otf", Extension: ".otf", TextSource: TextSourceNone, Anchoring: AnchoringNone, Authorable: false},
}

// ExtensionAliases are other spellings of an extension, each with the one a
// row states.
var ExtensionAliases = map[string]string{
	".markdown": ".md",
	".htm":      ".html",
	".jpeg":     ".jpg",
	".yml":      ".yaml",
}
