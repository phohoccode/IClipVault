import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    @State private var isExporting = false
    @State private var exportDocument = ClipBackupDocument()
    @State private var isImporting = false
    @State private var showClearConfirm = false

    private var lang: AppLanguage { viewModel.language }

    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.settingsGeneralSection(lang)) {
                    Picker(
                        L10n.settingsLanguage(lang),
                        selection: Binding(
                            get: { viewModel.settings.language },
                            set: { newValue in
                                viewModel.updateSettings { $0.language = newValue }
                            }
                        )
                    ) {
                        ForEach(AppLanguage.allCases) { option in
                            Text(option.displayName).tag(option)
                        }
                    }

                    Toggle(
                        L10n.settingsAutoCapture(lang),
                        isOn: Binding(
                            get: { viewModel.settings.autoCaptureOnOpen },
                            set: { newValue in
                                viewModel.updateSettings { $0.autoCaptureOnOpen = newValue }
                            }
                        )
                    )
                }

                Section {
                    Picker(
                        L10n.settingsMaxUnpinned(lang),
                        selection: Binding(
                            get: { viewModel.settings.maxUnpinnedItems },
                            set: { newValue in
                                viewModel.updateSettings { $0.maxUnpinnedItems = newValue }
                            }
                        )
                    ) {
                        ForEach(VaultSettings.allowedMaxLimits, id: \.self) { limit in
                            Text(L10n.maxItemsOption(limit, lang)).tag(limit)
                        }
                    }

                    Picker(
                        L10n.settingsAutoDelete(lang),
                        selection: Binding(
                            get: { viewModel.settings.autoDeleteDays ?? -1 },
                            set: { newValue in
                                viewModel.updateSettings { $0.autoDeleteDays = newValue > 0 ? newValue : nil }
                            }
                        )
                    ) {
                        ForEach(VaultSettings.allowedRetentionDays, id: \.self) { days in
                            Text(L10n.retentionOption(days, lang)).tag(days ?? -1)
                        }
                    }
                } header: {
                    Text(L10n.settingsStorageSection(lang))
                } footer: {
                    Text(L10n.settingsPinnedNote(lang))
                }

                Section {
                    Button {
                        if let doc = viewModel.makeBackupDocument() {
                            exportDocument = doc
                            isExporting = true
                        }
                    } label: {
                        Label(L10n.settingsExportJSON(lang), systemImage: "square.and.arrow.up")
                    }

                    Button {
                        isImporting = true
                    } label: {
                        Label(L10n.settingsImportJSON(lang), systemImage: "square.and.arrow.down")
                    }

                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label(
                            "\(L10n.settingsClearUnpinned(lang)) (\(viewModel.unpinnedCount))",
                            systemImage: "trash"
                        )
                    }
                    .disabled(viewModel.unpinnedCount == 0)
                } header: {
                    Text(L10n.settingsBackupSection(lang))
                } footer: {
                    Text(L10n.settingsPrivacyNote(lang))
                }

                Section(L10n.diagnosticsSection(lang)) {
                    HStack {
                        Image(systemName: viewModel.diagnostics.isUsingSharedAppGroup ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(viewModel.diagnostics.isUsingSharedAppGroup ? .green : .orange)
                        Text(
                            viewModel.diagnostics.isUsingSharedAppGroup
                                ? L10n.diagnosticsStatusOK(lang)
                                : L10n.diagnosticsStatusFallback(lang)
                        )
                        .font(.subheadline)
                    }

                    LabeledContent(L10n.diagnosticsActiveGroup(lang)) {
                        Text(viewModel.diagnostics.activeGroupID ?? "—")
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }

                    LabeledContent(L10n.diagnosticsBundleID(lang)) {
                        Text(viewModel.diagnostics.bundleIdentifier)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }

                    Button(L10n.diagnosticsRecheck(lang)) {
                        viewModel.recheckAppGroup()
                    }
                }
            }
            .navigationTitle(L10n.tabSettings(lang))
            .fileExporter(
                isPresented: $isExporting,
                document: exportDocument,
                contentType: .json,
                defaultFilename: defaultBackupFilename()
            ) { result in
                viewModel.handleExportResult(result)
            }
            .fileImporter(
                isPresented: $isImporting,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let first = urls.first {
                        viewModel.importBackup(from: first)
                    }
                case .failure(let error):
                    viewModel.showToast("\(L10n.toastErrorPrefix(lang))\(error.localizedDescription)")
                }
            }
            .confirmationDialog(
                L10n.settingsClearUnpinnedConfirmTitle(lang),
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button(L10n.settingsClearUnpinned(lang), role: .destructive) {
                    viewModel.clearUnpinned()
                }
                Button(L10n.cancelAction(lang), role: .cancel) {}
            } message: {
                Text(L10n.settingsClearUnpinnedConfirmMessage(lang))
            }
        }
    }

    private func defaultBackupFilename() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmm"
        return "IClipVault-Backup-\(formatter.string(from: Date()))"
    }
}
