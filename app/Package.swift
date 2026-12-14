// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ScrollTune",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "ScrollCore"),
        .executableTarget(name: "ScrollTune", dependencies: ["ScrollCore"]),
        .testTarget(name: "ScrollCoreTests", dependencies: ["ScrollCore"]),
        .testTarget(name: "ScrollTuneTests", dependencies: ["ScrollTune"])
    ]
)
