import SwiftUI

struct ClipRowView: View {
    let item: ClipItem
    let language: AppLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let title = item.displayTitle {
                HStack(spacing: 5) {
                    if item.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
            }

            HStack(alignment: .top, spacing: 6) {
                if item.isPinned && item.displayTitle == nil {
                    Image(systemName: "pin.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .padding(.top, 3)
                }

                Text(item.content)
                    .font(item.displayTitle == nil ? .body : .subheadline)
                    .foregroundStyle(item.displayTitle == nil ? .primary : .secondary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 6) {
                kindBadge

                if let sensitive = item.sensitiveKind {
                    sensitiveBadge(sensitive)
                }

                ForEach(item.tags.prefix(2), id: \.self) { tag in
                    Text("#\(tag)")
                        .font(.caption2.weight(.medium))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .foregroundStyle(Color.accentColor)
                        .background(Color.accentColor.opacity(0.12), in: Capsule())
                        .lineLimit(1)
                }

                if item.tags.count > 2 {
                    Text("+\(item.tags.count - 2)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 4)

                Text(L10n.charactersCount(item.characterCount, language))
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Text("·")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)

                Text(L10n.relativeTime(from: item.updatedAt, language: language))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private var kindBadge: some View {
        HStack(spacing: 3) {
            Image(systemName: kindIconName)
                .font(.caption2)
            Text(L10n.kindLabel(item.kind, language))
                .font(.caption2.weight(.medium))
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 2)
        .foregroundStyle(kindColor)
        .background(kindColor.opacity(0.12), in: Capsule())
    }

    private func sensitiveBadge(_ kind: SensitiveKind) -> some View {
        HStack(spacing: 3) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.caption2)
            Text(L10n.sensitiveBadge(kind, language))
                .font(.caption2.weight(.semibold))
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 2)
        .foregroundStyle(.orange)
        .background(Color.orange.opacity(0.15), in: Capsule())
    }

    private var kindIconName: String {
        switch item.kind {
        case .link: return "link"
        case .phone: return "phone"
        case .text: return "text.alignleft"
        }
    }

    private var kindColor: Color {
        switch item.kind {
        case .link: return .blue
        case .phone: return .green
        case .text: return .secondary
        }
    }
}
