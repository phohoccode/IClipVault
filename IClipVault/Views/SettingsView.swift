import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    @State private var isExporting = false
    @State private var exportDocument = ClipBackupDocument()
    @State private var isImporting = false
    @State private var showClearConfirm = false

    private var lang: AppLanguage { viewModel.language }

    private var appVersionText: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "2.1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "4"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                // 1. Keyboard
                Section {
                    LabeledContent(L10n.settingsKeyboardExtensionStatus(lang)) {
                        HStack(spacing: 6) {
                            Image(systemName: viewModel.diagnostics.isSharedBetweenTargets ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                .foregroundStyle(viewModel.diagnostics.isSharedBetweenTargets ? .green : ICVColors.warning)
                            Text(L10n.diagnosticsShortStatus(for: viewModel.diagnostics.storageMode, lang))
                                .foregroundStyle(ICVColors.secondaryText)
                        }
                    }

                    LabeledContent(L10n.settingsKeyboardFullAccessLabel(lang)) {
                        Text(L10n.settingsKeyboardFullAccessValue(viewModel.keyboardHeartbeat, lang))
                            .font(.subheadline)
                            .foregroundStyle(ICVColors.secondaryText)
                            .multilineTextAlignment(.trailing)
                    }

                    NavigationLink {
                        SetupGuideView()
                    } label: {
                        Label(L10n.setupGuideTitle(lang), systemImage: "keyboard")
                    }

                    Button {
                        viewModel.openSystemSettings()
                    } label: {
                        Label(L10n.openIOSSettings(lang), systemImage: "gear")
                    }
                } header: {
                    Text(L10n.settingsKeyboardSection(lang))
                } footer: {
                    Text(L10n.settingsKeyboardFooter(lang))
                }

                // 2. Clipboard
                Section {
                    Toggle(
                        L10n.settingsAutoCapture(lang),
                        isOn: Binding(
                            get: { viewModel.settings.autoCaptureOnOpen },
                            set: { newValue in
                                viewModel.updateSettings { $0.autoCaptureOnOpen = newValue }
                            }
                        )
                    )

                    Toggle(
                        L10n.settingsAutoCaptureKeyboard(lang),
                        isOn: Binding(
                            get: { viewModel.settings.autoCaptureOnKeyboardOpen },
                            set: { newValue in
                                viewModel.updateSettings { $0.autoCaptureOnKeyboardOpen = newValue }
                            }
                        )
                    )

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

                    Picker(
                        L10n.settingsOTPAutoDelete(lang),
                        selection: Binding(
                            get: { viewModel.settings.otpAutoDeleteMinutes ?? -1 },
                            set: { newValue in
                                viewModel.updateSettings { $0.otpAutoDeleteMinutes = newValue > 0 ? newValue : nil }
                            }
                        )
                    ) {
                        ForEach(VaultSettings.allowedOTPRetentionMinutes, id: \.self) { mins in
                            Text(L10n.otpRetentionOption(mins, lang)).tag(mins ?? -1)
                        }
                    }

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
                    Text(L10n.settingsClipboardSection(lang))
                } footer: {
                    Text(L10n.settingsPinnedNote(lang))
                }

                // 3. Appearance & Language
                Section(L10n.settingsAppearanceSection(lang)) {
                    Picker(
                        L10n.settingsThemeLabel(lang),
                        selection: Binding(
                            get: { viewModel.settings.appearance },
                            set: { newValue in
                                viewModel.updateSettings { $0.appearance = newValue }
                            }
                        )
                    ) {
                        ForEach(AppAppearance.allCases) { option in
                            Text(L10n.appearanceName(option, lang)).tag(option)
                        }
                    }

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
                }

                // 4. Security
                Section {
                    Toggle(
                        L10n.settingsFaceIDToggle(lang),
                        isOn: Binding(
                            get: { viewModel.settings.requireFaceID },
                            set: { newValue in
                                viewModel.updateSettings { $0.requireFaceID = newValue }
                            }
                        )
                    )
                } header: {
                    Text(L10n.settingsSecuritySection(lang))
                } footer: {
                    Text(L10n.settingsFaceIDFooter(lang))
                }

                // 5. Shortcuts
                Section {
                    Button {
                        viewModel.openShortcutsApp()
                    } label: {
                        Label(L10n.openShortcutsApp(lang), systemImage: "square.stack.3d.up")
                    }

                    NavigationLink {
                        SetupGuideView()
                    } label: {
                        Label(L10n.settingsShortcutsGuideTitle(lang), systemImage: "hand.tap")
                    }
                } header: {
                    Text(L10n.settingsShortcutsSection(lang))
                } footer: {
                    Text(L10n.settingsShortcutsSummary(lang))
                }

                // 6. About
                Section(L10n.settingsAboutSection(lang)) {
                    LabeledContent(L10n.settingsVersionLabel(lang), value: appVersionText)

                    LabeledContent(L10n.settingsPrivacyLabel(lang), value: L10n.settingsPrivacyValue(lang))

                    if let repoURL = URL(string: "https://github.com/phohoccode/IClipVault") {
                        Link(destination: repoURL) {
                            Label(L10n.settingsGitHubLabel(lang), systemImage: "chevron.left.forwardslash.chevron.right")
                        }
                    }

                    NavigationLink {
                        SetupGuideView()
                    } label: {
                        Label(L10n.setupGuideTitle(lang), systemImage: "book")
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ICVInlineTitleToolbarItem(title: L10n.tabSettings(lang))
            }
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
                    viewModel.showFeedback("\(L10n.toastErrorPrefix(lang))\(error.localizedDescription)")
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
