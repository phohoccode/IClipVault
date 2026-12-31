import SwiftUI

@main
struct IClipVaultApp: App {
    @StateObject private var viewModel = AppViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(viewModel)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        viewModel.handleSceneActive()
                    }
                }
                .onAppear {
                    viewModel.handleSceneActive()
                }
        }
    }
}
