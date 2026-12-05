// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "LightEngine",
    platforms: [
        .macOS(.v12),
    ],
    products: [
        .library(name: "LightEngine", targets: ["LightEngine"]),
        .executable(name: "lightctl", targets: ["lightctl"]),
    ],
    targets: [
        .target(name: "LightEngine"),
        .executableTarget(name: "lightctl", dependencies: ["LightEngine"]),
        .testTarget(name: "LightEngineTests", dependencies: ["LightEngine", "lightctl"]),
    ]
)
