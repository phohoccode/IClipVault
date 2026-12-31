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
            Group {
                if viewModel.items.isEmpty {
                    emptyVaultView
                } else {
                    vaultListView
                }
            }
            .background(ICVColors.groupedBackground)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .automatic),
                prompt: L10n.searchPlaceholder(lang)
            )
            .toolbar {
                ICVInlineTitleToolbarItem(title: L10n.tabVault(lang))

                if !viewModel.items.isEmpty {
                    if #available(iOS 26.0, *) {
                        ToolbarItem(placement: .topBarTrailing) {
                            PasteButton(payloadType: String.self) { strings in
                                viewModel.handlePastedStrings(strings)
                            }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.glass)
                            .buttonBorderShape(.circle)
                        }
                        .sharedBackgroundVisibility(.hidden)
                    } else {
                        ToolbarItem(placement: .topBarTrailing) {
                            PasteButton(payloadType: String.self) { strings in
                                viewModel.handlePastedStrings(strings)
                            }
                            .labelStyle(.iconOnly)
                            .buttonBorderShape(.circle)
                        }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isAddingClip = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(L10n.addManualClip(lang))
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if !viewModel.availableCategories.isEmpty {
                            Menu(L10n.categoryFilterLabel(lang)) {
                                Button {
                                    viewModel.selectedCategory = nil
                                } label: {
                                    if viewModel.selectedCategory == nil {
                                        Label(L10n.allCategories(lang), systemImage: "checkmark")
                                    } else {
                                        Text(L10n.allCategories(lang))
                                    }
                                }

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
                            }
                        }

                        Button {
                            viewModel.reload()
                            viewModel.captureFromPasteboard(userInitiated: false)
                        } label: {
                            Label(L10n.refreshAction(lang), systemImage: "arrow.clockwise")
                        }

                        Divider()

                        Button(action: onOpenGuide) {
                            Label(L10n.setupGuideTitle(lang), systemImage: "questionmark.circle")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel(L10n.moreOptions(lang))
                }
            }
            .sheet(isPresented: $isAddingClip) {
                ClipEditorSheet(existingItem: nil, defaultCategory: viewModel.selectedCategory)
            }
            .sheet(item: $editingClip) { clip in
                ClipEditorSheet(existingItem: clip, defaultCategory: nil)
            }
        }
    }

    // MARK: - Empty State (Single Primary CTA, No Duplicate Controls)

    private var emptyVaultView: some View {
        ContentUnavailableView {
            Label(L10n.emptyVaultTitle(lang), systemImage: "doc.on.clipboard")
        } description: {
            Text(L10n.emptyVaultSubtitle(lang))
        } actions: {
            VStack(spacing: ICVSpacing.sm) {
                PasteButton(payloadType: String.self) { strings in
                    viewModel.handlePastedStrings(strings)
                }
                .icvGlassButtonStyle(prominent: true)
                .controlSize(.large)

                Button(L10n.setupGuideTitle(lang), action: onOpenGuide)
                    .font(.subheadline)
                    .foregroundStyle(ICVColors.secondaryText)
            }
        }
    }

    // MARK: - Main Vault List

    private var vaultListView: some View {
        VStack(spacing: 0) {
            if !viewModel.diagnostics.isSharedBetweenTargets {
                sharedStorageWarningBanner
            }

            controlsHeader

            if viewModel.filteredItems.isEmpty {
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
                                    clipRow(for: item)
                                }
                            }
                        }

                        ForEach(viewModel.recentTimeSections) { section in
                            Section(L10n.timeBucketTitle(section.bucket, lang)) {
                                ForEach(section.items) { item in
                                    clipRow(for: item)
                                }
                            }
                        }
                    } else {
                        ForEach(viewModel.filteredItems) { item in
                            clipRow(for: item)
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
    }

    private var controlsHeader: some View {
        VStack(spacing: ICVSpacing.xs) {
            Picker("", selection: $viewModel.selectedFilter) {
                Text(L10n.filterAll(lang)).tag(ClipFilter.all)
                Text(L10n.filterPinned(lang)).tag(ClipFilter.pinned)
                Text(L10n.filterLinks(lang)).tag(ClipFilter.links)
            }
            .pickerStyle(.segmented)

            if !viewModel.availableCategories.isEmpty {
                HStack {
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
                        HStack(spacing: ICVSpacing.xxs + 2) {
                            Image(systemName: "line.3.horizontal.decrease")
                                .font(.caption.weight(.medium))
                            Text(viewModel.selectedCategory ?? L10n.allCategories(lang))
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption2)
                        }
                        .foregroundStyle(viewModel.selectedCategory == nil ? ICVColors.secondaryText : ICVColors.accent)
                        .frame(minHeight: 32)
                    }

                    Spacer()

                    if viewModel.selectedCategory != nil {
                        Button {
                            viewModel.selectedCategory = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(ICVColors.tertiaryText)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.allCategories(lang))
                    }
                }
            }
        }
        .padding(.horizontal, ICVSpacing.md)
        .padding(.top, ICVSpacing.xs)
        .padding(.bottom, ICVSpacing.xs)
    }

    private var sharedStorageWarningBanner: some View {
        Button(action: onOpenGuide) {
            HStack(spacing: ICVSpacing.xs) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .foregroundStyle(ICVColors.warning)
                Text(L10n.diagnosticsStatus(for: viewModel.diagnostics.storageMode, lang))
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(ICVColors.primaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ICVColors.tertiaryText)
            }
            .padding(.horizontal, ICVSpacing.md)
            .padding(.vertical, ICVSpacing.sm)
            .background(ICVColors.warning.opacity(0.12))
        }
        .buttonStyle(.plain)
    }

    private func clipRow(for item: ClipItem) -> some View {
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
            .tint(ICVColors.pin)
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
                editingClip = item
            } label: {
                Label(L10n.editAction(lang), systemImage: "pencil")
            }

            Button {
                viewModel.togglePin(item)
            } label: {
                Label(
                    item.isPinned ? L10n.unpinAction(lang) : L10n.pinAction(lang),
                    systemImage: item.isPinned ? "pin.slash" : "pin"
                )
            }

            if !viewModel.availableCategories.isEmpty {
                Menu {
                    ForEach(viewModel.availableCategories, id: \.self) { category in
                        Button {
                            viewModel.moveClip(item, toCategory: category)
                        } label: {
                            if item.primaryCategory?.caseInsensitiveCompare(category) == .orderedSame {
                                Label(category, systemImage: "checkmark")
                            } else {
                                Text(category)
                            }
                        }
                    }

                    if !item.tags.isEmpty {
                        Divider()
                        Button(role: .destructive) {
                            viewModel.moveClip(item, toCategory: nil)
                        } label: {
                            Label(L10n.removeCategoryAction(lang), systemImage: "folder.badge.minus")
                        }
                    }
                } label: {
                    Label(L10n.moveToCategoryAction(lang), systemImage: "folder")
                }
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
