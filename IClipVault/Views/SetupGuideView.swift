import SwiftUI

struct SetupGuideView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    private var lang: AppLanguage { viewModel.language }
    private var diag: AppGroupDiagnostics { viewModel.diagnostics }

    var body: some View {
        NavigationStack {
            List {
                Section(L10n.diagnosticsSection(lang)) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: diag.isUsingSharedAppGroup ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                                .font(.title3)
                                .foregroundStyle(diag.isUsingSharedAppGroup ? .green : .orange)
                            Text(
                                diag.isUsingSharedAppGroup
                                    ? L10n.diagnosticsStatusOK(lang)
                                    : L10n.diagnosticsStatusFallback(lang)
                            )
                            .font(.headline)
                        }

                        if !diag.isUsingSharedAppGroup {
                            Text(L10n.diagnosticsFallbackExplain(lang))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)

                    LabeledContent(L10n.diagnosticsActiveGroup(lang)) {
                        Text(diag.activeGroupID ?? "None")
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }

                    LabeledContent(L10n.diagnosticsBundleID(lang)) {
                        Text(diag.bundleIdentifier)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }

                    LabeledContent(L10n.diagnosticsProvisionedGroups(lang)) {
                        Text(diag.provisioningGroupIDs.isEmpty ? "—" : diag.provisioningGroupIDs.joined(separator: ", "))
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.trailing)
                    }

                    Button {
                        viewModel.recheckAppGroup()
                    } label: {
                        Label(L10n.diagnosticsRecheck(lang), systemImage: "arrow.clockwise")
                    }

                    Button {
                        viewModel.openSystemSettings()
                    } label: {
                        Label(L10n.openIOSSettings(lang), systemImage: "gear")
                    }
                }

                Section {
                    guideRow(
                        icon: "keyboard",
                        color: .blue,
                        title: L10n.guideStep1Title(lang),
                        body: L10n.guideStep1Body(lang)
                    )

                    guideRow(
                        icon: "doc.on.clipboard",
                        color: .green,
                        title: L10n.guideStep2Title(lang),
                        body: L10n.guideStep2Body(lang)
                    )

                    guideRow(
                        icon: "hand.tap",
                        color: .purple,
                        title: L10n.guideStep3Title(lang),
                        body: L10n.guideStep3Body(lang)
                    )
                } header: {
                    Text(L10n.tabGuide(lang))
                } footer: {
                    Text(L10n.guideHeaderSubtitle(lang))
                }

                Section {
                    guideRow(
                        icon: "clock.arrow.circlepath",
                        color: .orange,
                        title: L10n.guideSideloadNoteTitle(lang),
                        body: L10n.guideSideloadNoteBody(lang)
                    )
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(L10n.tabGuide(lang))
        }
    }

    private func guideRow(icon: String, color: Color, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 22)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            Text(body)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }
}
