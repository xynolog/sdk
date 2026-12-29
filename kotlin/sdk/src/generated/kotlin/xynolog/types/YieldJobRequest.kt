// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a `yield` job is asked to make, as everybody is told it, told apart by what it `yields`: all of its parameters but the `context` a resource is made from. */
@Generated
@Serializable(with = YieldJobRequestSerializer::class)
public sealed interface YieldJobRequest

@Generated
internal object YieldJobRequestSerializer : SignatureUnionSerializer<YieldJobRequest>(
    YieldJobRequest::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("yields", "title", "storageUri"),
                allowed = null,
                fixed = listOf("yields" to listOf(Literal.Text("resource")), "outputMediaType" to listOf(Literal.Text("text/plain"), Literal.Text("text/markdown"), Literal.Text("text/html"), Literal.Text("text/css"), Literal.Text("text/csv"), Literal.Text("text/xml"), Literal.Text("application/json"), Literal.Text("application/xml"), Literal.Text("application/yaml"), Literal.Text("application/x-yaml"), Literal.Text("application/pdf"), Literal.Text("application/msword"), Literal.Text("application/vnd.openxmlformats-officedocument.wordprocessingml.document"), Literal.Text("application/vnd.ms-excel"), Literal.Text("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"), Literal.Text("application/vnd.ms-powerpoint"), Literal.Text("application/vnd.openxmlformats-officedocument.presentationml.presentation"), Literal.Text("application/zip"), Literal.Text("application/gzip"), Literal.Text("application/x-tar"), Literal.Text("application/x-7z-compressed"), Literal.Text("application/octet-stream"), Literal.Text("application/wasm"), Literal.Text("image/png"), Literal.Text("image/jpeg"), Literal.Text("image/gif"), Literal.Text("image/webp"), Literal.Text("image/svg+xml"), Literal.Text("image/bmp"), Literal.Text("image/tiff"), Literal.Text("image/x-icon"), Literal.Text("application/vnd.apple.drawing"), Literal.Text("application/vnd.xynolog.anchored-text+json"), Literal.Text("video/mp4"), Literal.Text("video/mpeg"), Literal.Text("video/webm"), Literal.Text("video/ogg"), Literal.Text("video/quicktime"), Literal.Text("video/x-msvideo"), Literal.Text("audio/mpeg"), Literal.Text("audio/wav"), Literal.Text("audio/ogg"), Literal.Text("audio/webm"), Literal.Text("audio/aac"), Literal.Text("audio/flac"), Literal.Text("audio/mp4"), Literal.Text("text/javascript"), Literal.Text("application/javascript"), Literal.Text("text/x-typescript"), Literal.Text("application/typescript"), Literal.Text("text/x-python"), Literal.Text("text/x-java"), Literal.Text("text/x-c"), Literal.Text("text/x-c++"), Literal.Text("text/x-csharp"), Literal.Text("text/x-go"), Literal.Text("text/x-rust"), Literal.Text("text/x-ruby"), Literal.Text("text/x-php"), Literal.Text("text/x-swift"), Literal.Text("text/x-kotlin"), Literal.Text("text/x-shell"), Literal.Text("font/woff"), Literal.Text("font/woff2"), Literal.Text("font/ttf"), Literal.Text("font/otf"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("yields", "mediaType"),
                allowed = listOf("yields", "mediaType", "replaces"),
                fixed = listOf("yields" to listOf(Literal.Text("anchored-text")), "mediaType" to listOf(Literal.Text("application/pdf"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            GenerationJobRequest.serializer(),
            AnchoredTextJobParams.serializer(),
        )
    },
)
