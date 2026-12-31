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
    @Published var selectedTag: String? = nil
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

    var availableTags: [String] {
        var merged = settings.customTags
        for item in items {
            for tag in item.tags {
                if !merged.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) {
                    merged.append(tag)
                }
            }
        }
        return merged
    }

    var visibleItems: [ClipItem] {
        items.filter { item in
            if selectedTab == .pinned && !item.isPinned {
                return false
            }
            if let selectedTag {
                let matches = item.tags.contains {
                    $0.caseInsensitiveCompare(selectedTag) == .orderedSame
                }
                if !matches { return false }
            }
            return true
        }
    }

    func refresh(hasFullAccess: Bool, needsInputModeSwitchKey: Bool) {
        self.hasFullAccess = hasFullAccess
        self.needsInputModeSwitchKey = needsInputModeSwitchKey
        self.diagnostics = store.refreshContainerResolution()
        self.settings = store.loadSettings()
        self.items = store.applyRetentionPolicy()
        if let selectedTag,
           !availableTags.contains(where: { $0.caseInsensitiveCompare(selectedTag) == .orderedSame }) {
            self.selectedTag = nil
        }
    }

    /// Saves text delivered directly by Apple's native `PasteButton` (zero permission popup).
    func handlePastedStrings(_ strings: [String]) {
        guard let rawText = strings.first(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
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

    func togglePin(_ item: ClipItem) {
        if let updated = store.togglePin(id: item.id) {
            self.items = store.loadItems()
            triggerHaptic()
            showStatus(L10n.toastPinned(updated.isPinned, language))
        }
    }

    func deleteClip(_ item: ClipItem) {
        store.deleteClip(id: item.id)
        self.items = store.loadItems()
        triggerHaptic()
        showStatus(L10n.toastDeleted(language))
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
