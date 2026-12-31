import SwiftUI

@main
struct IClipVaultApp: App {
    @StateObject private var viewModel = AppViewModel()
    @StateObject private var lockManager = FaceIDLockManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ZStack {
                MainTabView()
                    .environmentObject(viewModel)
                    .blur(radius: lockManager.isLocked ? 14 : 0)
                    .allowsHitTesting(!lockManager.isLocked)

                if lockManager.isLocked {
                    LockScreenOverlayView(
                        language: viewModel.language,
                        errorMessage: lockManager.lastErrorMessage,
                        onUnlock: {
                            lockManager.authenticate(language: viewModel.language)
                        }
                    )
                    .transition(.opacity)
                }
            }
            .preferredColorScheme(viewModel.settings.appearance.colorScheme)
            .onAppear {
                lockManager.syncInitialLockState(requireFaceID: viewModel.settings.requireFaceID)
                if lockManager.isLocked {
                    lockManager.authenticate(language: viewModel.language)
                } else {
                    viewModel.handleSceneActive()
                }
            }
            .onChange(of: scenePhase) { _, newPhase in
                switch newPhase {
                case .background:
                    lockManager.lockIfNeeded(requireFaceID: viewModel.settings.requireFaceID)
                case .active:
                    if lockManager.isLocked {
                        lockManager.authenticate(language: viewModel.language)
                    } else {
                        viewModel.handleSceneActive()
                    }
                default:
                    break
                }
            }
            .onChange(of: lockManager.isLocked) { _, isLocked in
                if !isLocked {
                    viewModel.handleSceneActive()
                }
            }
        }
    }
}
