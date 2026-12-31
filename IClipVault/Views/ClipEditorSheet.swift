import SwiftUI

struct ClipEditorSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    let existingItem: ClipItem?
    let defaultCategory: String?

    @State private var titleText: String
    @State private var text: String
    @State private var selectedTags: [String]
    @State private var newTagInput: String = ""
    @State private var isPinned: Bool

    init(existingItem: ClipItem?, defaultCategory: String? = nil) {
        self.existingItem = existingItem
        self.defaultCategory = defaultCategory
        _titleText = State(initialValue: existingItem?.title ?? "")
        _text = State(initialValue: existingItem?.content ?? "")
        if let existingItem {
            _selectedTags = State(initialValue: existingItem.tags)
        } else if let defaultCategory, !defaultCategory.isEmpty {
            _selectedTags = State(initialValue: [defaultCategory])
        } else {
            _selectedTags = State(initialValue: [])
        }
        _isPinned = State(initialValue: existingItem?.isPinned ?? false)
    }

    private var lang: AppLanguage { viewModel.language }

    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var allSelectableCategories: [String] {
        ClipItem.normalizeTags(viewModel.availableCategories + selectedTags)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.editorTitleLabel(lang)) {
                    TextField(L10n.editorTitlePlaceholder(lang), text: $titleText)
                        .textInputAutocapitalization(.sentences)
                }

                Section {
                    TextEditor(text: $text)
                        .frame(minHeight: 140)
                        .font(.body)

                    HStack {
                        let preview = ClipClassifier.classify(text)
                        Text(L10n.kindLabel(preview.kind, lang))
                            .font(.caption)
                            .foregroundStyle(ICVColors.secondaryText)

                        if let sensitive = preview.sensitive {
                            Text("· \(L10n.sensitiveBadge(sensitive, lang))")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(ICVColors.warning)
                        }

                        Spacer()

                        Text(L10n.charactersCount(text.count, lang))
                            .font(.caption)
                            .foregroundStyle(ICVColors.secondaryText)
                    }
                } header: {
                    HStack {
                        Text(L10n.editorContentLabel(lang))
                        Spacer()
                        PasteButton(payloadType: String.self) { strings in
                            if let pasted = strings.first, !pasted.isEmpty {
                                text = pasted
                            }
                        }
                        .controlSize(.mini)
                        .buttonBorderShape(.roundedRectangle(radius: 6))
                        .textCase(nil)
                    }
                }

                Section(L10n.editorTagsSection(lang)) {
                    ForEach(allSelectableCategories, id: \.self) { category in
                        let active = isTagSelected(category)
                        Button {
                            toggleTag(category)
                        } label: {
                            HStack(spacing: ICVSpacing.sm) {
                                CategoryBadgeIcon(style: viewModel.style(forCategory: category), size: 24)
                                Text(category)
                                    .foregroundStyle(ICVColors.primaryText)
                                Spacer()
                                if active {
                                    Image(systemName: "checkmark")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(ICVColors.accent)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    HStack {
                        TextField(L10n.editorNewTagPlaceholder(lang), text: $newTagInput)
                            .onSubmit { addNewCategory() }
                        Button(L10n.editorAddTag(lang)) {
                            addNewCategory()
                        }
                        .disabled(newTagInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }

                Section {
                    Toggle(L10n.editorPinToggle(lang), isOn: $isPinned)
                }
            }
            .navigationTitle(existingItem == nil ? L10n.addManualClip(lang) : L10n.editClip(lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancelAction(lang)) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.saveAction(lang)) {
                        if let existingItem {
                            viewModel.updateClip(
                                id: existingItem.id,
                                content: text,
                                title: titleText,
                                tags: selectedTags,
                                isPinned: isPinned
                            )
                        } else {
                            viewModel.addManualClip(
                                content: text,
                                title: titleText,
                                tags: selectedTags,
                                isPinned: isPinned
                            )
                        }
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private func isTagSelected(_ tag: String) -> Bool {
        selectedTags.contains { $0.caseInsensitiveCompare(tag) == .orderedSame }
    }

    private func toggleTag(_ tag: String) {
        if let idx = selectedTags.firstIndex(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) {
            selectedTags.remove(at: idx)
        } else {
            selectedTags.append(tag)
        }
    }

    private func addNewCategory() {
        let trimmed = newTagInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if !isTagSelected(trimmed) {
            selectedTags.append(trimmed)
        }
        viewModel.addCategory(name: trimmed)
        newTagInput = ""
    }
}
