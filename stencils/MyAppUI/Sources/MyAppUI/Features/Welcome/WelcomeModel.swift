import Observation

/// Replace with the first real feature. Present so `make unit-ui` is non-vacuous.
@Observable
final class WelcomeModel {
    private(set) var isStarted = false

    func start() { isStarted = true }
}
