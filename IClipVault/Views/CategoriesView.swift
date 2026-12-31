import SwiftUI

struct CategoriesView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    @State private var isCreatingCategory = false
    @State private var editingCategoryName: String?
    @State private var deletingCategoryName: String?

    private var lang: AppLanguage { viewModel.language }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.settings.customTags.isEmpty {
                    ContentUnavailableView {
                        Label(L10n.categoryEmptyTitle(lang), systemImage: "folder")
                    } description: {
                        Text(L10n.categoryEmptySubtitle(lang))
                    } actions: {
                        Button(L10n.newCategoryTitle(lang)) {
                            isCreatingCategory = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(viewModel.settings.customTags, id: \.self) { category in
                            NavigationLink {
                                CategoryClipsDetailView(categoryName: category)
                            } label: {
                                HStack(spacing: ICVSpacing.sm) {
                                    CategoryBadgeIcon(style: viewModel.style(forCategory: category))

                                    Text(category)
                                        .font(.body)
                                        .foregroundStyle(ICVColors.primaryText)
                                        .lineLimit(1)

                                    Spacer()

                                    Text("\(viewModel.clipCount(forCategory: category))")
                                        .font(.subheadline)
                                        .foregroundStyle(ICVColors.secondaryText)
                                }
                                .frame(minHeight: ICVSpacing.minTouchTarget - 8)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    deletingCategoryName = category
                                } label: {
                                    Label(L10n.deleteAction(lang), systemImage: "trash")
                                }

                                Button {
                                    editingCategoryName = category
                                } label: {
                                    Label(L10n.editAction(lang), systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                            .contextMenu {
                                Button {
                                    editingCategoryName = category
                                } label: {
                                    Label(L10n.editAction(lang), systemImage: "pencil")
                                }

                                Button(role: .destructive) {
                                    deletingCategoryName = category
                                } label: {
                                    Label(L10n.deleteAction(lang), systemImage: "trash")
                                }
                            }
                        }
                        .onMove { source, destination in
                            viewModel.moveCategories(from: source, to: destination)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ICVInlineTitleToolbarItem(title: L10n.tabCategories(lang))

                if !viewModel.settings.customTags.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        EditButton()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isCreatingCategory = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(L10n.newCategoryTitle(lang))
                }
            }
            .sheet(isPresented: $isCreatingCategory) {
                CategoryEditorSheet(existingName: nil)
            }
            .sheet(item: Binding(
                get: { editingCategoryName.map { EditableCategoryWrapper(name: $0) } },
                set: { editingCategoryName = $0?.name }
            )) { wrapper in
                CategoryEditorSheet(existingName: wrapper.name)
            }
            .confirmationDialog(
                L10n.categoryDeleteConfirmTitle(deletingCategoryName ?? "", lang),
                isPresented: Binding(
                    get: { deletingCategoryName != nil },
                    set: { if !$0 { deletingCategoryName = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button(L10n.deleteAction(lang), role: .destructive) {
                    if let target = deletingCategoryName {
                        viewModel.deleteCategory(target)
                    }
                    deletingCategoryName = nil
                }
                Button(L10n.cancelAction(lang), role: .cancel) {
                    deletingCategoryName = nil
                }
            } message: {
                Text(L10n.categoryDeleteConfirmMessage(lang))
            }
        }
    }
}

private struct EditableCategoryWrapper: Identifiable {
    let name: String
    var id: String { name }
}

private struct CategoryClipsDetailView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.openURL) private var openURL

    let categoryName: String

    @State private var isAddingClip = false
    @State private var editingClip: ClipItem?

    private var lang: AppLanguage { viewModel.language }
    private var categoryItems: [ClipItem] { viewModel.items(inCategory: categoryName) }

    var body: some View {
        Group {
            if categoryItems.isEmpty {
                ContentUnavailableView {
                    Label(L10n.emptyVaultTitle(lang), systemImage: viewModel.style(forCategory: categoryName).iconName)
                } description: {
                    Text(L10n.emptyVaultSubtitle(lang))
                } actions: {
                    Button(L10n.addManualClip(lang)) {
                        isAddingClip = true
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                List {
                    ForEach(categoryItems) { item in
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

                            Divider()

                            Button(role: .destructive) {
                                viewModel.deleteClip(item)
                            } label: {
                                Label(L10n.deleteAction(lang), systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(categoryName)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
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
            ClipEditorSheet(existingItem: nil, defaultCategory: categoryName)
        }
        .sheet(item: $editingClip) { clip in
            ClipEditorSheet(existingItem: clip, defaultCategory: nil)
        }
    }
}

private struct CategoryEditorSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    let existingName: String?

    @State private var name: String = ""
    @State private var selectedIcon: String = "folder.fill"
    @State private var selectedColor: CategoryColorToken = .blue

    private var lang: AppLanguage { viewModel.language }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.categoryNameLabel(lang)) {
                    HStack(spacing: ICVSpacing.sm) {
                        CategoryBadgeIcon(
                            style: CategoryStyle(iconName: selectedIcon, colorToken: selectedColor),
                            size: 34
                        )
                        TextField(L10n.categoryNamePlaceholder(lang), text: $name)
                            .textInputAutocapitalization(.sentences)
                    }
                }

                Section(L10n.categoryColorLabel(lang)) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: ICVSpacing.sm) {
                        ForEach(CategoryColorToken.allCases) { token in
                            Button {
                                selectedColor = token
                            } label: {
                                Circle()
                                    .fill(token.color)
                                    .frame(width: 28, height: 28)
                                    .overlay {
                                        if selectedColor == token {
                                            Image(systemName: "checkmark")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                            .frame(minWidth: 36, minHeight: 36)
                        }
                    }
                    .padding(.vertical, ICVSpacing.xxs)
                }

                Section(L10n.categoryIconLabel(lang)) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: ICVSpacing.sm) {
                        ForEach(CategoryStyle.selectableIcons, id: \.self) { icon in
                            let isSelected = selectedIcon == icon
                            Button {
                                selectedIcon = icon
                            } label: {
                                Image(systemName: icon)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(isSelected ? .white : ICVColors.primaryText)
                                    .frame(width: 40, height: 40)
                                    .background(
                                        isSelected ? selectedColor.color : ICVColors.secondarySurface,
                                        in: RoundedRectangle(cornerRadius: ICVRadius.button, style: .continuous)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, ICVSpacing.xxs)
                }
            }
            .navigationTitle(existingName == nil ? L10n.newCategoryTitle(lang) : L10n.editCategoryTitle(lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancelAction(lang)) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.saveAction(lang)) {
                        let style = CategoryStyle(iconName: selectedIcon, colorToken: selectedColor)
                        if let existingName {
                            viewModel.renameCategory(from: existingName, to: name, style: style)
                        } else {
                            viewModel.addCategory(name: name, style: style)
                        }
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
            .onAppear {
                if let existingName {
                    name = existingName
                    let style = viewModel.style(forCategory: existingName)
                    selectedIcon = style.iconName
                    selectedColor = style.colorToken
                }
            }
        }
    }
}
