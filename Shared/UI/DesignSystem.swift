import SwiftUI
import UIKit

// MARK: - Layout & Spacing Tokens (Apple HIG 4pt Grid)

enum ICVSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let minTouchTarget: CGFloat = 44
}

enum ICVRadius {
    static let key: CGFloat = 6
    static let button: CGFloat = 10
    static let control: CGFloat = 12
    static let card: CGFloat = 14
}

// MARK: - Semantic Color Tokens

enum ICVColors {
    static let groupedBackground = Color(uiColor: .systemGroupedBackground)
    static let primarySurface = Color(uiColor: .secondarySystemGroupedBackground)
    static let secondarySurface = Color(uiColor: .tertiarySystemGroupedBackground)
    static let systemBackground = Color(uiColor: .systemBackground)
    static let separator = Color(uiColor: .separator)
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let tertiaryText = Color(uiColor: .tertiaryLabel)
    static let accent = Color.accentColor
    static let pin = Color.orange
    static let warning = Color.orange
    static let destructive = Color.red

    // Native keyboard key cap tones adapting automatically to Light & Dark mode
    static let keyboardPrimaryKey = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(white: 0.32, alpha: 1.0)
            : UIColor.systemBackground
    })

    static let keyboardSecondaryKey = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(white: 0.21, alpha: 1.0)
            : UIColor(red: 0.68, green: 0.70, blue: 0.74, alpha: 0.62)
    })

    static let keyboardKeyShadow = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor.black.withAlphaComponent(0.45)
            : UIColor.black.withAlphaComponent(0.22)
    })
}

// MARK: - Category Visual Identity

enum CategoryColorToken: String, Codable, CaseIterable, Identifiable, Sendable {
    case blue
    case orange
    case indigo
    case green
    case purple
    case teal
    case pink
    case gray

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .blue: return .blue
        case .orange: return .orange
        case .indigo: return .indigo
        case .green: return .green
        case .purple: return .purple
        case .teal: return .teal
        case .pink: return .pink
        case .gray: return .gray
        }
    }
}

struct CategoryStyle: Codable, Equatable, Hashable, Sendable {
    var iconName: String
    var colorToken: CategoryColorToken

    static let selectableIcons: [String] = [
        "folder.fill",
        "creditcard.fill",
        "mappin.and.ellipse",
        "briefcase.fill",
        "person.fill",
        "link",
        "envelope.fill",
        "phone.fill",
        "key.fill",
        "star.fill",
        "bookmark.fill",
        "tag.fill"
    ]

    static func defaultStyle(for name: String) -> CategoryStyle {
        let lower = name.lowercased()
        if lower.contains("stk") || lower.contains("bank") || lower.contains("thẻ") || lower.contains("card") {
            return CategoryStyle(iconName: "creditcard.fill", colorToken: .blue)
        }
        if lower.contains("địa chỉ") || lower.contains("dia chi") || lower.contains("address") {
            return CategoryStyle(iconName: "mappin.and.ellipse", colorToken: .orange)
        }
        if lower.contains("công việc") || lower.contains("cong viec") || lower.contains("work") {
            return CategoryStyle(iconName: "briefcase.fill", colorToken: .indigo)
        }
        if lower.contains("cá nhân") || lower.contains("ca nhan") || lower.contains("personal") {
            return CategoryStyle(iconName: "person.fill", colorToken: .green)
        }
        if lower.contains("link") || lower.contains("web") {
            return CategoryStyle(iconName: "link", colorToken: .teal)
        }
        return CategoryStyle(iconName: "folder.fill", colorToken: .blue)
    }
}

// MARK: - Shared Reusable Views

struct ClipKindIconView: View {
    let kind: ClipKind
    let isPinned: Bool
    let isSensitive: Bool
    var compact: Bool = false

    var body: some View {
        Image(systemName: symbolName)
            .font(compact ? .footnote.weight(.medium) : .subheadline.weight(.medium))
            .foregroundStyle(symbolColor)
            .frame(width: compact ? 20 : 28, height: compact ? 20 : 28)
            .background {
                if !compact {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(symbolColor.opacity(0.12))
                }
            }
            .accessibilityHidden(true)
    }

    private var symbolName: String {
        if isSensitive { return "exclamationmark.shield.fill" }
        switch kind {
        case .link: return "link"
        case .phone: return "phone.fill"
        case .text: return isPinned ? "pin.fill" : "doc.text"
        }
    }

    private var symbolColor: Color {
        if isSensitive { return ICVColors.warning }
        if isPinned && kind == .text { return ICVColors.pin }
        switch kind {
        case .link: return .blue
        case .phone: return .green
        case .text: return .secondary
        }
    }
}

struct CategoryBadgeIcon: View {
    let style: CategoryStyle
    var size: CGFloat = 28

    var body: some View {
        Image(systemName: style.iconName)
            .font(.system(size: size * 0.48, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(style.colorToken.color, in: RoundedRectangle(cornerRadius: size * 0.25, style: .continuous))
            .accessibilityHidden(true)
    }
}

// MARK: - iOS 26 Liquid Glass Adaptive Helpers

extension View {
    @ViewBuilder
    func icvGlassButtonStyle(prominent: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            if prominent {
                self
                    .buttonStyle(.glassProminent)
                    .buttonBorderShape(.capsule)
            } else {
                self
                    .buttonStyle(.glass)
                    .buttonBorderShape(.capsule)
            }
        } else {
            if prominent {
                self
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
            } else {
                self
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
            }
        }
    }
}

struct ICVInlineTitleToolbarItem: ToolbarContent {
    let title: String

    var body: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarLeading) {
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(ICVColors.primaryText)
                    .fixedSize(horizontal: true, vertical: false)
            }
            .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .topBarLeading) {
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(ICVColors.primaryText)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
    }
}
