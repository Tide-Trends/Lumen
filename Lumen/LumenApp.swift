import SwiftUI

@main
struct LumenApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .tint(Theme.Palette.accent)
                .preferredColorScheme(.dark)
        }
    }
}
