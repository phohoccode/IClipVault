import SwiftUI

struct ClipEditorSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    let existingItem: ClipItem?

    @State private var titleText: String
    @State private var text: String
    @State private var selectedTags: [String]
    @State private var newTagInput: String = ""
    @State private var isPinned: Bool

    init(existingItem: ClipItem?) {
        self.existingItem = existingItem
        _titleText = State(initialValue: existingItem?.title ?? "")
        _text = State(initialValue: existingItem?.content ?? "")
        _selectedTags = State(initialValue: existingItem?.tags ?? [])
        _isPinned = State(initialValue: existingItem?.isPinned ?? false)
    }

    private var lang: AppLanguage { viewModel.language }

    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var allSelectableTags: [String] {
        ClipItem.normalizeTags(viewModel.availableTags + selectedTags)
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
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)

                        if let sensitive = preview.sensitive {
                            Text("· \(L10n.sensitiveBadge(sensitive, lang))")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.orange)
                        }

                        Spacer()

                        Text(L10n.charactersCount(text.count, lang))
                            .font(.caption)
                            .foregroundStyle(.secondary)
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
                        .buttonBorderShape(.capsule)
                        .textCase(nil)
                    }
                }

                Section(L10n.editorTagsSection(lang)) {
                    if !allSelectableTags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(allSelectableTags, id: \.self) { tag in
                                    let active = isTagSelected(tag)
                                    Button {
                                        toggleTag(tag)
                                    } label: {
                                        HStack(spacing: 4) {
                                            if active {
                                                Image(systemName: "checkmark")
                                                    .font(.caption2.weight(.bold))
                                            }
                                            Text("#\(tag)")
                                                .font(.caption.weight(.semibold))
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .foregroundStyle(active ? .white : .primary)
                                        .background(
                                            active ? Color.accentColor : Color(uiColor: .secondarySystemFill),
                                            in: Capsule()
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    HStack {
                        TextField(L10n.editorNewTagPlaceholder(lang), text: $newTagInput)
                            .onSubmit { addNewTag() }
                        Button(L10n.editorAddTag(lang)) {
                            addNewTag()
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

    private func addNewTag() {
        let trimmed = newTagInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if !isTagSelected(trimmed) {
            selectedTags.append(trimmed)
        }
        viewModel.addCustomTag(trimmed)
        newTagInput = ""
    }
}
