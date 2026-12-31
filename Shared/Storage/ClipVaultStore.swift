import CryptoKit
import Foundation

enum SaveClipResult: Equatable, Sendable {
    case added(ClipItem)
    case movedToTop(ClipItem)
    case ignoredEmpty
}

struct ImportSummary: Equatable, Sendable {
    let addedCount: Int
    let updatedCount: Int
    let skippedCount: Int
}

final class ClipVaultStore: @unchecked Sendable {
    static let shared = ClipVaultStore()

    private let lock = NSLock()
    private let fileManager = FileManager.default
    private var resolvedContainer: ResolvedVaultContainer

    private struct CaptureState: Codable {
        var lastProcessedHash: String?
        var suppressedHashes: [String]
    }

    private static let keychainClipsAccount = "iclipvault.clips.v1"
    private static let keychainSettingsAccount = "iclipvault.settings.v1"
    private static let keychainHeartbeatAccount = "iclipvault.keyboard.heartbeat.v1"
    private static let keychainCaptureStateAccount = "iclipvault.capture_state.v1"

    private var clipsFileURL: URL {
        resolvedContainer.directoryURL.appendingPathComponent("clips.json")
    }

    private var settingsFileURL: URL {
        resolvedContainer.directoryURL.appendingPathComponent("settings.json")
    }

    private var heartbeatFileURL: URL {
        resolvedContainer.directoryURL.appendingPathComponent("keyboard_heartbeat.json")
    }

    private var captureStateFileURL: URL {
        resolvedContainer.directoryURL.appendingPathComponent("capture_state.json")
    }

    init() {
        self.resolvedContainer = AppGroupResolver.resolve()
        migrateLocalFallbackToKeychainIfNeeded()
    }

    var diagnostics: AppGroupDiagnostics {
        lock.lock()
        defer { lock.unlock() }
        return resolvedContainer.diagnostics
    }

    func refreshContainerResolution() -> AppGroupDiagnostics {
        lock.lock()
        defer { lock.unlock() }
        resolvedContainer = AppGroupResolver.resolve(fileManager: fileManager)
        migrateLocalFallbackToKeychainUnlocked()
        return resolvedContainer.diagnostics
    }

    // MARK: - Cross-Process Auto-Capture Deduplication & Delete Suppression

    static func contentHash(_ text: String) -> String {
        let digest = SHA256.hash(data: Data(text.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    /// Returns `false` if this exact clipboard text was already processed or deleted,
    /// preventing deleted or expired clips from resurrecting across app/keyboard restarts.
    func shouldAutoCapture(_ rawText: String) -> Bool {
        guard !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        lock.lock()
        defer { lock.unlock() }
        let state = readCaptureStateUnlocked()
        let hash = Self.contentHash(rawText)
        if state.lastProcessedHash == hash {
            return false
        }
        if state.suppressedHashes.contains(hash) {
            return false
        }
        return true
    }

    func markClipboardHandled(_ rawText: String) {
        guard !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        lock.lock()
        defer { lock.unlock() }
        let hash = Self.contentHash(rawText)
        let state = CaptureState(lastProcessedHash: hash, suppressedHashes: [])
        writeCaptureStateUnlocked(state)
    }

    // MARK: - Keyboard Heartbeat (Truthful Extension Status)

    func recordKeyboardHeartbeat(hasFullAccess: Bool) {
        lock.lock()
        defer { lock.unlock() }
        let beat = KeyboardHeartbeat(
            updatedAt: Date(),
            hasFullAccess: hasFullAccess,
            storageMode: resolvedContainer.diagnostics.storageMode.rawValue
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(beat) else { return }

        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            SharedKeychainHelper.write(
                data: data,
                account: Self.keychainHeartbeatAccount,
                accessGroup: kcGroup
            )
        }
        coordinatedWrite(data, to: heartbeatFileURL)
    }

    func loadKeyboardHeartbeat() -> KeyboardHeartbeat? {
        lock.lock()
        defer { lock.unlock() }
        let data: Data?
        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            data = SharedKeychainHelper.read(account: Self.keychainHeartbeatAccount, accessGroup: kcGroup)
                ?? coordinatedRead(from: heartbeatFileURL)
        } else {
            data = coordinatedRead(from: heartbeatFileURL)
        }
        guard let data else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(KeyboardHeartbeat.self, from: data)
    }

    // MARK: - Category Management

    func setCategory(for clipID: UUID, category: String?) {
        lock.lock()
        defer { lock.unlock() }

        var items = readItemsUnlocked()
        guard let idx = items.firstIndex(where: { $0.id == clipID }) else { return }

        if let category, !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let normalized = category.trimmingCharacters(in: .whitespacesAndNewlines)
            if !items[idx].tags.contains(where: { $0.caseInsensitiveCompare(normalized) == .orderedSame }) {
                items[idx].tags = [normalized] + items[idx].tags
            } else {
                // Make selected category primary
                items[idx].tags.removeAll { $0.caseInsensitiveCompare(normalized) == .orderedSame }
                items[idx].tags.insert(normalized, at: 0)
            }
        } else {
            items[idx].tags = []
        }

        writeItemsUnlocked(items)
    }

    func renameCategory(from oldName: String, to newName: String, style: CategoryStyle? = nil) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        lock.lock()
        defer { lock.unlock() }

        var settings = readSettingsUnlocked()
        if let idx = settings.customTags.firstIndex(where: { $0.caseInsensitiveCompare(oldName) == .orderedSame }) {
            let oldStyle = settings.style(for: oldName)
            settings.customTags[idx] = trimmed
            settings.customTags = ClipItem.normalizeTags(settings.customTags)
            settings.categoryStyles.removeValue(forKey: oldName)
            settings.categoryStyles[trimmed] = style ?? oldStyle
            writeSettingsUnlocked(settings)
        }

        var items = readItemsUnlocked()
        var changed = false
        for idx in items.indices {
            if items[idx].tags.contains(where: { $0.caseInsensitiveCompare(oldName) == .orderedSame }) {
                items[idx].tags = ClipItem.normalizeTags(items[idx].tags.map {
                    $0.caseInsensitiveCompare(oldName) == .orderedSame ? trimmed : $0
                })
                changed = true
            }
        }
        if changed {
            writeItemsUnlocked(items)
        }
    }

    func deleteCategory(_ name: String, removeFromClips: Bool = true) {
        lock.lock()
        defer { lock.unlock() }

        var settings = readSettingsUnlocked()
        settings.customTags.removeAll { $0.caseInsensitiveCompare(name) == .orderedSame }
        settings.categoryStyles.removeValue(forKey: name)
        writeSettingsUnlocked(settings)

        if removeFromClips {
            var items = readItemsUnlocked()
            var changed = false
            for idx in items.indices {
                let before = items[idx].tags.count
                items[idx].tags.removeAll { $0.caseInsensitiveCompare(name) == .orderedSame }
                if items[idx].tags.count != before {
                    changed = true
                }
            }
            if changed {
                writeItemsUnlocked(items)
            }
        }
    }

    // MARK: - Settings

    func loadSettings() -> VaultSettings {
        lock.lock()
        defer { lock.unlock() }
        return readSettingsUnlocked()
    }

    func saveSettings(_ settings: VaultSettings) {
        lock.lock()
        defer { lock.unlock() }
        writeSettingsUnlocked(settings)

        // Immediately enforce any tightened limits or retention windows.
        var items = readItemsUnlocked()
        let pruned = enforcePolicyUnlocked(on: items, settings: settings)
        if pruned != items {
            items = pruned
            writeItemsUnlocked(items)
        }
    }

    // MARK: - Clips Read / Mutate

    func loadItems() -> [ClipItem] {
        lock.lock()
        defer { lock.unlock() }
        let items = readItemsUnlocked()
        return sortUnlocked(items)
    }

    @discardableResult
    func applyRetentionPolicy() -> [ClipItem] {
        lock.lock()
        defer { lock.unlock() }
        let settings = readSettingsUnlocked()
        let current = readItemsUnlocked()
        let pruned = enforcePolicyUnlocked(on: current, settings: settings)
        if pruned != current {
            writeItemsUnlocked(pruned)
        }
        return sortUnlocked(pruned)
    }

    @discardableResult
    func saveText(_ rawText: String, source: ClipSource) -> SaveClipResult {
        guard !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .ignoredEmpty
        }

        lock.lock()
        defer { lock.unlock() }

        let settings = readSettingsUnlocked()
        var items = readItemsUnlocked()
        let now = Date()

        if let existingIndex = items.firstIndex(where: { $0.content == rawText }) {
            var existing = items.remove(at: existingIndex)
            let classified = ClipClassifier.classify(rawText)
            existing.updatedAt = now
            existing.kind = classified.kind
            existing.sensitiveKind = classified.sensitive
            items.insert(existing, at: 0)
            items = enforcePolicyUnlocked(on: items, settings: settings)
            writeItemsUnlocked(items)
            recordHandledHashUnlocked(Self.contentHash(rawText))
            return .movedToTop(existing)
        }

        let newItem = ClipItem(
            content: rawText,
            createdAt: now,
            updatedAt: now,
            isPinned: false,
            source: source
        )
        items.insert(newItem, at: 0)
        items = enforcePolicyUnlocked(on: items, settings: settings)
        writeItemsUnlocked(items)
        recordHandledHashUnlocked(Self.contentHash(rawText))
        return .added(newItem)
    }

    @discardableResult
    func addManualClip(
        content: String,
        title: String? = nil,
        tags: [String] = [],
        isPinned: Bool
    ) -> ClipItem? {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }

        lock.lock()
        defer { lock.unlock() }

        let settings = readSettingsUnlocked()
        var items = readItemsUnlocked()
        let now = Date()
        let cleanTitle = ClipItem.normalizeTitle(title)
        let cleanTags = ClipItem.normalizeTags(tags)

        if let existingIndex = items.firstIndex(where: { $0.content == content }) {
            var existing = items.remove(at: existingIndex)
            existing.updatedAt = now
            existing.isPinned = isPinned || existing.isPinned
            if let cleanTitle {
                existing.title = cleanTitle
            }
            if !cleanTags.isEmpty {
                existing.tags = ClipItem.normalizeTags(existing.tags + cleanTags)
            }
            let classified = ClipClassifier.classify(content)
            existing.kind = classified.kind
            existing.sensitiveKind = classified.sensitive
            items.insert(existing, at: 0)
            items = enforcePolicyUnlocked(on: items, settings: settings)
            writeItemsUnlocked(items)
            return existing
        }

        let item = ClipItem(
            title: cleanTitle,
            content: content,
            tags: cleanTags,
            createdAt: now,
            updatedAt: now,
            isPinned: isPinned,
            source: .manual
        )
        items.insert(item, at: 0)
        items = enforcePolicyUnlocked(on: items, settings: settings)
        writeItemsUnlocked(items)
        return item
    }

    @discardableResult
    func updateClip(
        id: UUID,
        content: String,
        title: String? = nil,
        tags: [String] = [],
        isPinned: Bool
    ) -> ClipItem? {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }

        lock.lock()
        defer { lock.unlock() }

        let settings = readSettingsUnlocked()
        var items = readItemsUnlocked()
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            return nil
        }

        var updated = items[index]
        updated.title = ClipItem.normalizeTitle(title)
        updated.content = content
        updated.tags = ClipItem.normalizeTags(tags)
        updated.isPinned = isPinned
        updated.updatedAt = Date()
        let classified = ClipClassifier.classify(content)
        updated.kind = classified.kind
        updated.sensitiveKind = classified.sensitive
        items[index] = updated

        // Deduplicate if another clip now has identical content.
        items.removeAll { $0.id != id && $0.content == content }

        items = enforcePolicyUnlocked(on: items, settings: settings)
        writeItemsUnlocked(items)
        return updated
    }

    @discardableResult
    func togglePin(id: UUID) -> ClipItem? {
        lock.lock()
        defer { lock.unlock() }

        let settings = readSettingsUnlocked()
        var items = readItemsUnlocked()
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            return nil
        }

        items[index].isPinned.toggle()
        let updated = items[index]
        items = enforcePolicyUnlocked(on: items, settings: settings)
        writeItemsUnlocked(items)
        return updated
    }

    func deleteClip(id: UUID) {
        lock.lock()
        defer { lock.unlock() }

        var items = readItemsUnlocked()
        let deletedHashes = items
            .filter { $0.id == id }
            .map { Self.contentHash($0.content) }
        items.removeAll { $0.id == id }
        writeItemsUnlocked(items)
        recordSuppressedHashesUnlocked(deletedHashes)
    }

    @discardableResult
    func clearUnpinned() -> Int {
        lock.lock()
        defer { lock.unlock() }

        let items = readItemsUnlocked()
        let removedHashes = items
            .filter { !$0.isPinned }
            .map { Self.contentHash($0.content) }
        let pinnedOnly = items.filter(\.isPinned)
        let removedCount = items.count - pinnedOnly.count
        writeItemsUnlocked(pinnedOnly)
        recordSuppressedHashesUnlocked(removedHashes)
        return removedCount
    }

    @discardableResult
    func clearAll() -> Int {
        lock.lock()
        defer { lock.unlock() }

        let items = readItemsUnlocked()
        let removedHashes = items.map { Self.contentHash($0.content) }
        writeItemsUnlocked([])
        recordSuppressedHashesUnlocked(removedHashes)
        return items.count
    }

    // MARK: - Backup Export / Import

    func exportBackupData() throws -> Data {
        lock.lock()
        let items = sortUnlocked(readItemsUnlocked())
        let settings = readSettingsUnlocked()
        lock.unlock()

        let payload = VaultBackupPayload(
            version: 2,
            exportedAt: Date(),
            items: items,
            settings: settings
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(payload)
    }

    func importBackupData(_ data: Data, replaceExisting: Bool = false) throws -> ImportSummary {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let importedItems: [ClipItem]
        let importedSettings: VaultSettings?

        if let payload = try? decoder.decode(VaultBackupPayload.self, from: data) {
            importedItems = payload.items
            importedSettings = payload.settings
        } else {
            // Also accept a plain JSON array of ClipItem for flexibility.
            importedItems = try decoder.decode([ClipItem].self, from: data)
            importedSettings = nil
        }

        lock.lock()
        defer { lock.unlock() }

        let settings = importedSettings ?? readSettingsUnlocked()
        if let importedSettings {
            writeSettingsUnlocked(importedSettings)
        }

        var existing = replaceExisting ? [] : readItemsUnlocked()
        var added = 0
        var updated = 0
        var skipped = 0

        for rawItem in importedItems {
            guard !rawItem.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                skipped += 1
                continue
            }

            if let idx = existing.firstIndex(where: { $0.content == rawItem.content }) {
                var merged = existing[idx]
                let mergedTags = ClipItem.normalizeTags(merged.tags + rawItem.tags)
                let mergedTitle = merged.displayTitle ?? rawItem.displayTitle
                let changed = (rawItem.isPinned && !merged.isPinned)
                    || rawItem.updatedAt > merged.updatedAt
                    || mergedTags != merged.tags
                    || mergedTitle != merged.displayTitle
                merged.title = mergedTitle
                merged.tags = mergedTags
                merged.isPinned = merged.isPinned || rawItem.isPinned
                merged.updatedAt = max(merged.updatedAt, rawItem.updatedAt)
                merged.createdAt = min(merged.createdAt, rawItem.createdAt)
                existing[idx] = merged
                if changed {
                    updated += 1
                } else {
                    skipped += 1
                }
            } else {
                let classified = ClipClassifier.classify(rawItem.content)
                let normalized = ClipItem(
                    id: rawItem.id,
                    title: rawItem.title,
                    content: rawItem.content,
                    tags: rawItem.tags,
                    createdAt: rawItem.createdAt,
                    updatedAt: rawItem.updatedAt,
                    isPinned: rawItem.isPinned,
                    kind: classified.kind,
                    sensitiveKind: classified.sensitive,
                    source: .imported
                )
                existing.append(normalized)
                added += 1
            }
        }

        existing = enforcePolicyUnlocked(on: existing, settings: settings)
        writeItemsUnlocked(existing)

        return ImportSummary(addedCount: added, updatedCount: updated, skippedCount: skipped)
    }

    // MARK: - Internal Helpers

    private func sortUnlocked(_ items: [ClipItem]) -> [ClipItem] {
        items.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned {
                return lhs.isPinned && !rhs.isPinned
            }
            if lhs.updatedAt != rhs.updatedAt {
                return lhs.updatedAt > rhs.updatedAt
            }
            return lhs.createdAt > rhs.createdAt
        }
    }

    private func enforcePolicyUnlocked(on items: [ClipItem], settings: VaultSettings) -> [ClipItem] {
        let now = Date()
        let pinned = items
            .filter(\.isPinned)
            .sorted { $0.updatedAt > $1.updatedAt }

        var unpinned = items
            .filter { !$0.isPinned }
            .sorted { $0.updatedAt > $1.updatedAt }

        // Auto-expire unpinned OTP items faster to keep vault clean and private.
        if let otpMinutes = settings.otpAutoDeleteMinutes, otpMinutes > 0 {
            let otpCutoff = now.addingTimeInterval(-TimeInterval(otpMinutes) * 60)
            unpinned = unpinned.filter { item in
                if item.sensitiveKind == .otp {
                    return item.updatedAt >= otpCutoff
                }
                return true
            }
        }

        if let maxDays = settings.autoDeleteDays, maxDays > 0 {
            let cutoff = now.addingTimeInterval(-TimeInterval(maxDays) * 86_400)
            unpinned = unpinned.filter { $0.updatedAt >= cutoff }
        }

        let maxLimit = max(1, settings.maxUnpinnedItems)
        if unpinned.count > maxLimit {
            unpinned = Array(unpinned.prefix(maxLimit))
        }

        return pinned + unpinned
    }

    private func migrateLocalFallbackToKeychainIfNeeded() {
        lock.lock()
        defer { lock.unlock() }
        migrateLocalFallbackToKeychainUnlocked()
    }

    private func migrateLocalFallbackToKeychainUnlocked() {
        guard resolvedContainer.diagnostics.storageMode == .sharedKeychain,
              let kcGroup = resolvedContainer.keychainAccessGroup else {
            return
        }

        if SharedKeychainHelper.read(account: Self.keychainClipsAccount, accessGroup: kcGroup) == nil,
           let localClipsData = coordinatedRead(from: clipsFileURL),
           !localClipsData.isEmpty {
            SharedKeychainHelper.write(
                data: localClipsData,
                account: Self.keychainClipsAccount,
                accessGroup: kcGroup
            )
        }

        if SharedKeychainHelper.read(account: Self.keychainSettingsAccount, accessGroup: kcGroup) == nil,
           let localSettingsData = coordinatedRead(from: settingsFileURL),
           !localSettingsData.isEmpty {
            SharedKeychainHelper.write(
                data: localSettingsData,
                account: Self.keychainSettingsAccount,
                accessGroup: kcGroup
            )
        }
    }

    private func recordHandledHashUnlocked(_ hash: String) {
        let state = CaptureState(lastProcessedHash: hash, suppressedHashes: [])
        writeCaptureStateUnlocked(state)
    }

    private func recordSuppressedHashesUnlocked(_ hashes: [String]) {
        guard !hashes.isEmpty else { return }
        var state = readCaptureStateUnlocked()
        var merged = state.suppressedHashes
        for h in hashes where !merged.contains(h) {
            merged.insert(h, at: 0)
        }
        state.suppressedHashes = Array(merged.prefix(50))
        writeCaptureStateUnlocked(state)
    }

    private func readCaptureStateUnlocked() -> CaptureState {
        let data: Data?
        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            data = SharedKeychainHelper.read(account: Self.keychainCaptureStateAccount, accessGroup: kcGroup)
                ?? coordinatedRead(from: captureStateFileURL)
        } else {
            data = coordinatedRead(from: captureStateFileURL)
        }
        guard let data,
              let decoded = try? JSONDecoder().decode(CaptureState.self, from: data) else {
            return CaptureState(lastProcessedHash: nil, suppressedHashes: [])
        }
        return decoded
    }

    private func writeCaptureStateUnlocked(_ state: CaptureState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            SharedKeychainHelper.write(
                data: data,
                account: Self.keychainCaptureStateAccount,
                accessGroup: kcGroup
            )
        }
        coordinatedWrite(data, to: captureStateFileURL)
    }

    private func readItemsUnlocked() -> [ClipItem] {
        let data: Data?
        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            data = SharedKeychainHelper.read(account: Self.keychainClipsAccount, accessGroup: kcGroup)
                ?? coordinatedRead(from: clipsFileURL)
        } else {
            data = coordinatedRead(from: clipsFileURL)
        }

        guard let data else {
            return []
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([ClipItem].self, from: data)) ?? []
    }

    private func writeItemsUnlocked(_ items: [ClipItem]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(sortUnlocked(items)) else { return }

        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            SharedKeychainHelper.write(
                data: data,
                account: Self.keychainClipsAccount,
                accessGroup: kcGroup
            )
        }
        coordinatedWrite(data, to: clipsFileURL)
    }

    private func readSettingsUnlocked() -> VaultSettings {
        let data: Data?
        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            data = SharedKeychainHelper.read(account: Self.keychainSettingsAccount, accessGroup: kcGroup)
                ?? coordinatedRead(from: settingsFileURL)
        } else {
            data = coordinatedRead(from: settingsFileURL)
        }

        guard let data else {
            return VaultSettings()
        }
        let decoder = JSONDecoder()
        return (try? decoder.decode(VaultSettings.self, from: data)) ?? VaultSettings()
    }

    private func writeSettingsUnlocked(_ settings: VaultSettings) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted]
        guard let data = try? encoder.encode(settings) else { return }

        if resolvedContainer.diagnostics.storageMode == .sharedKeychain,
           let kcGroup = resolvedContainer.keychainAccessGroup {
            SharedKeychainHelper.write(
                data: data,
                account: Self.keychainSettingsAccount,
                accessGroup: kcGroup
            )
        }
        coordinatedWrite(data, to: settingsFileURL)
    }

    private func coordinatedRead(from url: URL) -> Data? {
        guard fileManager.fileExists(atPath: url.path) else {
            return nil
        }
        let coordinator = NSFileCoordinator()
        var coordinationError: NSError?
        var result: Data?
        coordinator.coordinate(readingItemAt: url, options: [], error: &coordinationError) { readURL in
            result = try? Data(contentsOf: readURL)
        }
        if result == nil && coordinationError != nil {
            result = try? Data(contentsOf: url)
        }
        return result
    }

    private func coordinatedWrite(_ data: Data, to url: URL) {
        let dir = url.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        let coordinator = NSFileCoordinator()
        var coordinationError: NSError?
        coordinator.coordinate(writingItemAt: url, options: .forReplacing, error: &coordinationError) { writeURL in
            try? data.write(to: writeURL, options: [.atomic])
        }
        if coordinationError != nil {
            try? data.write(to: url, options: [.atomic])
        }
    }
}
