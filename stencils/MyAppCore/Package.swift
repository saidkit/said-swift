// swift-tools-version: 6.0
// The logic tier (ADR-SWIFT-S11 rule 2): no AppKit, tested by `make unit` without the app host.
import PackageDescription

let package = Package(
    name: "MyAppCore",
    platforms: [.macOS(.v14)],  // matches MACOSX_DEPLOYMENT_TARGET in Project-Base.xcconfig
    products: [
        .library(name: "MyAppCore", targets: ["MyAppCore"])
    ],
    targets: [
        .target(
            name: "MyAppCore",
            swiftSettings: [
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("MemberImportVisibility"),
            ]
        ),
        .testTarget(name: "MyAppCoreTests", dependencies: ["MyAppCore"]),
    ]
)
