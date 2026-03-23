import SwiftUI

struct StoryOptionsView: View {
    @ObservedObject var storyViewModel: StoryViewModel
    let onDismiss: () -> Void
    
    @State private var selectedIndex: Int? = nil
    @State private var showActionSelection = false
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Text("Story Options")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textPrimary)
                    
                    Spacer()
                    
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .padding()
                .background(AppColors.darkBlueSecondary)
                
            ScrollView {
                VStack(spacing: 24) {
                    if let element = storyViewModel.currentElement {
                        VStack(spacing: 8) {
                            Text(element.category.rawValue)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.accentCyan)
                            
                            Text("\"\(element.userInput)\"")
                                .font(.headline)
                                .foregroundColor(AppColors.textPrimary)
                                .italic()
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(AppColors.darkBlueTertiary)
                        )
                        .padding(.horizontal)
                        
                        if storyViewModel.isLoading {
                            VStack(spacing: 16) {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentPurple))
                                    .scaleEffect(1.5)
                                
                                Text("Generating 3 story options...")
                                    .font(.headline)
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(40)
                        } else {
                            if storyViewModel.storyOptions.isEmpty {
                                VStack(spacing: 16) {
                                    Text("Story options not generated yet")
                                        .font(.headline)
                                        .foregroundColor(AppColors.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(40)
                            } else {
                                VStack(spacing: 16) {
                                    Text("Choose your favorite story:")
                                        .font(.headline)
                                        .foregroundColor(AppColors.textSecondary)
                                    
                                    ForEach(Array(storyViewModel.storyOptions.enumerated()), id: \.offset) { index, storyOption in
                                        StoryOptionCard(
                                            storyText: storyOption,
                                            index: index + 1,
                                            isSelected: selectedIndex == index,
                                            onSelect: {
                                                selectedIndex = index
                                            }
                                        )
                                    }
                                    
                                    if selectedIndex != nil {
                                        CustomButton(
                                            title: "Save selected story",
                                            action: {
                                                if let index = selectedIndex,
                                                   index < storyViewModel.storyOptions.count {
                                                    let selectedStory = storyViewModel.storyOptions[index]
                                                    storyViewModel.selectAndSaveStoryOption(selectedStory)
                                                    showActionSelection = true
                                                }
                                            },
                                            backgroundColor: AppColors.accentGreen,
                                            isEnabled: !storyViewModel.isLoading
                                        )
                                    }
                                }
                                .padding(.horizontal)
                            }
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
                }
                .padding(.vertical)
                    .padding(.bottom, 40)
                }
            }
        }
        .forceDarkAppearance()
        .onChange(of: storyViewModel.storyOptions) { newOptions in
            if !newOptions.isEmpty {
                selectedIndex = nil
            }
        }
        .fullScreenCover(isPresented: $showActionSelection) {
            ActionSelectionView(
                storyViewModel: storyViewModel,
                onDismiss: { shouldCloseStoryOptions in
                    showActionSelection = false
                    if shouldCloseStoryOptions {
                        onDismiss()
                    }
                }
            )
        }
    }
}

struct StoryOptionCard: View {
    let storyText: String
    let index: Int
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Option \(index)")
                        .font(.headline)
                        .foregroundColor(isSelected ? AppColors.accentCyan : AppColors.textSecondary)
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppColors.accentCyan)
                    }
                }
                
                Text(storyText)
                    .font(.body)
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineSpacing(4)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? AppColors.accentCyan.opacity(0.2) : AppColors.darkBlueTertiary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? AppColors.accentCyan : AppColors.accentCyan.opacity(0.3),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
    }
}
