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
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.82), in: Capsule())
                    .shadow(radius: 4)
                    .padding(.bottom, 64)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .allowsHitTesting(false)
            }
        }
    }
}
