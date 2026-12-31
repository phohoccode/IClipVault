import Foundation

enum ClipKind: String, Codable, CaseIterable, Sendable {
    case text
    case link
    case phone
}

enum SensitiveKind: String, Codable, Sendable {
    case otp
    case cardNumber
}

enum ClipSource: String, Codable, Sendable {
    case app
    case keyboard
    case shortcut
    case manual
    case imported
}

enum AppLanguage: String, Codable, CaseIterable, Identifiable, Sendable {
    case vi
    case en

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .vi: return "Tiếng Việt"
        case .en: return "English"
        }
    }

    var localeIdentifier: String {
        switch self {
        case .vi: return "vi_VN"
        case .en: return "en_US"
        }
    }
}

struct ClipItem: Identifiable, Codable, Equatable, Hashable, Sendable {
    let id: UUID
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var kind: ClipKind
    var sensitiveKind: SensitiveKind?
    var source: ClipSource

    init(
        id: UUID = UUID(),
        content: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isPinned: Bool = false,
        kind: ClipKind? = nil,
        sensitiveKind: SensitiveKind? = nil,
        source: ClipSource = .app
    ) {
        self.id = id
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isPinned = isPinned
        let classified = ClipClassifier.classify(content)
        self.kind = kind ?? classified.kind
        self.sensitiveKind = sensitiveKind ?? classified.sensitive
        self.source = source
    }

    var characterCount: Int {
        content.count
    }

    var singleLinePreview: String {
        content
            .replacingOccurrences(of: "\r\n", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\t", with: " ")
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    var firstURL: URL? {
        guard kind == .link else { return nil }
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if let direct = URL(string: trimmed), let scheme = direct.scheme, !scheme.isEmpty {
            return direct
        }
        if trimmed.lowercased().hasPrefix("www."), let prefixed = URL(string: "https://\(trimmed)") {
            return prefixed
        }
        return ClipClassifier.extractFirstURL(in: content)
    }
}

struct VaultSettings: Codable, Equatable, Sendable {
    var language: AppLanguage
    var maxUnpinnedItems: Int
    var autoDeleteDays: Int?
    var autoCaptureOnOpen: Bool

    init(
        language: AppLanguage = .vi,
        maxUnpinnedItems: Int = 100,
        autoDeleteDays: Int? = 30,
        autoCaptureOnOpen: Bool = true
    ) {
        self.language = language
        self.maxUnpinnedItems = maxUnpinnedItems
        self.autoDeleteDays = autoDeleteDays
        self.autoCaptureOnOpen = autoCaptureOnOpen
    }

    static let allowedMaxLimits: [Int] = [30, 50, 100, 200]
    static let allowedRetentionDays: [Int?] = [nil, 7, 14, 30, 90]
}

struct VaultBackupPayload: Codable, Sendable {
    var version: Int
    var exportedAt: Date
    var items: [ClipItem]
    var settings: VaultSettings?

    init(
        version: Int = 1,
        exportedAt: Date = Date(),
        items: [ClipItem],
        settings: VaultSettings? = nil
    ) {
        self.version = version
        self.exportedAt = exportedAt
        self.items = items
        self.settings = settings
    }
}
