import Foundation
import SwiftUI
import UIKit

enum ClipFilter: String, CaseIterable, Identifiable {
    case all
    case pinned
    case links

    var id: String { rawValue }
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published var items: [ClipItem] = []
    @Published var settings: VaultSettings
    @Published var diagnostics: AppGroupDiagnostics
    @Published var searchText: String = ""
    @Published var selectedFilter: ClipFilter = .all
    @Published var selectedTag: String? = nil
    @Published var toastMessage: String?

    private let store: ClipVaultStore
    private var lastSeenChangeCount: Int = -1
    private var toastTask: Task<Void, Never>?

    init(store: ClipVaultStore = .shared) {
        self.store = store
        self.settings = store.loadSettings()
        self.diagnostics = store.diagnostics
        self.items = store.applyRetentionPolicy()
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

    var filteredItems: [ClipItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return items.filter { item in
            switch selectedFilter {
            case .all:
                break
            case .pinned:
                guard item.isPinned else { return false }
            case .links:
                guard item.kind == .link else { return false }
            }

            if let selectedTag {
                let matchesTag = item.tags.contains {
                    $0.caseInsensitiveCompare(selectedTag) == .orderedSame
                }
                guard matchesTag else { return false }
            }

            if query.isEmpty {
                return true
            }
            if item.content.lowercased().contains(query) {
                return true
            }
            if let title = item.displayTitle, title.lowercased().contains(query) {
                return true
            }
            return item.tags.contains { $0.lowercased().contains(query) }
        }
    }

    var pinnedFilteredItems: [ClipItem] {
        filteredItems.filter(\.isPinned)
    }

    var recentFilteredItems: [ClipItem] {
        filteredItems.filter { !$0.isPinned }
    }

    var unpinnedCount: Int {
        items.filter { !$0.isPinned }.count
    }

    func reload() {
        settings = store.loadSettings()
        diagnostics = store.diagnostics
        items = store.applyRetentionPolicy()
        if let selectedTag,
           !availableTags.contains(where: { $0.caseInsensitiveCompare(selectedTag) == .orderedSame }) {
            self.selectedTag = nil
        }
    }

    func handleSceneActive() {
        reload()
        if settings.autoCaptureOnOpen {
            captureFromPasteboard(userInitiated: false)
        }
    }

    /// Saves text delivered directly from SwiftUI `PasteButton` (zero iOS paste permission prompt).
    func handlePastedStrings(_ strings: [String]) {
        guard let text = strings.first(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
            showToast(L10n.toastClipboardEmpty(language))
            return
        }

        lastSeenChangeCount = UIPasteboard.general.changeCount
        let result = store.saveText(text, source: .app)
        items = store.loadItems()

        switch result {
        case .added:
            triggerHaptic(.light)
            showToast(L10n.toastSavedNew(language))
        case .movedToTop:
            triggerHaptic(.light)
            showToast(L10n.toastMovedToTop(language))
        case .ignoredEmpty:
            showToast(L10n.toastClipboardEmpty(language))
        }
    }

    func captureFromPasteboard(userInitiated: Bool) {
        let pasteboard = UIPasteboard.general
        let currentCount = pasteboard.changeCount

        if !userInitiated && currentCount == lastSeenChangeCount {
            return
        }

        guard pasteboard.hasStrings else {
            lastSeenChangeCount = currentCount
            if userInitiated {
                showToast(L10n.toastClipboardEmpty(language))
            }
            return
        }

        let clipboardText = pasteboard.string
        lastSeenChangeCount = pasteboard.changeCount

        guard let text = clipboardText,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            if userInitiated {
                showToast(L10n.toastClipboardEmpty(language))
            }
            return
        }

        let result = store.saveText(text, source: .app)
        items = store.loadItems()

        switch result {
        case .added:
            triggerHaptic(.light)
            showToast(L10n.toastSavedNew(language))
        case .movedToTop:
            if userInitiated {
                triggerHaptic(.light)
                showToast(L10n.toastMovedToTop(language))
            }
        case .ignoredEmpty:
            if userInitiated {
                showToast(L10n.toastClipboardEmpty(language))
            }
        }
    }

    func copyItem(_ item: ClipItem) {
        let pasteboard = UIPasteboard.general
        pasteboard.string = item.content
        lastSeenChangeCount = pasteboard.changeCount
        triggerHaptic(.light)
        showToast(L10n.toastCopied(language))
    }

    func addManualClip(content: String, title: String?, tags: [String], isPinned: Bool) {
        if store.addManualClip(content: content, title: title, tags: tags, isPinned: isPinned) != nil {
            ensureTagsRegistered(tags)
            items = store.loadItems()
            triggerHaptic(.light)
            showToast(L10n.toastSavedNew(language))
        }
    }

    func updateClip(id: UUID, content: String, title: String?, tags: [String], isPinned: Bool) {
        if store.updateClip(id: id, content: content, title: title, tags: tags, isPinned: isPinned) != nil {
            ensureTagsRegistered(tags)
            items = store.loadItems()
        }
    }

    func addCustomTag(_ rawTag: String) {
        let trimmed = rawTag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        updateSettings { s in
            if !s.customTags.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
                s.customTags.append(trimmed)
            }
        }
    }

    func removeCustomTag(_ tag: String) {
        updateSettings { s in
            s.customTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
        }
        if let selectedTag, selectedTag.caseInsensitiveCompare(tag) == .orderedSame {
            self.selectedTag = nil
        }
    }

    private func ensureTagsRegistered(_ tags: [String]) {
        let normalized = ClipItem.normalizeTags(tags)
        let missing = normalized.filter { tag in
            !settings.customTags.contains { $0.caseInsensitiveCompare(tag) == .orderedSame }
        }
        if !missing.isEmpty {
            updateSettings { s in
                s.customTags = ClipItem.normalizeTags(s.customTags + missing)
            }
        }
    }

    func togglePin(_ item: ClipItem) {
        if let updated = store.togglePin(id: item.id) {
            items = store.loadItems()
            triggerHaptic(.light)
            showToast(L10n.toastPinned(updated.isPinned, language))
        }
    }

    func deleteClip(_ item: ClipItem) {
        store.deleteClip(id: item.id)
        items = store.loadItems()
    }

    func clearUnpinned() {
        let removed = store.clearUnpinned()
        items = store.loadItems()
        showToast(L10n.toastClearedUnpinned(removed, language))
    }

    func updateSettings(_ mutate: (inout VaultSettings) -> Void) {
        var updated = settings
        mutate(&updated)
        settings = updated
        store.saveSettings(updated)
        items = store.loadItems()
    }

    func recheckAppGroup() {
        diagnostics = store.refreshContainerResolution()
        settings = store.loadSettings()
        items = store.applyRetentionPolicy()
    }

    func makeBackupDocument() -> ClipBackupDocument? {
        do {
            let data = try store.exportBackupData()
            return ClipBackupDocument(data: data)
        } catch {
            showToast("\(L10n.toastErrorPrefix(language))\(error.localizedDescription)")
            return nil
        }
    }

    func handleExportResult(_ result: Result<URL, Error>) {
        switch result {
        case .success:
            showToast(L10n.toastExportSuccess(language))
        case .failure(let error):
            showToast("\(L10n.toastErrorPrefix(language))\(error.localizedDescription)")
        }
    }

    func importBackup(from url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped {
                url.stopAccessingSecurityScopedResource()
            }
        }

        do {
            let data = try Data(contentsOf: url)
            let summary = try store.importBackupData(data, replaceExisting: false)
            settings = store.loadSettings()
            items = store.loadItems()
            triggerHaptic(.medium)
            showToast(L10n.toastImportResult(summary, language))
        } catch {
            showToast("\(L10n.toastErrorPrefix(language))\(error.localizedDescription)")
        }
    }

    func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    func showToast(_ message: String) {
        toastTask?.cancel()
        withAnimation(.easeInOut(duration: 0.2)) {
            toastMessage = message
        }
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.2)) {
                    self?.toastMessage = nil
                }
            }
        }
    }

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}
