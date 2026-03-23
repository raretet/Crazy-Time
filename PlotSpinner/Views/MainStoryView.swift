import SwiftUI

struct MainStoryView: View {
    @ObservedObject var viewModel: StoryViewModel
    @ObservedObject var achievementViewModel = AchievementViewModel.shared
    @State private var selectedTab = 0
    
    private let navigationTabs: [NavigationTab] = [
        NavigationTab(assetName: "wheelIcon", title: "Wheel", color: AppColors.accentPurple),
        NavigationTab(assetName: "storyIcon", title: "Story", color: AppColors.accentCyan),
        NavigationTab(assetName: "achievesIcon", title: "Achievements", color: AppColors.accentOrange)
    ]
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ZStack {
                    PlotWheelView(storyViewModel: viewModel)
                        .opacity(selectedTab == 0 ? 1 : 0)
                        .allowsHitTesting(selectedTab == 0)
                        .zIndex(selectedTab == 0 ? 1 : 0)
                    
                    StoryGenerationView(storyViewModel: viewModel)
                        .opacity(selectedTab == 1 ? 1 : 0)
                        .allowsHitTesting(selectedTab == 1)
                        .zIndex(selectedTab == 1 ? 1 : 0)
                    
                    AchievementsView(achievementViewModel: achievementViewModel)
                        .opacity(selectedTab == 2 ? 1 : 0)
                        .allowsHitTesting(selectedTab == 2)
                        .zIndex(selectedTab == 2 ? 1 : 0)
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .safeAreaInset(edge: .bottom) {
            CustomNavigationBar(tabs: navigationTabs, selectedTab: $selectedTab)
                .background(AppColors.darkBlue)
        }
        .forceDarkAppearance()
        .onChange(of: viewModel.isLoading) { isLoading in
            if isLoading && selectedTab != 1 {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selectedTab = 1
                }
            }
        }
        .onChange(of: viewModel.shouldNavigateToTab) { targetTab in
            if let tab = targetTab, tab >= 0 && tab < navigationTabs.count {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selectedTab = tab
                }
                viewModel.shouldNavigateToTab = nil
            }
        }
    }
}
