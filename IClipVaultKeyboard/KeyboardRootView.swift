import SwiftUI
import UIKit

struct KeyboardRootView: View {
    @ObservedObject var viewModel: KeyboardViewModel

    let onInsertText: (String) -> Void
    let onDeleteBackward: () -> Void
    let onInsertSpace: () -> Void
    let onInsertReturn: () -> Void
    let onAdvanceInputMode: () -> Void
    let onConfigureGlobeButton: (UIButton) -> Void
    let onSearchModeChanged: (Bool) -> Void

    @State private var deleteTimer: Timer?

    private var lang: AppLanguage { viewModel.language }

    var body: some View {
        VStack(spacing: 0) {
            compactToolbar

            Divider()

            if viewModel.isSearching {
                inlineSearchBar
                Divider()
            }

            if !viewModel.hasFullAccess {
                fullAccessNotice
            } else if !viewModel.diagnostics.isSharedBetweenTargets {
                sharedNotice
            }

            clipsListArea

            if viewModel.isSearching {
                Divider()
                miniSearchKeypad
            } else {
                nativeActionRow
            }
        }
        .background(Color.clear)
        .onChange(of: viewModel.isSearching) { _, searching in
            onSearchModeChanged(searching)
        }
        .onDisappear {
            stopDeleteRepeat()
        }
    }

    // MARK: - 1. Compact Native Toolbar (~38pt)

    private var compactToolbar: some View {
        HStack(spacing: ICVSpacing.xs) {
            Image(systemName: "doc.on.clipboard")
                .font(.footnote.weight(.medium))
                .foregroundStyle(ICVColors.secondaryText)
                .accessibilityHidden(true)

            // Flat text tabs (no pill bloat)
            HStack(spacing: ICVSpacing.sm) {
                filterTabButton(title: L10n.filterRecent(lang), tab: .recent)
                filterTabButton(title: L10n.filterPinned(lang), tab: .pinned)

                if !viewModel.availableCategories.isEmpty {
                    categoryMenuButton
                }
            }

            Spacer(minLength: ICVSpacing.xxs)

            if let status = viewModel.statusMessage {
                Text(status)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(ICVColors.accent)
                    .lineLimit(1)
            }

            // Quick search toggle
            Button {
                viewModel.toggleSearch()
            } label: {
                Image(systemName: viewModel.isSearching ? "xmark.circle.fill" : "magnifyingglass")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(viewModel.isSearching ? ICVColors.accent : ICVColors.secondaryText)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.keyboardSearchA11y(lang))

            // Native Apple PasteButton (icon-only, zero permission prompt)
            PasteButton(payloadType: String.self) { strings in
                viewModel.handlePastedStrings(strings)
            }
            .labelStyle(.iconOnly)
            .controlSize(.small)
            .buttonBorderShape(.roundedRectangle(radius: ICVRadius.key))

            // Refresh
            Button {
                viewModel.refreshAsync(
                    hasFullAccess: viewModel.hasFullAccess,
                    needsInputModeSwitchKey: viewModel.needsInputModeSwitchKey
                )
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(ICVColors.secondaryText)
                    .frame(width: 30, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.refreshAction(lang))
        }
        .padding(.horizontal, ICVSpacing.sm)
        .frame(height: 38)
    }

    private func filterTabButton(title: String, tab: KeyboardTab) -> some View {
        let isSelected = viewModel.selectedTab == tab
        return Button {
            viewModel.selectedTab = tab
        } label: {
            VStack(spacing: 2) {
                Text(title)
                    .font(.footnote.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? ICVColors.accent : ICVColors.secondaryText)
                    .lineLimit(1)
                Rectangle()
                    .fill(isSelected ? ICVColors.accent : Color.clear)
                    .frame(height: 2)
                    .clipShape(Capsule())
            }
            .padding(.top, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var categoryMenuButton: some View {
        Menu {
            Button {
                viewModel.selectedCategory = nil
            } label: {
                if viewModel.selectedCategory == nil {
                    Label(L10n.allCategories(lang), systemImage: "checkmark")
                } else {
                    Text(L10n.allCategories(lang))
                }
            }

            Divider()

            ForEach(viewModel.availableCategories, id: \.self) { category in
                Button {
                    viewModel.selectedCategory = category
                } label: {
                    if viewModel.selectedCategory?.caseInsensitiveCompare(category) == .orderedSame {
                        Label(category, systemImage: "checkmark")
                    } else {
                        Text(category)
                    }
                }
            }
        } label: {
            HStack(spacing: 3) {
                Text(viewModel.selectedCategory ?? L10n.categoryFilterLabel(lang))
                    .font(.footnote.weight(viewModel.selectedCategory == nil ? .regular : .semibold))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .semibold))
            }
            .foregroundStyle(viewModel.selectedCategory == nil ? ICVColors.secondaryText : ICVColors.accent)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
    }

    // MARK: - 2. Inline Search Bar (Shown Only When Toggled)

    private var inlineSearchBar: some View {
        HStack(spacing: ICVSpacing.xs) {
            Image(systemName: "magnifyingglass")
                .font(.caption)
                .foregroundStyle(ICVColors.tertiaryText)

            if viewModel.searchQuery.isEmpty {
                Text(L10n.keyboardSearchPlaceholder(lang))
                    .font(.subheadline)
                    .foregroundStyle(ICVColors.tertiaryText)
            } else {
                Text(viewModel.searchQuery)
                    .font(.subheadline)
                    .foregroundStyle(ICVColors.primaryText)
                    .lineLimit(1)
            }

            Spacer()

            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.clearSearch()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(ICVColors.tertiaryText)
                }
                .buttonStyle(.plain)
            }

            Button(L10n.doneAction(lang)) {
                viewModel.toggleSearch()
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(ICVColors.accent)
            .buttonStyle(.plain)
        }
        .padding(.horizontal, ICVSpacing.sm)
        .frame(height: 32)
        .background(ICVColors.primarySurface.opacity(0.65))
    }

    // MARK: - 3. Notices (Minimal, Non-intrusive)

    private var fullAccessNotice: some View {
        HStack(spacing: ICVSpacing.xs) {
            Image(systemName: "lock.shield")
                .font(.caption)
                .foregroundStyle(ICVColors.warning)
            Text(L10n.keyboardNoFullAccessBody(lang))
                .font(.caption2)
                .foregroundStyle(ICVColors.secondaryText)
                .lineLimit(2)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, ICVSpacing.sm)
        .padding(.vertical, 5)
        .background(ICVColors.warning.opacity(0.12))
    }

    private var sharedNotice: some View {
        HStack(spacing: ICVSpacing.xs) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.caption2)
                .foregroundStyle(ICVColors.warning)
            Text(L10n.keyboardNoSharedBanner(lang))
                .font(.caption2)
                .foregroundStyle(ICVColors.secondaryText)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, ICVSpacing.sm)
        .padding(.vertical, 4)
        .background(ICVColors.warning.opacity(0.10))
    }

    // MARK: - 4. Compact Native Clipboard List

    private var clipsListArea: some View {
        Group {
            if viewModel.visibleItems.isEmpty {
                VStack(spacing: ICVSpacing.xxs) {
                    Spacer(minLength: 4)
                    Image(systemName: "doc.on.clipboard")
                        .font(.body)
                        .foregroundStyle(ICVColors.tertiaryText)
                    Text(viewModel.searchQuery.isEmpty ? L10n.keyboardEmptyTitle(lang) : L10n.emptySearchTitle(lang))
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(ICVColors.secondaryText)
                    if viewModel.searchQuery.isEmpty {
                        Text(L10n.keyboardEmptyHint(lang))
                            .font(.caption2)
                            .foregroundStyle(ICVColors.tertiaryText)
                            .multilineTextAlignment(.center)
                    }
                    Spacer(minLength: 4)
                }
                .padding(.horizontal, ICVSpacing.md)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(viewModel.visibleItems.enumerated()), id: \.element.id) { index, item in
                            compactClipRow(item)
                            if index < viewModel.visibleItems.count - 1 {
                                Divider()
                                    .padding(.leading, 38)
                            }
                        }

                        if viewModel.remainingCount > 0 {
                            Divider()
                            Button {
                                viewModel.showMore()
                            } label: {
                                Text(L10n.keyboardShowMore(viewModel.remainingCount, lang))
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(ICVColors.accent)
                                    .frame(maxWidth: .infinity, minHeight: 36)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .background(
                        ICVColors.primarySurface.opacity(0.88),
                        in: RoundedRectangle(cornerRadius: ICVRadius.button, style: .continuous)
                    )
                    .padding(.horizontal, ICVSpacing.xs)
                    .padding(.vertical, 5)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func compactClipRow(_ item: ClipItem) -> some View {
        Button {
            onInsertText(item.content)
            viewModel.notifyInserted()
        } label: {
            HStack(alignment: .center, spacing: ICVSpacing.xs) {
                ClipKindIconView(
                    kind: item.kind,
                    isPinned: item.isPinned,
                    isSensitive: item.sensitiveKind != nil,
                    compact: true
                )

                VStack(alignment: .leading, spacing: 1) {
                    if let title = item.displayTitle {
                        Text(title)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(ICVColors.primaryText)
                            .lineLimit(1)
                        Text(item.singleLinePreview)
                            .font(.caption)
                            .foregroundStyle(ICVColors.secondaryText)
                            .lineLimit(1)
                    } else {
                        Text(item.singleLinePreview)
                            .font(.subheadline)
                            .foregroundStyle(ICVColors.primaryText)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                trailingMetadata(for: item)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(minHeight: 42, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                viewModel.togglePin(item)
            } label: {
                Label(
                    item.isPinned ? L10n.unpinAction(lang) : L10n.pinAction(lang),
                    systemImage: item.isPinned ? "pin.slash" : "pin"
                )
            }

            Button(role: .destructive) {
                viewModel.deleteClip(item)
            } label: {
                Label(L10n.deleteAction(lang), systemImage: "trash")
            }
        }
    }

    @ViewBuilder
    private func trailingMetadata(for item: ClipItem) -> some View {
        HStack(spacing: 4) {
            if let sensitive = item.sensitiveKind {
                Text(L10n.sensitiveBadge(sensitive, lang))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(ICVColors.warning)
            } else if let category = item.primaryCategory {
                Text(category)
                    .font(.caption2)
                    .foregroundStyle(ICVColors.secondaryText)
                    .lineLimit(1)
            }

            if item.isPinned {
                Image(systemName: "pin.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(ICVColors.pin)
            }
        }
    }

    // MARK: - 5. Native Keyboard Action Row

    private var nativeActionRow: some View {
        HStack(spacing: 6) {
            if viewModel.needsInputModeSwitchKey {
                GlobeKeyRepresentable(onConfigure: onConfigureGlobeButton, onFallbackTap: onAdvanceInputMode)
                    .frame(width: 44, height: 40)
                    .background(
                        ICVColors.keyboardSecondaryKey,
                        in: RoundedRectangle(cornerRadius: ICVRadius.key, style: .continuous)
                    )
                    .shadow(color: ICVColors.keyboardKeyShadow, radius: 0, x: 0, y: 1)
                    .accessibilityLabel(L10n.keyboardGlobeA11y(lang))
            }

            Button {
                onInsertSpace()
            } label: {
                Text(L10n.keyboardSpace(lang))
                    .font(.subheadline)
                    .foregroundStyle(ICVColors.primaryText)
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(
                        ICVColors.keyboardPrimaryKey,
                        in: RoundedRectangle(cornerRadius: ICVRadius.key, style: .continuous)
                    )
                    .shadow(color: ICVColors.keyboardKeyShadow, radius: 0, x: 0, y: 1)
            }
            .buttonStyle(.plain)

            // Backspace with press-and-hold repeat
            Image(systemName: "delete.left")
                .font(.body.weight(.regular))
                .foregroundStyle(ICVColors.primaryText)
                .frame(width: 50, height: 40)
                .background(
                    ICVColors.keyboardSecondaryKey,
                    in: RoundedRectangle(cornerRadius: ICVRadius.key, style: .continuous)
                )
                .shadow(color: ICVColors.keyboardKeyShadow, radius: 0, x: 0, y: 1)
                .contentShape(Rectangle())
                .accessibilityLabel(L10n.keyboardDeleteA11y(lang))
                .onTapGesture {
                    onDeleteBackward()
                }
                .onLongPressGesture(minimumDuration: 0.35, pressing: { isPressing in
                    if isPressing {
                        startDeleteRepeat()
                    } else {
                        stopDeleteRepeat()
                    }
                }, perform: {})

            Button {
                onInsertReturn()
            } label: {
                Text(L10n.keyboardReturn(lang))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .frame(minWidth: 74, minHeight: 40)
                    .background(
                        ICVColors.accent,
                        in: RoundedRectangle(cornerRadius: ICVRadius.key, style: .continuous)
                    )
                    .shadow(color: ICVColors.keyboardKeyShadow, radius: 0, x: 0, y: 1)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 6)
        .padding(.top, 4)
        .padding(.bottom, 6)
    }

    // MARK: - 6. Lightweight Inline Search Keypad (Only Rendered When Searching)

    private var miniSearchKeypad: some View {
        let rows: [[String]] = [
            ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
            ["a", "s", "d", "f", "g", "h", "j", "k", "l"],
            ["z", "x", "c", "v", "b", "n", "m"]
        ]

        return VStack(spacing: 5) {
            ForEach(0..<rows.count, id: \.self) { rowIdx in
                HStack(spacing: 4) {
                    if rowIdx == 1 {
                        Spacer(minLength: 10)
                    }
                    ForEach(rows[rowIdx], id: \.self) { key in
                        Button {
                            viewModel.appendSearchCharacter(key)
                        } label: {
                            Text(key)
                                .font(.body)
                                .foregroundStyle(ICVColors.primaryText)
                                .frame(maxWidth: .infinity, minHeight: 34)
                                .background(
                                    ICVColors.keyboardPrimaryKey,
                                    in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                                )
                                .shadow(color: ICVColors.keyboardKeyShadow, radius: 0, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)
                    }
                    if rowIdx == 1 {
                        Spacer(minLength: 10)
                    }
                    if rowIdx == 2 {
                        Button {
                            viewModel.deleteSearchCharacter()
                        } label: {
                            Image(systemName: "delete.left")
                                .font(.subheadline)
                                .foregroundStyle(ICVColors.primaryText)
                                .frame(width: 42, height: 34)
                                .background(
                                    ICVColors.keyboardSecondaryKey,
                                    in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                                )
                                .shadow(color: ICVColors.keyboardKeyShadow, radius: 0, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.keyboardDeleteA11y(lang))
                    }
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 6)
    }

    private func startDeleteRepeat() {
        stopDeleteRepeat()
        let deleteAction = onDeleteBackward
        deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.09, repeats: true) { _ in
            deleteAction()
        }
    }

    private func stopDeleteRepeat() {
        deleteTimer?.invalidate()
        deleteTimer = nil
    }
}

private struct GlobeKeyRepresentable: UIViewRepresentable {
    let onConfigure: (UIButton) -> Void
    let onFallbackTap: () -> Void

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 17, weight: .regular)
        button.setImage(UIImage(systemName: "globe", withConfiguration: config), for: .normal)
        button.tintColor = .label
        onConfigure(button)
        return button
    }

    func updateUIView(_ uiView: UIButton, context: Context) {}
}
