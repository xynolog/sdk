// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "Xynolog",
  platforms: [.macOS(.v15), .iOS(.v18)],
  products: [
    .library(name: "Xynolog", targets: ["Xynolog"]),
    .library(name: "XynologTesting", targets: ["XynologTesting"]),
  ],
  dependencies: [
    .package(url: "https://github.com/apple/swift-crypto.git", from: "5.0.3"),
    .package(url: "https://github.com/apple/swift-nio.git", from: "2.104.0"),
    .package(url: "https://github.com/swift-server/async-http-client.git", from: "1.36.2"),
    .package(url: "https://github.com/open-telemetry/opentelemetry-swift.git", from: "3.0.0"),
  ],
  targets: [
    .executableTarget(
      name: "XynologWireDriver",
      dependencies: [
        "Xynolog",
        .product(name: "AsyncHTTPClient", package: "async-http-client"),
        .product(name: "OpenTelemetrySdk", package: "opentelemetry-swift"),
        .product(name: "OpenTelemetryProtocolExporterHTTP", package: "opentelemetry-swift"),
      ], path: "Conformance", exclude: ["launch.sh"], swiftSettings: [.treatAllWarnings(as: .error)]
    ),
    .target(
      name: "Xynolog",
      dependencies: [
        .product(name: "Crypto", package: "swift-crypto"),
        .product(name: "CryptoExtras", package: "swift-crypto"),
        .product(name: "NIOCore", package: "swift-nio"),
        .product(name: "AsyncHTTPClient", package: "async-http-client"),
        .product(name: "OpenTelemetryApi", package: "opentelemetry-swift"),
      ], swiftSettings: [.treatAllWarnings(as: .error)]),
    .target(
      name: "XynologTesting", dependencies: ["Xynolog"],
      swiftSettings: [.treatAllWarnings(as: .error)]),
    // The tests' reader of Protocol's printed tree. No product names it, so the package a release
    // publishes holds none of it; the SDK's artifact bundle carries it as a package of its own
    // (swift/scripts/distribution.sh).
    .target(
      name: "XynologProtocolData", dependencies: ["Xynolog"], path: "Tests/XynologProtocolData",
      swiftSettings: [.treatAllWarnings(as: .error)]),
    .testTarget(
      name: "XynologTests",
      dependencies: [
        .product(name: "Crypto", package: "swift-crypto"),
        .product(name: "CryptoExtras", package: "swift-crypto"),
        "Xynolog",
        "XynologProtocolData",
        "XynologTesting",
        .product(name: "AsyncHTTPClient", package: "async-http-client"),
        .product(name: "NIOPosix", package: "swift-nio"),
        .product(name: "NIOHTTP1", package: "swift-nio"),
        .product(name: "OpenTelemetrySdk", package: "opentelemetry-swift"),
      ],
      swiftSettings: [.treatAllWarnings(as: .error)]),
  ],
  swiftLanguageModes: [.v6]
)
