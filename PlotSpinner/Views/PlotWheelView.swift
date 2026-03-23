import SwiftUI

struct PlotWheelView: View {
    @StateObject private var wheelViewModel = WheelViewModel()
    @ObservedObject var storyViewModel: StoryViewModel
    @State private var showInputView = false
    @State private var showGenreSelection = false
    @State private var isEditingTitle = false
    @State private var editedTitle = ""
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    Text("Crazy Time")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textPrimary)
                        .padding(.top, 20)
                
                if let story = storyViewModel.currentStory {
                    VStack(spacing: 16) {
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "book.fill")
                                    .foregroundColor(AppColors.accentPurple)
                                    .font(.title3)
                                
                                Text("Story Title")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(AppColors.textSecondary)
                                
                                Spacer()
                            }
                            
                            if isEditingTitle {
                                HStack(spacing: 10) {
                                    CustomTextField(text: $editedTitle, placeholder: "Enter story title")
                                        .frame(maxWidth: .infinity)
                                    
                                    Button(action: {
                                        if !editedTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                                            storyViewModel.updateStoryTitle(editedTitle.trimmingCharacters(in: .whitespaces))
                                        }
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            isEditingTitle = false
                                        }
                                    }) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(AppColors.accentGreen)
                                            .font(.title2)
                                            .shadow(color: AppColors.accentGreen.opacity(0.3), radius: 4, x: 0, y: 2)
                                    }
                                    
                                    Button(action: {
                                        editedTitle = story.title
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            isEditingTitle = false
                                        }
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(AppColors.accentPink)
                                            .font(.title2)
                                            .shadow(color: AppColors.accentPink.opacity(0.3), radius: 4, x: 0, y: 2)
                                    }
                                }
                                .transition(.asymmetric(
                                    insertion: .opacity.combined(with: .scale(scale: 0.95)),
                                    removal: .opacity.combined(with: .scale(scale: 0.95))
                                ))
                            } else {
                                HStack {
                                    Text(story.title)
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(AppColors.textPrimary)
                                        .lineLimit(2)
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        editedTitle = story.title
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            isEditingTitle = true
                                        }
                                    }) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "pencil")
                                                .font(.caption)
                                            Text("Edit")
                                                .font(.caption)
                                                .fontWeight(.medium)
                                        }
                                        .foregroundColor(AppColors.accentCyan)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(AppColors.accentCyan.opacity(0.15))
                                        .cornerRadius(8)
                                    }
                                }
                                .transition(.asymmetric(
                                    insertion: .opacity.combined(with: .scale(scale: 0.95)),
                                    removal: .opacity.combined(with: .scale(scale: 0.95))
                                ))
                            }
                        }
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isEditingTitle)
                        
                        Divider()
                            .background(AppColors.textTertiary.opacity(0.3))
                        
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "tag.fill")
                                    .foregroundColor(AppColors.accentOrange)
                                    .font(.title3)
                                
                                Text("Genres")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(AppColors.textSecondary)
                                
                                Spacer()
                                
                                Button(action: {
                                    showGenreSelection = true
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "pencil")
                                            .font(.caption)
                                        Text("Edit")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                    }
                                    .foregroundColor(AppColors.accentOrange)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(AppColors.accentOrange.opacity(0.15))
                                    .cornerRadius(8)
                                }
                            }
                            
                            if story.genres.isEmpty {
                                HStack {
                                    Text("No genres selected")
                                        .font(.subheadline)
                                        .foregroundColor(AppColors.textTertiary)
                                        .italic()
                                    Spacer()
                                }
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(story.genres) { genre in
                                            GenreChip(genre: genre)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppColors.darkBlueSecondary)
                            .shadow(color: AppColors.textPrimary.opacity(0.08), radius: 8, x: 0, y: 4)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        AppColors.accentPurple.opacity(0.3),
                                        AppColors.accentCyan.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .padding(.horizontal)
                } else {
                    Button(action: {
                        showGenreSelection = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "tag.fill")
                                .foregroundColor(AppColors.accentPurple)
                                .font(.title3)
                            
                            Text("Select Genres to Start")
                                .foregroundColor(AppColors.textPrimary)
                                .fontWeight(.medium)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(AppColors.accentPurple)
                                .font(.caption)
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(AppColors.darkBlueSecondary)
                                .shadow(color: AppColors.textPrimary.opacity(0.08), radius: 8, x: 0, y: 4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(AppColors.accentPurple.opacity(0.3), lineWidth: 1.5)
                        )
                    }
                    .padding(.horizontal)
                }
                
                CustomWheel(
                    categories: wheelViewModel.categories,
                    selectedCategory: $wheelViewModel.selectedCategory,
                    isSpinning: $wheelViewModel.isSpinning
                )
                .padding()
                
                if let category = wheelViewModel.selectedCategory {
                    VStack(spacing: 12) {
                        Text("Selected:")
                            .font(.headline)
                            .foregroundColor(AppColors.textSecondary)
                        
                        Text(category.rawValue)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.accentCyan)
                        
                        Text(category.description)
                            .font(.subheadline)
                            .foregroundColor(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppColors.darkBlueTertiary)
                    )
                    .padding(.horizontal)
                    
                    CustomButton(
                        title: "Enter Element",
                        action: {
                            showInputView = true
                        },
                        backgroundColor: AppColors.accentOrange
                    )
                    .padding(.horizontal)
                } else {
                    CustomButton(
                        title: "Spin the Wheel",
                        action: {
                            wheelViewModel.spin()
                        },
                        backgroundColor: AppColors.accentPurple,
                        isEnabled: !wheelViewModel.isSpinning
                    )
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                }
            }
        }
        .forceDarkAppearance()
        .sheet(isPresented: $showInputView) {
            if let category = wheelViewModel.selectedCategory {
                ElementInputView(
                    category: category,
                    storyViewModel: storyViewModel,
                    onDismiss: {
                        showInputView = false
                        wheelViewModel.reset()
                    }
                )
            }
        }
        .onChange(of: storyViewModel.currentElement) { newElement in
            if newElement == nil {
                wheelViewModel.reset()
            }
        }
        .onChange(of: storyViewModel.currentStory?.title) { newTitle in
            if !isEditingTitle, let newTitle = newTitle {
                editedTitle = newTitle
            }
        }
        .sheet(isPresented: $showGenreSelection) {
            GenreSelectionModal(
                storyViewModel: storyViewModel,
                onDismiss: {
                    showGenreSelection = false
                }
            )
        }
    }
}

struct GenreChip: View {
    let genre: Genre
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "tag.fill")
                .font(.system(size: 10))
                .foregroundColor(AppColors.accentPurple)
            
            Text(genre.name)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(AppColors.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            AppColors.accentPurple.opacity(0.25),
                            AppColors.accentCyan.opacity(0.15)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [
                            AppColors.accentPurple.opacity(0.6),
                            AppColors.accentCyan.opacity(0.4)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: AppColors.accentPurple.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

struct GenreSelectionModal: View {
    @ObservedObject var storyViewModel: StoryViewModel
    @State private var selectedGenres: Set<Genre> = []
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Text("Select Genres")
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
                    VStack(spacing: 16) {
                        Text("Choose one or more genres:")
                            .font(.headline)
                            .foregroundColor(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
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
                    }
                    .padding()
                }
                
                HStack(spacing: 12) {
                    SecondaryButton(title: "Cancel", action: onDismiss)
                    
                    CustomButton(
                        title: "Apply",
                        action: {
                            if !selectedGenres.isEmpty {
                                if storyViewModel.currentStory != nil {
                                    storyViewModel.updateGenres(Array(selectedGenres))
                                } else {
                                    storyViewModel.startNewStory(
                                        genres: Array(selectedGenres),
                                        title: "Untitled Story"
                                    )
                                }
                                onDismiss()
                            }
                        },
                        backgroundColor: selectedGenres.isEmpty ? AppColors.darkBlueTertiary : AppColors.accentPurple,
                        isEnabled: !selectedGenres.isEmpty
                    )
                }
                .padding()
                .background(AppColors.darkBlueSecondary)
            }
        }
        .forceDarkAppearance()
        .onAppear {
            if let story = storyViewModel.currentStory {
                selectedGenres = Set(story.genres)
            }
        }
    }
}

struct ElementInputView: View {
    let category: ElementCategory
    @ObservedObject var storyViewModel: StoryViewModel
    let onDismiss: () -> Void
    
    @State private var userInput: String = ""
    @State private var showStoryOptions = false
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Enter \(category.rawValue)")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.textPrimary)
                
                Text(category.description)
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                CustomTextField(text: $userInput, placeholder: "Enter your \(category.rawValue.lowercased())...")
                    .padding(.horizontal)
                
                CustomButton(
                    title: "Continue",
                    action: {
                        let element = StoryElement(
                            category: category,
                            userInput: userInput
                        )
                        storyViewModel.addElement(element)
                        showStoryOptions = true
                        Task {
                            await storyViewModel.generateStoryOptions()
                        }
                    },
                    backgroundColor: AppColors.accentCyan,
                    isEnabled: !userInput.trimmingCharacters(in: .whitespaces).isEmpty && !storyViewModel.isLoading
                )
                .padding(.horizontal)
                
                SecondaryButton(title: "Cancel", action: onDismiss)
                    .padding(.horizontal)
            }
            .padding()
            .padding(.bottom, 40)
        }
        .forceDarkAppearance()
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 0)
        }
        .fullScreenCover(isPresented: $showStoryOptions) {
            StoryOptionsView(
                storyViewModel: storyViewModel,
                onDismiss: {
                    showStoryOptions = false
                    onDismiss()
                }
            )
        }
    }
}
