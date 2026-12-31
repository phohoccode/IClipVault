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

    @State private var deleteTimer: Timer?

    private var lang: AppLanguage { viewModel.language }

    var body: some View {
        VStack(spacing: 6) {
            topBar

            if !viewModel.availableTags.isEmpty {
                tagBar
            }

            if !viewModel.hasFullAccess {
                fullAccessNotice
            } else if !viewModel.diagnostics.isSharedBetweenTargets {
                appGroupNotice
            }

            clipsListArea

            bottomControlBar
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.clear)
        .onDisappear {
            stopDeleteRepeat()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 6) {
            PasteButton(payloadType: String.self) { strings in
                viewModel.handlePastedStrings(strings)
            }
            .buttonBorderShape(.capsule)
            .controlSize(.small)

            HStack(spacing: 3) {
                tabPill(title: L10n.filterRecent(lang), tab: .recent)
                tabPill(title: L10n.filterPinned(lang), tab: .pinned)
            }
            .padding(2)
            .icvGlassCapsule(
                interactive: false,
                fallback: Color(uiColor: .secondarySystemGroupedBackground)
            )

            Spacer(minLength: 4)

            if let status = viewModel.statusBanner {
                Text(status)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .transition(.opacity)
            }

            Button {
                viewModel.refresh(
                    hasFullAccess: viewModel.hasFullAccess,
                    needsInputModeSwitchKey: viewModel.needsInputModeSwitchKey
                )
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 30, height: 30)
                    .icvGlassCapsule(
                        interactive: true,
                        fallback: Color(uiColor: .secondarySystemGroupedBackground)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    private func tabPill(title: String, tab: KeyboardTab) -> some View {
        let isSelected = viewModel.selectedTab == tab
        return Button {
            viewModel.selectedTab = tab
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Color.primary : Color.secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    isSelected ? Color(uiColor: .systemBackground).opacity(0.9) : Color.clear,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Tag Filter Bar

    private var tagBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                tagChip(title: L10n.allTagsFilter(lang), value: nil)
                ForEach(viewModel.availableTags, id: \.self) { tag in
                    tagChip(title: "#\(tag)", value: tag)
                }
            }
            .padding(.horizontal, 2)
        }
        .frame(height: 26)
    }

    private func tagChip(title: String, value: String?) -> some View {
        let isSelected: Bool = {
            if let value, let current = viewModel.selectedTag {
                return value.caseInsensitiveCompare(current) == .orderedSame
            }
            return value == nil && viewModel.selectedTag == nil
        }()

        return Button {
            viewModel.selectedTag = value
        } label: {
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(isSelected ? Color.accentColor : Color.clear, in: Capsule())
                .icvGlassCapsule(
                    interactive: true,
                    fallback: isSelected ? Color.accentColor : Color(uiColor: .secondarySystemGroupedBackground)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Notices

    private var fullAccessNotice: some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "lock.shield")
                .font(.caption)
                .foregroundStyle(.orange)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.keyboardNoFullAccessTitle(lang))
                    .font(.caption.weight(.semibold))
                Text(L10n.keyboardNoFullAccessBody(lang))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
    }

    private var appGroupNotice: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.caption2)
                .foregroundStyle(.orange)
            Text(L10n.keyboardNoAppGroupBanner(lang))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Clips List

    private var clipsListArea: some View {
        Group {
            if viewModel.visibleItems.isEmpty {
                VStack(spacing: 4) {
                    Spacer()
                    Image(systemName: "doc.on.clipboard")
                        .font(.title3)
                        .foregroundStyle(.tertiary)
                    Text(L10n.keyboardEmpty(lang))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(spacing: 6) {
                        ForEach(viewModel.visibleItems) { item in
                            clipCard(item)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func clipCard(_ item: ClipItem) -> some View {
        HStack(alignment: .center, spacing: 6) {
            // Main tap target: 1-tap insert text
            Button {
                onInsertText(item.content)
                viewModel.notifyInserted()
            } label: {
                HStack(alignment: .center, spacing: 7) {
                    if item.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    } else if item.kind == .link {
                        Image(systemName: "link")
                            .font(.caption2)
                            .foregroundStyle(.blue)
                    } else if item.kind == .phone {
                        Image(systemName: "phone")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        if let title = item.displayTitle {
                            Text(title)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            Text(item.singleLinePreview)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        } else {
                            Text(item.singleLinePreview)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }

                        if item.sensitiveKind != nil || !item.tags.isEmpty {
                            HStack(spacing: 4) {
                                if let sensitive = item.sensitiveKind {
                                    HStack(spacing: 2) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .font(.system(size: 8))
                                        Text(L10n.sensitiveBadge(sensitive, lang))
                                            .font(.system(size: 10, weight: .semibold))
                                    }
                                    .foregroundStyle(.orange)
                                }

                                ForEach(item.tags.prefix(2), id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(Color.accentColor)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Quick actions: 1-tap Pin & Delete
            HStack(spacing: 4) {
                Button {
                    viewModel.togglePin(item)
                } label: {
                    Image(systemName: item.isPinned ? "pin.fill" : "pin")
                        .font(.caption)
                        .foregroundStyle(item.isPinned ? .orange : .secondary)
                        .frame(width: 28, height: 28)
                        .background(
                            (item.isPinned ? Color.orange.opacity(0.14) : Color(uiColor: .tertiarySystemFill)),
                            in: Circle()
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.isPinned ? L10n.unpinAction(lang) : L10n.pinAction(lang))

                Button {
                    viewModel.deleteClip(item)
                } label: {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundStyle(.red.opacity(0.85))
                        .frame(width: 28, height: 28)
                        .background(Color.red.opacity(0.10), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.deleteAction(lang))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color(uiColor: .secondarySystemGroupedBackground).opacity(0.92), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Bottom Controls

    private var bottomControlBar: some View {
        HStack(spacing: 6) {
            if viewModel.needsInputModeSwitchKey {
                GlobeKeyRepresentable(onConfigure: onConfigureGlobeButton, onFallbackTap: onAdvanceInputMode)
                    .frame(width: 44, height: 38)
                    .icvGlassRoundedRect(
                        cornerRadius: 10,
                        interactive: true,
                        fallback: Color(uiColor: .tertiarySystemBackground)
                    )
            }

            Button {
                onInsertSpace()
            } label: {
                Text(L10n.keyboardSpace(lang))
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, minHeight: 38)
                    .icvGlassRoundedRect(
                        cornerRadius: 10,
                        interactive: true,
                        fallback: Color(uiColor: .secondarySystemGroupedBackground)
                    )
            }
            .buttonStyle(.plain)

            // Backspace with press-and-hold repeat support
            Image(systemName: "delete.left")
                .font(.body.weight(.medium))
                .foregroundStyle(.primary)
                .frame(width: 52, height: 38)
                .icvGlassRoundedRect(
                    cornerRadius: 10,
                    interactive: true,
                    fallback: Color(uiColor: .tertiarySystemBackground)
                )
                .contentShape(Rectangle())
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
                HStack(spacing: 4) {
                    Image(systemName: "return")
                        .font(.subheadline.weight(.semibold))
                    Text(L10n.keyboardReturn(lang))
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .frame(height: 38)
                .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
        }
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
