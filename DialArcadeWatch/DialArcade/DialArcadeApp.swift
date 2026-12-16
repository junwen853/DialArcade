import SwiftUI

@main
struct DialArcadeApp: App {
    @StateObject private var model = GameModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .tint(ArcadeStyle.gold)
                .preferredColorScheme(.dark)
                .onChange(of: scenePhase) { _, phase in model.changeActivity(phase == .active) }
        }
    }
}
