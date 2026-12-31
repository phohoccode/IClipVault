import Foundation
import SwiftUI
import UIKit

enum KeyboardTab: String, CaseIterable, Identifiable {
    case recent
    case pinned

    var id: String { rawValue }
}

@MainActor
final class KeyboardViewModel: ObservableObject {
    @Published var items: [ClipItem] = []
    @Published var settings: VaultSettings
    @Published var diagnostics: AppGroupDiagnostics
    @Published var selectedTab: KeyboardTab = .recent
    @Published var hasFullAccess: Bool = false
    @Published var needsInputModeSwitchKey: Bool = true
    @Published var statusBanner: String?

    private let store: ClipVaultStore
    private var statusTask: Task<Void, Never>?

    init(store: ClipVaultStore = .shared) {
        self.store = store
        self.settings = store.loadSettings()
        self.diagnostics = store.diagnostics
    }

    var language: AppLanguage {
        settings.language
    }

    var visibleItems: [ClipItem] {
        switch selectedTab {
        case .recent:
            return items
        case .pinned:
            return items.filter(\.isPinned)
        }
    }

    func refresh(hasFullAccess: Bool, needsInputModeSwitchKey: Bool) {
        self.hasFullAccess = hasFullAccess
        self.needsInputModeSwitchKey = needsInputModeSwitchKey
        self.diagnostics = store.refreshContainerResolution()
        self.settings = store.loadSettings()
        self.items = store.loadItems()
    }

    func saveCurrentClipboard() {
        guard hasFullAccess else {
            showStatus(L10n.keyboardNoFullAccessTitle(language))
            return
        }

        guard let rawText = UIPasteboard.general.string,
              !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showStatus(L10n.toastClipboardEmpty(language))
            return
        }

        let result = store.saveText(rawText, source: .keyboard)
        self.items = store.loadItems()

        switch result {
        case .added:
            triggerHaptic()
            showStatus(L10n.toastSavedNew(language))
        case .movedToTop:
            triggerHaptic()
            showStatus(L10n.toastMovedToTop(language))
        case .ignoredEmpty:
            showStatus(L10n.toastClipboardEmpty(language))
        }
    }

    func notifyInserted() {
        triggerHaptic()
        showStatus(L10n.toastInserted(language))
    }

    func showStatus(_ message: String) {
        statusTask?.cancel()
        withAnimation(.easeInOut(duration: 0.15)) {
            statusBanner = message
        }
        statusTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.15)) {
                    self?.statusBanner = nil
                }
            }
        }
    }

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}
