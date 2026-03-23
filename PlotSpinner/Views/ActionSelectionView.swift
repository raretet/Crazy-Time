import SwiftUI

struct ActionSelectionView: View {
    @ObservedObject var storyViewModel: StoryViewModel
    let onDismiss: (Bool) -> Void
    
    @State private var isLoading = false
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Story Saved!")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.top, 40)
                
                Text("What would you like to do next?")
                    .font(.headline)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Spacer()
                
                VStack(spacing: 16) {
                    
                    CustomButton(
                        title: "Continue generation in this chapter",
                        action: {
                            isLoading = true
                            Task {
                                
                                await storyViewModel.generateStoryOptions()
                                await MainActor.run {
                                    isLoading = false
                                    
                                    onDismiss(false)
                                }
                            }
                        },
                        backgroundColor: AppColors.accentPurple,
                        isEnabled: !isLoading && !storyViewModel.isLoading && storyViewModel.currentElement != nil
                    )
                    
                    CustomButton(
                        title: "Spin wheel for new choice",
                        action: {
                            
                            storyViewModel.currentElement = nil
                            storyViewModel.storyOptions = []
                            storyViewModel.selectedStoryOption = nil
                            
                            storyViewModel.shouldNavigateToTab = 0
                            
                            onDismiss(true)
                        },
                        backgroundColor: AppColors.accentOrange,
                        isEnabled: !isLoading
                    )
                    
                    CustomButton(
                        title: "Finish chapter",
                        action: {
                            
                            storyViewModel.finishChapter()
                            
                            storyViewModel.shouldNavigateToTab = 1
                            
                            onDismiss(true)
                        },
                        backgroundColor: AppColors.accentGreen,
                        isEnabled: !isLoading
                    )
                }
                .padding(.horizontal)
                
                Spacer()
                
                if isLoading || storyViewModel.isLoading {
                    HStack(spacing: 12) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentPurple))
                        
                        Text("Generating story options...")
                            .font(.headline)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding()
                }
                
                if let error = storyViewModel.errorMessage {
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(AppColors.accentPink)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(AppColors.accentPink.opacity(0.2))
                        )
                        .padding(.horizontal)
                }
            }
            .padding()
            .padding(.bottom, 40)
        }
        .forceDarkAppearance()
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 0)
        }
    }
}
