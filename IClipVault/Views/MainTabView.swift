import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedTab: Int = 0
    @State private var showSetupSheet: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: $selectedTab) {
                ClipsListView(onOpenGuide: { showSetupSheet = true })
                    .tabItem {
                        Label(L10n.tabVault(viewModel.language), systemImage: "doc.on.clipboard")
                    }
                    .tag(0)

                CategoriesView()
                    .tabItem {
                        Label(L10n.tabCategories(viewModel.language), systemImage: "folder")
                    }
                    .tag(1)

                SettingsView()
                    .tabItem {
                        Label(L10n.tabSettings(viewModel.language), systemImage: "gearshape")
                    }
                    .badge(viewModel.diagnostics.isSharedBetweenTargets ? nil : "!")
                    .tag(2)
            }

            if let message = viewModel.feedbackMessage {
                feedbackBanner(message)
                    .padding(.top, ICVSpacing.xs)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .preferredColorScheme(viewModel.settings.appearance.colorScheme)
        .environment(\.locale, Locale(identifier: viewModel.language.localeIdentifier))
        .animation(reduceMotion ? .none : .snappy(duration: 0.22), value: viewModel.feedbackMessage)
        .sheet(isPresented: $showSetupSheet) {
            NavigationStack {
                SetupGuideView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(L10n.doneAction(viewModel.language)) {
                                showSetupSheet = false
                            }
                        }
                    }
            }
        }
    }

    private func feedbackBanner(_ message: String) -> some View {
        HStack(spacing: ICVSpacing.xs) {
            Image(systemName: "checkmark.circle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(ICVColors.accent)
            Text(message)
                .font(.footnote.weight(.medium))
                .foregroundStyle(ICVColors.primaryText)
                .lineLimit(1)
        }
        .padding(.horizontal, ICVSpacing.md)
        .padding(.vertical, ICVSpacing.xs + 2)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: ICVRadius.control, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ICVRadius.control, style: .continuous)
                .stroke(ICVColors.separator.opacity(0.4), lineWidth: 0.5)
        )
        .allowsHitTesting(false)
        .accessibilityAddTraits(.isStaticText)
    }
}
