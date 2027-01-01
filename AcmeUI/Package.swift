// swift-tools-version: 6.2
// The view tier (ADR-SWIFT-S11 rule 1b): the app's features and views, tested by `make unit-ui`
// in the test's own process. The app target is a shell that links this package.
import PackageDescription

/// The app target's concurrency posture (Project-Base.xcconfig), stated for the package.
let appSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("MemberImportVisibility"),
    // As the app target: warnings are errors in Release (Acme-Release.xcconfig).
    .treatAllWarnings(as: .error, .when(configuration: .release)),
]

let package = Package(
    name: "AcmeUI",
    platforms: [.macOS(.v14)],  // matches MACOSX_DEPLOYMENT_TARGET in Project-Base.xcconfig
    products: [
        .library(name: "AcmeUI", targets: ["AcmeUI"])
    ],
    dependencies: [
        .package(path: "../AcmeCore")
    ],
    targets: [
        .target(
            name: "AcmeUI",
            dependencies: [.product(name: "AcmeCore", package: "AcmeCore")],
            swiftSettings: appSettings
        ),
        .testTarget(name: "AcmeViewTests", dependencies: ["AcmeUI"], swiftSettings: appSettings),
    ]
)
