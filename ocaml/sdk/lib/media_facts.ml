(* Generated from media-types/registry.json; do not edit.
   Regenerate: make generate (codegen/lib/media_types/media_types.ml) *)

let types =
  [
    ("text/markdown", (".md", true, "decode", "text-selector"));
    ("text/plain", (".txt", true, "decode", "text-selector"));
    ("text/html", (".html", true, "decode", "text-selector"));
    ("application/json", (".json", false, "decode", "text-selector"));
    ("image/png", (".png", false, "none", "spatial"));
    ("image/jpeg", (".jpg", false, "none", "spatial"));
    ("application/pdf", (".pdf", false, "derived", "spatial"));
    ("text/css", (".css", false, "decode", "none"));
    ("text/csv", (".csv", false, "decode", "none"));
    ("text/xml", (".xml", false, "decode", "none"));
    ("application/xml", (".xml", false, "decode", "none"));
    ("application/yaml", (".yaml", false, "decode", "none"));
    ("application/x-yaml", (".yaml", false, "decode", "none"));
    ("text/javascript", (".js", false, "decode", "none"));
    ("application/javascript", (".js", false, "decode", "none"));
    ("text/x-typescript", (".ts", false, "decode", "none"));
    ("application/typescript", (".ts", false, "decode", "none"));
    ("text/x-python", (".py", false, "decode", "none"));
    ("text/x-java", (".java", false, "decode", "none"));
    ("text/x-c", (".c", false, "decode", "none"));
    ("text/x-c++", (".cpp", false, "decode", "none"));
    ("text/x-csharp", (".cs", false, "decode", "none"));
    ("text/x-go", (".go", false, "decode", "none"));
    ("text/x-rust", (".rs", false, "decode", "none"));
    ("text/x-ruby", (".rb", false, "decode", "none"));
    ("text/x-php", (".php", false, "decode", "none"));
    ("text/x-swift", (".swift", false, "decode", "none"));
    ("text/x-kotlin", (".kt", false, "decode", "none"));
    ("text/x-shell", (".sh", false, "decode", "none"));
    ("application/msword", (".doc", false, "none", "none"));
    ( "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
      (".docx", false, "none", "none") );
    ("application/vnd.ms-excel", (".xls", false, "none", "none"));
    ( "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      (".xlsx", false, "none", "none") );
    ("application/vnd.ms-powerpoint", (".ppt", false, "none", "none"));
    ( "application/vnd.openxmlformats-officedocument.presentationml.presentation",
      (".pptx", false, "none", "none") );
    ("application/zip", (".zip", false, "none", "none"));
    ("application/gzip", (".gz", false, "none", "none"));
    ("application/x-tar", (".tar", false, "none", "none"));
    ("application/x-7z-compressed", (".7z", false, "none", "none"));
    ("application/octet-stream", (".bin", false, "none", "none"));
    ("application/wasm", (".wasm", false, "none", "none"));
    ("image/gif", (".gif", false, "none", "spatial"));
    ("image/webp", (".webp", false, "none", "spatial"));
    ("image/svg+xml", (".svg", false, "none", "spatial"));
    ("image/bmp", (".bmp", false, "none", "spatial"));
    ("image/tiff", (".tiff", false, "none", "spatial"));
    ("image/x-icon", (".ico", false, "none", "spatial"));
    ("application/vnd.apple.drawing", (".drawing", false, "none", "none"));
    ( "application/vnd.xynolog.anchored-text+json",
      (".json", false, "none", "none") );
    ("video/mp4", (".mp4", false, "none", "media-fragment"));
    ("video/mpeg", (".mpeg", false, "none", "media-fragment"));
    ("video/webm", (".webm", false, "none", "media-fragment"));
    ("video/ogg", (".ogv", false, "none", "media-fragment"));
    ("video/quicktime", (".mov", false, "none", "media-fragment"));
    ("video/x-msvideo", (".avi", false, "none", "media-fragment"));
    ("audio/mpeg", (".mp3", false, "none", "media-fragment"));
    ("audio/wav", (".wav", false, "none", "media-fragment"));
    ("audio/ogg", (".ogg", false, "none", "media-fragment"));
    ("audio/webm", (".webm", false, "none", "media-fragment"));
    ("audio/aac", (".aac", false, "none", "media-fragment"));
    ("audio/flac", (".flac", false, "none", "media-fragment"));
    ("audio/mp4", (".m4a", false, "none", "media-fragment"));
    ("font/woff", (".woff", false, "none", "none"));
    ("font/woff2", (".woff2", false, "none", "none"));
    ("font/ttf", (".ttf", false, "none", "none"));
    ("font/otf", (".otf", false, "none", "none"));
  ]
