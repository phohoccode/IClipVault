import SwiftUI
import UIKit

struct ClipEditorSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    let existingItem: ClipItem?

    @State private var text: String
    @State private var isPinned: Bool

    init(existingItem: ClipItem?) {
        self.existingItem = existingItem
        _text = State(initialValue: existingItem?.content ?? "")
        _isPinned = State(initialValue: existingItem?.isPinned ?? false)
    }

    private var lang: AppLanguage { viewModel.language }

    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextEditor(text: $text)
                        .frame(minHeight: 160)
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
                        Button(L10n.editorPasteButton(lang)) {
                            if let pasted = UIPasteboard.general.string {
                                text = pasted
                            }
                        }
                        .font(.caption.weight(.semibold))
                        .textCase(nil)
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
                            viewModel.updateClip(id: existingItem.id, content: text, isPinned: isPinned)
                        } else {
                            viewModel.addManualClip(content: text, isPinned: isPinned)
                        }
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}
