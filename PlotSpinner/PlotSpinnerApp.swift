import SwiftUI

@main
struct PlotSpinnerApp: App {
    @State private var showOnboarding = !StorageService.shared.hasCompletedOnboarding()
    
    var body: some Scene {
        WindowGroup {
            if showOnboarding {
                OnboardingView(isPresented: $showOnboarding)
            } else {
                GenreSelectionView()
                    .forceDarkAppearance()
            }
        }
    }
}
