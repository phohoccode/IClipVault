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
                        self.isLocked = false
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
            ICVColors.groupedBackground
                .ignoresSafeArea()

            VStack(spacing: ICVSpacing.lg) {
                Image(systemName: "faceid")
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(ICVColors.accent)
                    .frame(width: 80, height: 80)
                    .background(
                        ICVColors.primarySurface,
                        in: RoundedRectangle(cornerRadius: ICVRadius.card, style: .continuous)
                    )
                    .accessibilityHidden(true)

                VStack(spacing: ICVSpacing.xs) {
                    Text(L10n.lockScreenTitle(language))
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(ICVColors.primaryText)

                    Text(L10n.lockScreenSubtitle(language))
                        .font(.subheadline)
                        .foregroundStyle(ICVColors.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, ICVSpacing.xxl)
                }

                if let errorMessage, !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(ICVColors.warning)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, ICVSpacing.xxl)
                }

                Button(action: onUnlock) {
                    Label(L10n.lockScreenUnlockButton(language), systemImage: "lock.open.fill")
                        .font(.body.weight(.semibold))
                        .frame(minWidth: 160, minHeight: ICVSpacing.minTouchTarget)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(ICVSpacing.xl)
        }
    }
}
