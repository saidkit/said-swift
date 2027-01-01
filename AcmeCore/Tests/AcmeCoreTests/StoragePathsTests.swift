import Foundation
import Testing

@testable import AcmeCore

@Suite struct StoragePathsTests {
    private let support = URL(filePath: "/Users/someone/Library/Application Support", directoryHint: .isDirectory)

    @Test func overrideSetUsesItsFolderAndASeparateSuite() throws {
        let paths = try StoragePaths.resolve(
            environment: [StoragePaths.overrideVariable: "/tmp/run-42"],
            bundleIdentifier: "com.example.Acme",
            applicationSupport: support
        )
        #expect(paths.dataRoot.path(percentEncoded: false) == "/tmp/run-42/")
        #expect(paths.defaultsSuite == .named("com.example.Acme.automated"))
        #expect(paths.isAutomated)
    }

    @Test func overrideRelativePathIsRejected() {
        #expect(throws: StoragePaths.ResolveError.overrideNotAbsolute("tmp/run-42")) {
            try StoragePaths.resolve(
                environment: [StoragePaths.overrideVariable: "tmp/run-42"],
                bundleIdentifier: "com.example.Acme",
                applicationSupport: support
            )
        }
    }

    @Test func overrideAbsentUsesApplicationSupportAndTheStandardSuite() throws {
        let paths = try StoragePaths.resolve(
            environment: ["HOME": "/Users/someone"],
            bundleIdentifier: "com.example.Acme",
            applicationSupport: support
        )
        #expect(paths.dataRoot == support.appending(path: "Acme", directoryHint: .isDirectory))
        #expect(paths.defaultsSuite == .standard)
        #expect(!paths.isAutomated)
    }
}
