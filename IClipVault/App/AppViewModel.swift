import Foundation
import SwiftUI
import UIKit

enum ClipFilter: String, CaseIterable, Identifiable {
    case all
    case pinned
    case links

    var id: String { rawValue }
}

struct ClipTimeSection: Identifiable {
    let bucket: ClipTimeBucket
    let items: [ClipItem]

    var id: Int { bucket.id }
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published var items: [ClipItem] = []
    @Published var settings: VaultSettings
    @Published var diagnostics: AppGroupDiagnostics
    @Published var keyboardHeartbeat: KeyboardHeartbeat?
    @Published var searchText: String = ""
    @Published var selectedFilter: ClipFilter = .all
    @Published var selectedCategory: String? = nil
    @Published var feedbackMessage: String?

    private let store: ClipVaultStore
    private var lastSeenChangeCount: Int = -1
    private var feedbackTask: Task<Void, Never>?

    init(store: ClipVaultStore = .shared) {
        self.store = store
        self.settings = store.loadSettings()
        self.diagnostics = store.diagnostics
        self.keyboardHeartbeat = store.loadKeyboardHeartbeat()
        self.items = store.applyRetentionPolicy()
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

            if let selectedCategory {
                let matches = item.tags.contains {
                    $0.caseInsensitiveCompare(selectedCategory) == .orderedSame
                }
                guard matches else { return false }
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

    var recentTimeSections: [ClipTimeSection] {
        let unpinned = filteredItems.filter { !$0.isPinned }
        let now = Date()
        let calendar = Calendar.current

        var grouped: [ClipTimeBucket: [ClipItem]] = [:]
        for item in unpinned {
            let bucket = ClipTimeBucket.bucket(for: item.updatedAt, relativeTo: now, calendar: calendar)
            grouped[bucket, default: []].append(item)
        }

        return ClipTimeBucket.allCases.compactMap { bucket in
            guard let bucketItems = grouped[bucket], !bucketItems.isEmpty else {
                return nil
            }
            return ClipTimeSection(bucket: bucket, items: bucketItems)
        }
    }

    var unpinnedCount: Int {
        items.filter { !$0.isPinned }.count
    }

    func items(inCategory category: String) -> [ClipItem] {
        items.filter { item in
            item.tags.contains { $0.caseInsensitiveCompare(category) == .orderedSame }
        }
    }

    func clipCount(forCategory category: String) -> Int {
        items(inCategory: category).count
    }

    func style(forCategory category: String) -> CategoryStyle {
        settings.style(for: category)
    }

    func reload() {
        settings = store.loadSettings()
        diagnostics = store.diagnostics
        keyboardHeartbeat = store.loadKeyboardHeartbeat()
        items = store.applyRetentionPolicy()
        if let selectedCategory,
           !availableCategories.contains(where: { $0.caseInsensitiveCompare(selectedCategory) == .orderedSame }) {
            self.selectedCategory = nil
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
            showFeedback(L10n.toastClipboardEmpty(language))
            return
        }

        lastSeenChangeCount = UIPasteboard.general.changeCount
        let result = store.saveText(text, source: .app)
        items = store.loadItems()

        switch result {
        case .added:
            triggerHaptic(.light)
            showFeedback(L10n.toastSavedNew(language))
        case .movedToTop:
            triggerHaptic(.light)
            showFeedback(L10n.toastMovedToTop(language))
        case .ignoredEmpty:
            showFeedback(L10n.toastClipboardEmpty(language))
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
                showFeedback(L10n.toastClipboardEmpty(language))
            }
            return
        }

        let clipboardText = pasteboard.string
        lastSeenChangeCount = pasteboard.changeCount

        guard let text = clipboardText,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            if userInitiated {
                showFeedback(L10n.toastClipboardEmpty(language))
            }
            return
        }

        if !userInitiated && !store.shouldAutoCapture(text) {
            return
        }

        let result = store.saveText(text, source: .app)
        items = store.loadItems()

        switch result {
        case .added:
            triggerHaptic(.light)
            showFeedback(L10n.toastSavedNew(language))
        case .movedToTop:
            if userInitiated {
                triggerHaptic(.light)
                showFeedback(L10n.toastMovedToTop(language))
            }
        case .ignoredEmpty:
            if userInitiated {
                showFeedback(L10n.toastClipboardEmpty(language))
            }
        }
    }

    func copyItem(_ item: ClipItem) {
        let pasteboard = UIPasteboard.general
        pasteboard.string = item.content
        lastSeenChangeCount = pasteboard.changeCount
        store.markClipboardHandled(item.content)
        triggerHaptic(.light)
        showFeedback(L10n.toastCopied(language))
    }

    func addManualClip(content: String, title: String?, tags: [String], isPinned: Bool) {
        if store.addManualClip(content: content, title: title, tags: tags, isPinned: isPinned) != nil {
            ensureCategoriesRegistered(tags)
            items = store.loadItems()
            triggerHaptic(.light)
            showFeedback(L10n.toastSavedNew(language))
        }
    }

    func updateClip(id: UUID, content: String, title: String?, tags: [String], isPinned: Bool) {
        if store.updateClip(id: id, content: content, title: title, tags: tags, isPinned: isPinned) != nil {
            ensureCategoriesRegistered(tags)
            items = store.loadItems()
        }
    }

    func moveClip(_ item: ClipItem, toCategory category: String?) {
        store.setCategory(for: item.id, category: category)
        items = store.loadItems()
        triggerHaptic(.light)
        showFeedback(L10n.toastMovedCategory(category, language))
    }

    func addCategory(name: String, style: CategoryStyle? = nil) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        updateSettings { s in
            if !s.customTags.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
                s.customTags.append(trimmed)
            }
            if let style {
                s.categoryStyles[trimmed] = style
            }
        }
    }

    func renameCategory(from oldName: String, to newName: String, style: CategoryStyle) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        store.renameCategory(from: oldName, to: trimmed, style: style)
        settings = store.loadSettings()
        items = store.loadItems()
        if let selectedCategory, selectedCategory.caseInsensitiveCompare(oldName) == .orderedSame {
            self.selectedCategory = trimmed
        }
    }

    func moveCategories(from source: IndexSet, to destination: Int) {
        updateSettings { s in
            s.customTags.move(fromOffsets: source, toOffset: destination)
        }
    }

    func deleteCategory(_ name: String) {
        store.deleteCategory(name, removeFromClips: true)
        settings = store.loadSettings()
        items = store.loadItems()
        if let selectedCategory, selectedCategory.caseInsensitiveCompare(name) == .orderedSame {
            self.selectedCategory = nil
        }
        showFeedback(L10n.toastDeleted(language))
    }

    private func ensureCategoriesRegistered(_ tags: [String]) {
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
            showFeedback(L10n.toastPinned(updated.isPinned, language))
        }
    }

    func deleteClip(_ item: ClipItem) {
        store.deleteClip(id: item.id)
        items = store.loadItems()
    }

    func clearUnpinned() {
        let removed = store.clearUnpinned()
        items = store.loadItems()
        showFeedback(L10n.toastClearedUnpinned(removed, language))
    }

    func updateSettings(_ mutate: (inout VaultSettings) -> Void) {
        var updated = settings
        mutate(&updated)
        settings = updated
        store.saveSettings(updated)
        items = store.loadItems()
    }

    func recheckSharedStorage() {
        diagnostics = store.refreshContainerResolution()
        keyboardHeartbeat = store.loadKeyboardHeartbeat()
        settings = store.loadSettings()
        items = store.applyRetentionPolicy()
    }

    func makeBackupDocument() -> ClipBackupDocument? {
        do {
            let data = try store.exportBackupData()
            return ClipBackupDocument(data: data)
        } catch {
            showFeedback("\(L10n.toastErrorPrefix(language))\(error.localizedDescription)")
            return nil
        }
    }

    func handleExportResult(_ result: Result<URL, Error>) {
        switch result {
        case .success:
            showFeedback(L10n.toastExportSuccess(language))
        case .failure(let error):
            showFeedback("\(L10n.toastErrorPrefix(language))\(error.localizedDescription)")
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
            showFeedback(L10n.toastImportResult(summary, language))
        } catch {
            showFeedback("\(L10n.toastErrorPrefix(language))\(error.localizedDescription)")
        }
    }

    func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    func openShortcutsApp() {
        guard let url = URL(string: "shortcuts://") else { return }
        UIApplication.shared.open(url)
    }

    func showFeedback(_ message: String) {
        feedbackTask?.cancel()
        feedbackMessage = message
        feedbackTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self?.feedbackMessage = nil
            }
        }
    }

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}
