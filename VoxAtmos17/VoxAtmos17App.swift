import SwiftUI

@main
struct VoxAtmos17App: App {
    @StateObject private var model = AppModel()
    @StateObject private var player = PlayerController()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environmentObject(player)
                .task {
                    await model.bootstrap()
                }
        }
    }
}