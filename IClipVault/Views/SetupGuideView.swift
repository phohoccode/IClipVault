import SwiftUI

struct SetupGuideView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    private var lang: AppLanguage { viewModel.language }
    private var diag: AppGroupDiagnostics { viewModel.diagnostics }

    var body: some View {
        List {
            Section(L10n.diagnosticsSection(lang)) {
                VStack(alignment: .leading, spacing: ICVSpacing.xs) {
                    HStack(spacing: ICVSpacing.xs) {
                        Image(systemName: diag.isSharedBetweenTargets ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .font(.title3)
                            .foregroundStyle(diag.isSharedBetweenTargets ? .green : ICVColors.warning)
                        Text(L10n.diagnosticsStatus(for: diag.storageMode, lang))
                            .font(.headline)
                    }

                    if !diag.isSharedBetweenTargets {
                        Text(L10n.diagnosticsFallbackExplain(lang))
                            .font(.footnote)
                            .foregroundStyle(ICVColors.secondaryText)
                    }
                }
                .padding(.vertical, ICVSpacing.xxs)

                LabeledContent(L10n.diagnosticsActiveChannel(lang)) {
                    Text(diag.activeSharedIdentifier ?? "—")
                        .font(.caption.monospaced())
                        .foregroundStyle(ICVColors.secondaryText)
                        .textSelection(.enabled)
                }

                LabeledContent(L10n.diagnosticsBundleID(lang)) {
                    Text(diag.bundleIdentifier)
                        .font(.caption.monospaced())
                        .foregroundStyle(ICVColors.secondaryText)
                        .textSelection(.enabled)
                }

                LabeledContent(L10n.diagnosticsProvisionedGroups(lang)) {
                    let allGroups = diag.provisioningGroupIDs + diag.provisioningKeychainGroups
                    Text(allGroups.isEmpty ? "—" : allGroups.joined(separator: ", "))
                        .font(.caption.monospaced())
                        .foregroundStyle(ICVColors.secondaryText)
                        .multilineTextAlignment(.trailing)
                }

                Button {
                    viewModel.recheckSharedStorage()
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
                Text(L10n.setupGuideTitle(lang))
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
        .navigationTitle(L10n.setupGuideTitle(lang))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func guideRow(icon: String, color: Color, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: ICVSpacing.xxs + 2) {
            HStack(spacing: ICVSpacing.xs) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 20)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            Text(body)
                .font(.footnote)
                .foregroundStyle(ICVColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, ICVSpacing.xxs)
    }
}
