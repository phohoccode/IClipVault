import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                ClipsListView(onOpenGuide: { selectedTab = 2 })
                    .tabItem {
                        Label(L10n.tabVault(viewModel.language), systemImage: "doc.on.clipboard")
                    }
                    .tag(0)

                SettingsView()
                    .tabItem {
                        Label(L10n.tabSettings(viewModel.language), systemImage: "gearshape")
                    }
                    .tag(1)

                SetupGuideView()
                    .tabItem {
                        Label(L10n.tabGuide(viewModel.language), systemImage: "checklist")
                    }
                    .badge(viewModel.diagnostics.isSharedBetweenTargets ? nil : "!")
                    .tag(2)
            }

            if let toast = viewModel.toastMessage {
                Text(toast)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .icvGlassCapsule(
                        interactive: false,
                        fallback: Color(uiColor: .secondarySystemBackground).opacity(0.95)
                    )
                    .shadow(color: .black.opacity(0.14), radius: 8, y: 3)
                    .padding(.bottom, 74)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .allowsHitTesting(false)
            }
        }
    }
}
