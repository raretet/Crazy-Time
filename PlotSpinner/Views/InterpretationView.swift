import SwiftUI

struct InterpretationView: View {
    @ObservedObject var storyViewModel: StoryViewModel
    let onDismiss: () -> Void
    
    @State private var customInterpretation: String = ""
    @State private var selectedIndex: Int? = nil
    @State private var showCustomInput = false
    
    @State private var storyGenerationStarted = false
    
    private func checkGenerationComplete() {
        if storyGenerationStarted && !storyViewModel.isLoading && storyViewModel.errorMessage == nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                onDismiss()
            }
        }
    }
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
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
                                
                                Text("Generating interpretations...")
                                    .font(.headline)
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(40)
                        } else {
                            if element.interpretations.isEmpty {
                                VStack(spacing: 16) {
                                    if storyViewModel.isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentPurple))
                                            .scaleEffect(1.5)
                                        
                                        Text("Generating 3 ideas...")
                                            .font(.headline)
                                            .foregroundColor(AppColors.textSecondary)
                                    } else {
                                        Text("No interpretations yet")
                                            .font(.headline)
                                            .foregroundColor(AppColors.textSecondary)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(40)
                            } else {
                                VStack(spacing: 16) {
                                    Text("Choose an interpretation:")
                                        .font(.headline)
                                        .foregroundColor(AppColors.textSecondary)
                                    
                                    ForEach(Array(element.interpretations.enumerated()), id: \.offset) { index, interpretation in
                                        InterpretationCard(
                                            interpretation: interpretation,
                                            index: index + 1,
                                            isSelected: selectedIndex == index,
                                            onSelect: {
                                                selectedIndex = index
                                                storyViewModel.selectInterpretation(interpretation)
                                            }
                                        )
                                    }
                                    
                                    Button(action: {
                                        showCustomInput = true
                                    }) {
                                        HStack {
                                            Image(systemName: "pencil")
                                            Text("Write Custom Interpretation")
                                        }
                                        .font(.headline)
                                        .foregroundColor(AppColors.accentOrange)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(AppColors.darkBlueTertiary)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(AppColors.accentOrange.opacity(0.5), lineWidth: 1)
                                        )
                                    }
                                    
                                    if selectedIndex != nil || !customInterpretation.isEmpty {
                                        if storyViewModel.isLoading {
                                            HStack(spacing: 12) {
                                                ProgressView()
                                                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentGreen))
                                                
                                                Text("Generating story...")
                                                    .font(.headline)
                                                    .foregroundColor(AppColors.textSecondary)
                                            }
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                        } else {
                                            CustomButton(
                                                title: "Save and Generate Story",
                                                action: {
                                                    if !customInterpretation.isEmpty {
                                                        storyViewModel.selectInterpretation(customInterpretation)
                                                    }
                                                    storyGenerationStarted = true
                                                    Task {
                                                        await storyViewModel.generateStoryContinuation()
                                                    }
                                                },
                                                backgroundColor: AppColors.accentGreen,
                                                isEnabled: !storyViewModel.isLoading
                                            )
                                        }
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
            }
        }
        .forceDarkAppearance()
        .onChange(of: storyViewModel.isLoading) { isLoading in
            if !isLoading {
                checkGenerationComplete()
            }
        }
        .sheet(isPresented: $showCustomInput) {
            CustomInterpretationView(
                text: $customInterpretation,
                onSave: {
                    selectedIndex = nil
                    showCustomInput = false
                }
            )
        }
    }
    
    private func generateInterpretations() async {
        guard let element = storyViewModel.currentElement,
              let story = storyViewModel.currentStory else { return }
        
        do {
            let interpretations = try await DeepSeekService.shared.generateInterpretations(
                element: element.category,
                userInput: element.userInput,
                genres: story.genres
            )
            
            await MainActor.run {
                storyViewModel.updateElementInterpretations(interpretations)
            }
        } catch {
            await MainActor.run {
                storyViewModel.errorMessage = "Failed to generate interpretations: \(error.localizedDescription)"
            }
        }
    }
}

struct InterpretationCard: View {
    let interpretation: String
    let index: Int
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .top, spacing: 12) {
                Text("\(index).")
                    .font(.headline)
                    .foregroundColor(isSelected ? AppColors.accentCyan : AppColors.textSecondary)
                    .frame(width: 30)
                
                Text(interpretation)
                    .font(.body)
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppColors.accentCyan)
                }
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

// Custom interpretation input view
struct CustomInterpretationView: View {
    @Binding var text: String
    let onSave: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Write Custom Interpretation")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.textPrimary)
                
                CustomTextField(text: $text, placeholder: "Enter your interpretation...", isMultiline: true)
                    .padding(.horizontal)
                
                HStack(spacing: 16) {
                    SecondaryButton(title: "Cancel") {
                        dismiss()
                    }
                    
                    CustomButton(
                        title: "Save",
                        action: {
                            onSave()
                            dismiss()
                        },
                        backgroundColor: AppColors.accentOrange,
                        isEnabled: !text.trimmingCharacters(in: .whitespaces).isEmpty
                    )
                }
                .padding(.horizontal)
            }
            .padding()
        }
        .forceDarkAppearance()
    }
}
