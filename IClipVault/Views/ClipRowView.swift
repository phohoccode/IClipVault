import SwiftUI

struct ClipRowView: View {
    let item: ClipItem
    let language: AppLanguage

    var body: some View {
        HStack(alignment: .top, spacing: ICVSpacing.sm) {
            ClipKindIconView(
                kind: item.kind,
                isPinned: item.isPinned,
                isSensitive: item.sensitiveKind != nil
            )
            .padding(.top, 2)

            VStack(alignment: .leading, spacing: 3) {
                if let title = item.displayTitle {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(ICVColors.primaryText)
                        .lineLimit(1)
                }

                Text(item.cleanMultilinePreview)
                    .font(item.displayTitle == nil ? .body : .subheadline)
                    .foregroundStyle(item.displayTitle == nil ? ICVColors.primaryText : ICVColors.secondaryText)
                    .lineLimit(item.displayTitle == nil ? 3 : 2)
                    .multilineTextAlignment(.leading)

                metadataLine
                    .padding(.top, 1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if item.isPinned {
                Image(systemName: "pin.fill")
                    .font(.caption)
                    .foregroundStyle(ICVColors.pin)
                    .padding(.top, 3)
                    .accessibilityLabel(L10n.filterPinned(language))
            }
        }
        .padding(.vertical, 2)
        .frame(minHeight: ICVSpacing.minTouchTarget, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var metadataLine: some View {
        HStack(spacing: 5) {
            if let category = item.primaryCategory {
                Text(category)
                    .font(.caption)
                    .foregroundStyle(ICVColors.accent)
                    .lineLimit(1)

                Text("·")
                    .font(.caption)
                    .foregroundStyle(ICVColors.tertiaryText)
            }

            if let sensitive = item.sensitiveKind {
                Text(L10n.sensitiveBadge(sensitive, language))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(ICVColors.warning)

                Text("·")
                    .font(.caption)
                    .foregroundStyle(ICVColors.tertiaryText)
            }

            Text(L10n.relativeTime(from: item.updatedAt, language: language))
                .font(.caption)
                .foregroundStyle(ICVColors.secondaryText)
                .lineLimit(1)
        }
    }
}
