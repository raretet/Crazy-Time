import SwiftUI

struct GenreSelectionView: View {
    @StateObject private var storyViewModel = StoryViewModel()
    @State private var selectedGenres: Set<Genre> = []
    @State private var storyTitle: String = ""
    @State private var showStoryView = false
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Text("Select Genres")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textPrimary)
                        .padding(.top, 20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Story Title (Optional)")
                            .font(.headline)
                            .foregroundColor(AppColors.textSecondary)
                        
                        CustomTextField(text: $storyTitle, placeholder: "Enter story title...")
                    }
                    .padding(.horizontal)
                    
                    Text("Choose one or more genres:")
                        .font(.headline)
                        .foregroundColor(AppColors.textSecondary)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(Genre.availableGenres) { genre in
                            GenreCard(
                                genre: genre,
                                isSelected: selectedGenres.contains(genre)
                            ) {
                                if selectedGenres.contains(genre) {
                                    selectedGenres.remove(genre)
                                } else {
                                    selectedGenres.insert(genre)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    CustomButton(
                        title: "Start Story",
                        action: {
                            if !selectedGenres.isEmpty {
                                storyViewModel.startNewStory(
                                    genres: Array(selectedGenres),
                                    title: storyTitle.isEmpty ? "Untitled Story" : storyTitle
                                )
                                showStoryView = true
                            }
                        },
                        backgroundColor: selectedGenres.isEmpty ? AppColors.darkBlueTertiary : AppColors.accentPurple,
                        isEnabled: !selectedGenres.isEmpty
                    )
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
            }
        }
        .forceDarkAppearance()
        .fullScreenCover(isPresented: $showStoryView) {
            MainStoryView(viewModel: storyViewModel)
        }
    }
}

struct GenreCard: View {
    let genre: Genre
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Text(genre.name)
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
                
                Text(genre.description)
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? AppColors.accentPurple.opacity(0.3) : AppColors.darkBlueTertiary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? AppColors.accentPurple : AppColors.accentCyan.opacity(0.3),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
    }
}
