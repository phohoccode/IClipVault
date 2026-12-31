import Foundation
import SwiftUI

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

enum AppAppearance: String, Codable, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum ClipTimeBucket: Int, CaseIterable, Identifiable, Sendable {
    case today = 0
    case yesterday = 1
    case last7Days = 2
    case earlier = 3

    var id: Int { rawValue }

    static func bucket(for date: Date, relativeTo now: Date = Date(), calendar: Calendar = .current) -> ClipTimeBucket {
        if calendar.isDateInToday(date) {
            return .today
        }
        if calendar.isDateInYesterday(date) {
            return .yesterday
        }
        if let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: calendar.startOfDay(for: now)),
           date >= sevenDaysAgo {
            return .last7Days
        }
        return .earlier
    }
}

struct KeyboardHeartbeat: Codable, Equatable, Sendable {
    let updatedAt: Date
    let hasFullAccess: Bool
    let storageMode: String
}

struct ClipItem: Identifiable, Codable, Equatable, Hashable, Sendable {
    let id: UUID
    var title: String?
    var content: String
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var kind: ClipKind
    var sensitiveKind: SensitiveKind?
    var source: ClipSource

    enum CodingKeys: String, CodingKey {
        case id, title, content, tags, createdAt, updatedAt, isPinned, kind, sensitiveKind, source
    }

    init(
        id: UUID = UUID(),
        title: String? = nil,
        content: String,
        tags: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isPinned: Bool = false,
        kind: ClipKind? = nil,
        sensitiveKind: SensitiveKind? = nil,
        source: ClipSource = .app
    ) {
        self.id = id
        self.title = Self.normalizeTitle(title)
        self.content = content
        self.tags = Self.normalizeTags(tags)
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isPinned = isPinned
        let classified = ClipClassifier.classify(content)
        self.kind = kind ?? classified.kind
        self.sensitiveKind = sensitiveKind ?? classified.sensitive
        self.source = source
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = Self.normalizeTitle(try container.decodeIfPresent(String.self, forKey: .title))
        content = try container.decode(String.self, forKey: .content)
        tags = Self.normalizeTags(try container.decodeIfPresent([String].self, forKey: .tags) ?? [])
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        let classified = ClipClassifier.classify(content)
        kind = try container.decodeIfPresent(ClipKind.self, forKey: .kind) ?? classified.kind
        sensitiveKind = try container.decodeIfPresent(SensitiveKind.self, forKey: .sensitiveKind) ?? classified.sensitive
        source = try container.decodeIfPresent(ClipSource.self, forKey: .source) ?? .app
    }

    var displayTitle: String? {
        Self.normalizeTitle(title)
    }

    var primaryCategory: String? {
        tags.first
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

    /// Trims leading/trailing whitespace and collapses empty lines so list previews never show blank gaps.
    var cleanMultilinePreview: String {
        let normalized = content.replacingOccurrences(of: "\r\n", with: "\n")
        let nonEmptyLines = normalized
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return nonEmptyLines.isEmpty ? singleLinePreview : nonEmptyLines.joined(separator: "\n")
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

    static func normalizeTitle(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }

    static func normalizeTags(_ rawTags: [String]) -> [String] {
        var result: [String] = []
        for tag in rawTags {
            let trimmed = tag.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && !result.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
                result.append(trimmed)
            }
        }
        return result
    }
}

struct VaultSettings: Codable, Equatable, Sendable {
    var language: AppLanguage
    var appearance: AppAppearance
    var maxUnpinnedItems: Int
    var autoDeleteDays: Int?
    var autoCaptureOnOpen: Bool
    var autoCaptureOnKeyboardOpen: Bool
    var customTags: [String]
    var categoryStyles: [String: CategoryStyle]
    var otpAutoDeleteMinutes: Int?
    var requireFaceID: Bool

    static let defaultTags: [String] = ["STK", "Địa chỉ", "Công việc", "Cá nhân"]
    static let allowedMaxLimits: [Int] = [30, 50, 100, 200]
    static let allowedRetentionDays: [Int?] = [nil, 7, 14, 30, 90]
    static let allowedOTPRetentionMinutes: [Int?] = [nil, 5, 10, 30, 60]

    enum CodingKeys: String, CodingKey {
        case language
        case appearance
        case maxUnpinnedItems
        case autoDeleteDays
        case autoCaptureOnOpen
        case autoCaptureOnKeyboardOpen
        case customTags
        case categoryStyles
        case otpAutoDeleteMinutes
        case requireFaceID
    }

    init(
        language: AppLanguage = .vi,
        appearance: AppAppearance = .system,
        maxUnpinnedItems: Int = 100,
        autoDeleteDays: Int? = 30,
        autoCaptureOnOpen: Bool = true,
        autoCaptureOnKeyboardOpen: Bool = true,
        customTags: [String] = VaultSettings.defaultTags,
        categoryStyles: [String: CategoryStyle] = [:],
        otpAutoDeleteMinutes: Int? = 10,
        requireFaceID: Bool = false
    ) {
        self.language = language
        self.appearance = appearance
        self.maxUnpinnedItems = maxUnpinnedItems
        self.autoDeleteDays = autoDeleteDays
        self.autoCaptureOnOpen = autoCaptureOnOpen
        self.autoCaptureOnKeyboardOpen = autoCaptureOnKeyboardOpen
        self.customTags = ClipItem.normalizeTags(customTags)
        self.categoryStyles = categoryStyles
        self.otpAutoDeleteMinutes = otpAutoDeleteMinutes
        self.requireFaceID = requireFaceID
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        language = try container.decodeIfPresent(AppLanguage.self, forKey: .language) ?? .vi
        appearance = try container.decodeIfPresent(AppAppearance.self, forKey: .appearance) ?? .system
        maxUnpinnedItems = try container.decodeIfPresent(Int.self, forKey: .maxUnpinnedItems) ?? 100
        autoDeleteDays = try container.decodeIfPresent(Int.self, forKey: .autoDeleteDays)
        autoCaptureOnOpen = try container.decodeIfPresent(Bool.self, forKey: .autoCaptureOnOpen) ?? true
        autoCaptureOnKeyboardOpen = try container.decodeIfPresent(Bool.self, forKey: .autoCaptureOnKeyboardOpen) ?? true
        let decodedTags = try container.decodeIfPresent([String].self, forKey: .customTags)
        customTags = ClipItem.normalizeTags(decodedTags ?? VaultSettings.defaultTags)
        categoryStyles = try container.decodeIfPresent([String: CategoryStyle].self, forKey: .categoryStyles) ?? [:]
        if container.contains(.otpAutoDeleteMinutes) {
            otpAutoDeleteMinutes = try container.decodeIfPresent(Int.self, forKey: .otpAutoDeleteMinutes)
        } else {
            otpAutoDeleteMinutes = 10
        }
        requireFaceID = try container.decodeIfPresent(Bool.self, forKey: .requireFaceID) ?? false
    }

    func style(for categoryName: String) -> CategoryStyle {
        if let exact = categoryStyles[categoryName] {
            return exact
        }
        if let matched = categoryStyles.first(where: { $0.key.caseInsensitiveCompare(categoryName) == .orderedSame }) {
            return matched.value
        }
        return CategoryStyle.defaultStyle(for: categoryName)
    }
}

struct VaultBackupPayload: Codable, Sendable {
    var version: Int
    var exportedAt: Date
    var items: [ClipItem]
    var settings: VaultSettings?

    init(
        version: Int = 2,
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
