import Foundation
import LocalAuthentication
import SwiftUI

@MainActor
final class FaceIDLockManager: ObservableObject {
    @Published var isLocked: Bool = false
    @Published var isAuthenticating: Bool = false
    @Published var lastErrorMessage: String?

    func syncInitialLockState(requireFaceID: Bool) {
        if requireFaceID {
            isLocked = true
        } else {
            isLocked = false
            lastErrorMessage = nil
        }
    }

    func lockIfNeeded(requireFaceID: Bool) {
        if requireFaceID {
            isLocked = true
            lastErrorMessage = nil
        } else {
            isLocked = false
        }
    }

    func authenticate(language: AppLanguage) {
        guard isLocked, !isAuthenticating else { return }

        let context = LAContext()
        var authError: NSError?
        let policy: LAPolicy = .deviceOwnerAuthentication

        guard context.canEvaluatePolicy(policy, error: &authError) else {
            // If device has neither biometrics nor passcode configured, unlock gracefully.
            isLocked = false
            return
        }

        isAuthenticating = true
        lastErrorMessage = nil
        let reason = L10n.faceIDReason(language)

        Task {
            do {
                let success = try await context.evaluatePolicy(policy, localizedReason: reason)
                await MainActor.run {
                    self.isAuthenticating = false
                    if success {
                        withAnimation(.easeOut(duration: 0.2)) {
                            self.isLocked = false
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    self.isAuthenticating = false
                    self.lastErrorMessage = error.localizedDescription
                }
            }
        }
    }
}

struct LockScreenOverlayView: View {
    let language: AppLanguage
    let errorMessage: String?
    let onUnlock: () -> Void

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Image(systemName: "faceid")
                    .font(.system(size: 52, weight: .light))
                    .foregroundStyle(Color.accentColor)
                    .padding(22)
                    .icvGlassRoundedRect(
                        cornerRadius: 26,
                        interactive: false,
                        fallback: Color(uiColor: .secondarySystemGroupedBackground)
                    )

                VStack(spacing: 6) {
                    Text(L10n.lockScreenTitle(language))
                        .font(.title2.weight(.bold))
                    Text(L10n.lockScreenSubtitle(language))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                }

                if let errorMessage, !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Button(action: onUnlock) {
                    Label(L10n.lockScreenUnlockButton(language), systemImage: "lock.open.fill")
                        .font(.headline)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 12)
                }
                .icvGlassCapsule(
                    interactive: true,
                    fallback: Color.accentColor.opacity(0.16)
                )
                .padding(.top, 4)
            }
        }
    }
}
