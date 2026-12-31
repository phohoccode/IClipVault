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
    @Published var selectedCategory: String? = nil
    @Published var isSearching: Bool = false
    @Published var searchQuery: String = ""
    @Published var displayLimit: Int = 30
    @Published var hasFullAccess: Bool = false
    @Published var needsInputModeSwitchKey: Bool = true
    @Published var statusMessage: String?

    private let store: ClipVaultStore
    private var statusTask: Task<Void, Never>?
    private var loadTask: Task<Void, Never>?
    private var lastSeenChangeCount: Int = -1

    init(store: ClipVaultStore = .shared) {
        self.store = store
        self.settings = VaultSettings()
        self.diagnostics = store.diagnostics
    }

    var language: AppLanguage {
        settings.language
    }

    var availableCategories: [String] {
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

    var filteredItems: [ClipItem] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return items.filter { item in
            if selectedTab == .pinned && !item.isPinned {
                return false
            }
            if let selectedCategory {
                let matches = item.tags.contains {
                    $0.caseInsensitiveCompare(selectedCategory) == .orderedSame
                }
                if !matches { return false }
            }
            if !query.isEmpty {
                let inContent = item.content.lowercased().contains(query)
                let inTitle = item.displayTitle?.lowercased().contains(query) ?? false
                let inTags = item.tags.contains { $0.lowercased().contains(query) }
                if !(inContent || inTitle || inTags) {
                    return false
                }
            }
            return true
        }
    }

    var visibleItems: [ClipItem] {
        Array(filteredItems.prefix(displayLimit))
    }

    var remainingCount: Int {
        max(0, filteredItems.count - visibleItems.count)
    }

    /// Loads vault data asynchronously off the main thread to keep keyboard startup instant.
    func refreshAsync(hasFullAccess: Bool, needsInputModeSwitchKey: Bool) {
        self.hasFullAccess = hasFullAccess
        self.needsInputModeSwitchKey = needsInputModeSwitchKey

        loadTask?.cancel()
        let storeRef = self.store
        loadTask = Task.detached(priority: .userInitiated) { [weak self] in
            let diag = storeRef.refreshContainerResolution()
            storeRef.recordKeyboardHeartbeat(hasFullAccess: hasFullAccess)
            let loadedSettings = storeRef.loadSettings()
            let loadedItems = storeRef.applyRetentionPolicy()

            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard let self else { return }
                self.diagnostics = diag
                self.settings = loadedSettings
                self.items = loadedItems
                if let selectedCategory = self.selectedCategory,
                   !self.availableCategories.contains(where: { $0.caseInsensitiveCompare(selectedCategory) == .orderedSame }) {
                    self.selectedCategory = nil
                }
                if hasFullAccess && loadedSettings.autoCaptureOnKeyboardOpen {
                    self.autoCaptureFromPasteboardIfNeeded()
                }
            }
        }
    }

    func showMore() {
        displayLimit += 30
    }

    func toggleSearch() {
        isSearching.toggle()
        if !isSearching {
            searchQuery = ""
        }
    }

    func appendSearchCharacter(_ char: String) {
        searchQuery.append(char)
    }

    func deleteSearchCharacter() {
        if !searchQuery.isEmpty {
            searchQuery.removeLast()
        }
    }

    func clearSearch() {
        searchQuery = ""
    }

    /// Captures newly copied clipboard text automatically when the keyboard opens (if enabled in Settings).
    private func autoCaptureFromPasteboardIfNeeded() {
        let pasteboard = UIPasteboard.general
        let currentCount = pasteboard.changeCount
        guard currentCount != lastSeenChangeCount else { return }

        guard pasteboard.hasStrings else {
            lastSeenChangeCount = currentCount
            return
        }

        let clipboardText = pasteboard.string
        lastSeenChangeCount = pasteboard.changeCount

        guard let rawText = clipboardText,
              !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        guard store.shouldAutoCapture(rawText) else {
            return
        }

        let result = store.saveText(rawText, source: .keyboard)
        self.items = store.loadItems()

        if case .added = result {
            triggerHaptic()
            showStatus(L10n.toastSavedNew(language))
        }
    }

    /// Saves text delivered directly by Apple's native `PasteButton` (zero permission popup).
    func handlePastedStrings(_ strings: [String]) {
        lastSeenChangeCount = UIPasteboard.general.changeCount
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
        if isSearching {
            isSearching = false
            searchQuery = ""
        }
        showStatus(L10n.toastInserted(language))
    }

    func showStatus(_ message: String) {
        statusTask?.cancel()
        statusMessage = message
        statusTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self?.statusMessage = nil
            }
        }
    }

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}
