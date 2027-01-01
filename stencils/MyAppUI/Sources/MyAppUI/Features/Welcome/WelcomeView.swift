import SwiftUI

struct WelcomeView: View {
    let model: WelcomeModel

    var body: some View {
        VStack(spacing: 12) {
            Text(model.isStarted ? "Started" : "Welcome")
            Button("Start") { model.start() }
                .keyboardShortcut(.defaultAction)
                .disabled(model.isStarted)
        }
        .frame(width: 240, height: 120)
    }
}
