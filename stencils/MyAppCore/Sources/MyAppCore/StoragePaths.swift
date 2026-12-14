import Foundation

/// Where the app's data and defaults live (ADR-SWIFT-S08).
///
/// An automated run sets `MYAPP_DATA` to an absolute folder: the data root is that folder and
/// the defaults suite is a separate one, so the run never touches the user's real store.
/// Pure: it reads only its inputs and creates no folder.
public struct StoragePaths: Equatable, Sendable {
    /// The environment variable that isolates an automated run.
    public static let overrideVariable = "MYAPP_DATA"
    /// The folder name under Application Support for a normal run.
    public static let productFolder = "MyApp"

    public enum DefaultsSuite: Equatable, Sendable {
        /// The app's own defaults domain.
        case standard
        /// A separate suite, for an automated run.
        case named(String)
    }

    public enum ResolveError: Error, Equatable {
        /// The override is set but is not an absolute path; refused rather than ignored,
        /// so a mistyped override never falls back to the user's real data.
        case overrideNotAbsolute(String)
    }

    public let dataRoot: URL
    public let defaultsSuite: DefaultsSuite

    /// True when the override is in force.
    public var isAutomated: Bool { defaultsSuite != .standard }

    public static func resolve(
        environment: [String: String],
        bundleIdentifier: String,
        applicationSupport: URL = .applicationSupportDirectory
    ) throws(ResolveError) -> StoragePaths {
        guard let override = environment[overrideVariable] else {
            return StoragePaths(
                dataRoot: applicationSupport.appending(path: productFolder, directoryHint: .isDirectory),
                defaultsSuite: .standard
            )
        }
        guard override.hasPrefix("/") else { throw .overrideNotAbsolute(override) }
        return StoragePaths(
            dataRoot: URL(filePath: override, directoryHint: .isDirectory).standardizedFileURL,
            defaultsSuite: .named("\(bundleIdentifier).automated")
        )
    }
}
