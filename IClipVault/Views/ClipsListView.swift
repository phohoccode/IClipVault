import SwiftUI

struct ClipsListView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.openURL) private var openURL

    let onOpenGuide: () -> Void

    @State private var isAddingClip = false
    @State private var editingClip: ClipItem?

    private var lang: AppLanguage { viewModel.language }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if !viewModel.diagnostics.isSharedBetweenTargets {
                    appGroupWarningBanner
                }

                filterBar

                if !viewModel.availableTags.isEmpty {
                    tagFilterBar
                }

                contentView
            }
            .navigationTitle("IClipVault")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .automatic),
                prompt: L10n.searchPlaceholder(lang)
            )
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    PasteButton(payloadType: String.self) { strings in
                        viewModel.handlePastedStrings(strings)
                    }
                    .buttonBorderShape(.capsule)
                    .controlSize(.small)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isAddingClip = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(L10n.addManualClip(lang))
                }
            }
            .sheet(isPresented: $isAddingClip) {
                ClipEditorSheet(existingItem: nil)
            }
            .sheet(item: $editingClip) { clip in
                ClipEditorSheet(existingItem: clip)
            }
        }
    }

    private var appGroupWarningBanner: some View {
        Button(action: onOpenGuide) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Text(L10n.diagnosticsStatusFallback(lang))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.orange.opacity(0.14))
        }
        .buttonStyle(.plain)
    }

    private var filterBar: some View {
        Picker("", selection: $viewModel.selectedFilter) {
            Text(L10n.filterAll(lang)).tag(ClipFilter.all)
            Text(L10n.filterPinned(lang)).tag(ClipFilter.pinned)
            Text(L10n.filterLinks(lang)).tag(ClipFilter.links)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var tagFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                tagChip(title: L10n.allTagsFilter(lang), tagValue: nil)
                ForEach(viewModel.availableTags, id: \.self) { tag in
                    tagChip(title: "#\(tag)", tagValue: tag)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }

    private func tagChip(title: String, tagValue: String?) -> some View {
        let isSelected: Bool = {
            if let tagValue, let current = viewModel.selectedTag {
                return tagValue.caseInsensitiveCompare(current) == .orderedSame
            }
            return tagValue == nil && viewModel.selectedTag == nil
        }()

        return Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                viewModel.selectedTag = tagValue
            }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    isSelected ? Color.accentColor : Color.clear,
                    in: Capsule()
                )
                .icvGlassCapsule(
                    interactive: true,
                    fallback: isSelected ? Color.accentColor : Color(uiColor: .secondarySystemGroupedBackground)
                )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var contentView: some View {
        if viewModel.items.isEmpty {
            ContentUnavailableView {
                Label(L10n.emptyVaultTitle(lang), systemImage: "doc.on.clipboard")
            } description: {
                Text(L10n.emptyVaultSubtitle(lang))
            } actions: {
                PasteButton(payloadType: String.self) { strings in
                    viewModel.handlePastedStrings(strings)
                }
                .buttonBorderShape(.capsule)
            }
        } else if viewModel.filteredItems.isEmpty {
            ContentUnavailableView(
                L10n.emptySearchTitle(lang),
                systemImage: "magnifyingglass",
                description: Text(L10n.emptySearchSubtitle(lang))
            )
        } else {
            List {
                if viewModel.selectedFilter == .all {
                    if !viewModel.pinnedFilteredItems.isEmpty {
                        Section(L10n.sectionPinned(lang)) {
                            ForEach(viewModel.pinnedFilteredItems) { item in
                                row(for: item)
                            }
                        }
                    }

                    if !viewModel.recentFilteredItems.isEmpty {
                        Section(L10n.sectionRecent(lang)) {
                            ForEach(viewModel.recentFilteredItems) { item in
                                row(for: item)
                            }
                        }
                    }
                } else {
                    ForEach(viewModel.filteredItems) { item in
                        row(for: item)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .refreshable {
                viewModel.reload()
                viewModel.captureFromPasteboard(userInitiated: false)
            }
        }
    }

    private func row(for item: ClipItem) -> some View {
        Button {
            viewModel.copyItem(item)
        } label: {
            ClipRowView(item: item, language: lang)
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button {
                viewModel.togglePin(item)
            } label: {
                Label(
                    item.isPinned ? L10n.unpinAction(lang) : L10n.pinAction(lang),
                    systemImage: item.isPinned ? "pin.slash" : "pin"
                )
            }
            .tint(.orange)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                viewModel.deleteClip(item)
            } label: {
                Label(L10n.deleteAction(lang), systemImage: "trash")
            }
        }
        .contextMenu {
            Button {
                viewModel.copyItem(item)
            } label: {
                Label(L10n.copyAction(lang), systemImage: "doc.on.doc")
            }

            if let url = item.firstURL {
                Button {
                    openURL(url)
                } label: {
                    Label(L10n.openLinkAction(lang), systemImage: "safari")
                }
            }

            Button {
                viewModel.togglePin(item)
            } label: {
                Label(
                    item.isPinned ? L10n.unpinAction(lang) : L10n.pinAction(lang),
                    systemImage: item.isPinned ? "pin.slash" : "pin"
                )
            }

            Button {
                editingClip = item
            } label: {
                Label(L10n.editAction(lang), systemImage: "pencil")
            }

            Divider()

            Button(role: .destructive) {
                viewModel.deleteClip(item)
            } label: {
                Label(L10n.deleteAction(lang), systemImage: "trash")
            }
        }
    }
}
