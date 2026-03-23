import SwiftUI

struct StoryGenerationView: View {
    @ObservedObject var storyViewModel: StoryViewModel
    @State private var showEditor = false
    @State private var editingChapterId: UUID?
    @State private var showPlotPanel = false
    @State private var allStories: [Story] = []
    @State private var selectedStoryId: UUID?
    @State private var isEditingTitle = false
    @State private var editedTitle = ""
    
    private var selectedStory: Story? {
        if let id = selectedStoryId {
            return allStories.first { $0.id == id }
        }
        return storyViewModel.currentStory
    }
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    Text("My Stories")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textPrimary)
                    
                    if !allStories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(allStories) { story in
                                    StorySelectionCard(
                                        story: story,
                                        isSelected: selectedStoryId == story.id || (selectedStoryId == nil && story.id == storyViewModel.currentStory?.id),
                                        onSelect: {
                                            selectedStoryId = story.id
                                            let allStories = StorageService.shared.loadAllStories()
                                            if let freshStory = allStories.first(where: { $0.id == story.id }) {
                                                storyViewModel.currentStory = freshStory
                                            } else {
                                                storyViewModel.currentStory = story
                                            }
                                            loadAllStories()
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    } else {
                        Text("No stories yet")
                            .font(.subheadline)
                            .foregroundColor(AppColors.textSecondary)
                            .padding()
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(AppColors.darkBlueSecondary)
                
                if let story = selectedStory {
                    VStack(spacing: 8) {
                        HStack(spacing: 12) {
                            if isEditingTitle {
                                CustomTextField(text: $editedTitle, placeholder: "Story title")
                                    .frame(maxWidth: .infinity)
                                
                                Button(action: {
                                    if !editedTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                                        storyViewModel.updateStoryTitle(editedTitle.trimmingCharacters(in: .whitespaces))
                                    }
                                    isEditingTitle = false
                                }) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AppColors.accentGreen)
                                        .font(.title3)
                                }
                                
                                Button(action: {
                                    editedTitle = story.title
                                    isEditingTitle = false
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(AppColors.accentPink)
                                        .font(.title3)
                                }
                            } else {
                                Text(story.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Spacer()
                                
                                Button(action: {
                                    editedTitle = story.title
                                    isEditingTitle = true
                                }) {
                                    Image(systemName: "pencil")
                                        .foregroundColor(AppColors.accentCyan)
                                        .font(.body)
                                }
                            }
                        }
                        
                        Text(story.genres.map { $0.name }.joined(separator: ", "))
                            .font(.subheadline)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.darkBlueSecondary)
                }
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if let story = selectedStory {
                            if story.chapters.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "book.closed")
                                        .font(.system(size: 60))
                                        .foregroundColor(AppColors.textSecondary)
                                    
                                    Text("This story has no chapters yet")
                                        .font(.headline)
                                        .foregroundColor(AppColors.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(40)
                            } else {
                                ForEach(story.chapters) { chapter in
                                    ChapterCard(
                                        chapter: chapter,
                                        onEdit: {
                                            let storyIdToEdit = story.id
                                            let chapterIdToEdit = chapter.id
                                            
                                            if selectedStoryId == nil {
                                                selectedStoryId = storyIdToEdit
                                            }
                                            
                                            let allStories = StorageService.shared.loadAllStories()
                                            if let freshStory = allStories.first(where: { $0.id == storyIdToEdit }) {
                                                storyViewModel.currentStory = freshStory
                                            } else if let localStory = self.allStories.first(where: { $0.id == storyIdToEdit }) {
                                                storyViewModel.currentStory = localStory
                                            }
                                            
                                            loadAllStories()
                                            
                                            editingChapterId = chapterIdToEdit
                                            showEditor = true
                                        }
                                    )
                                }
                                
                                if storyViewModel.isLoading && story.id == storyViewModel.currentStory?.id {
                                    HStack(spacing: 12) {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentPurple))
                                        
                                        Text("Generating story...")
                                            .font(.headline)
                                            .foregroundColor(AppColors.textSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                }
                            }
                            
                            if let error = storyViewModel.errorMessage, story.id == storyViewModel.currentStory?.id {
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
                        } else {
                            VStack(spacing: 16) {
                                Image(systemName: "book.closed")
                                    .font(.system(size: 60))
                                    .foregroundColor(AppColors.textSecondary)
                                
                                Text("Select a story to view")
                                    .font(.headline)
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(40)
                        }
                    }
                    .padding()
                }
                
                if let story = selectedStory, !story.chapters.isEmpty {
                    HStack(spacing: 12) {
                        SecondaryButton(title: "Plot Panel") {
                            showPlotPanel = true
                        }
                    }
                    .padding()
                    .background(AppColors.darkBlueSecondary)
                }
            }
        }
        .forceDarkAppearance()
        .onAppear {
            loadAllStories()
        }
        .onChange(of: storyViewModel.currentStory?.id) { newId in
            if let newId = newId {
                selectedStoryId = newId
                loadAllStories()
            }
        }
        .onChange(of: storyViewModel.currentStory?.chapters.count) { _ in
            loadAllStories()
        }
        .onChange(of: storyViewModel.currentStory?.updatedAt) { _ in
            loadAllStories()
        }
        .onChange(of: storyViewModel.shouldNavigateToTab) { targetTab in
            if targetTab == 1 {
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    loadAllStories()
                }
            }
        }
        .onChange(of: selectedStory?.title) { newTitle in
            if !isEditingTitle, let newTitle = newTitle {
                editedTitle = newTitle
            }
            loadAllStories()
        }
        .sheet(isPresented: $showEditor) {
            if let chapterId = editingChapterId, let story = selectedStory {
                StoryEditorView(
                    chapterId: chapterId,
                    storyId: story.id,
                    storyViewModel: storyViewModel,
                    onDismiss: {
                        showEditor = false
                        editingChapterId = nil
                        loadAllStories()
                    }
                )
            }
        }
        .sheet(isPresented: $showPlotPanel) {
            if let story = selectedStory {
                PlotPanelView(story: story, storyViewModel: storyViewModel)
            }
        }
        .onChange(of: showPlotPanel) { isPresented in
            if !isPresented {
                loadAllStories()
                if let selectedId = selectedStoryId,
                   !allStories.contains(where: { $0.id == selectedId }) {
                    selectedStoryId = nil
                    if let currentStory = storyViewModel.currentStory {
                        selectedStoryId = currentStory.id
                    }
                }
            }
        }
    }
    
    private func loadAllStories() {
        allStories = StorageService.shared.loadAllStories()
        if let selectedId = selectedStoryId,
           !allStories.contains(where: { $0.id == selectedId }) {
            selectedStoryId = nil
        }
        if selectedStoryId == nil, let currentStory = storyViewModel.currentStory {
            selectedStoryId = currentStory.id
        }
        if let currentStory = storyViewModel.currentStory,
           !allStories.contains(where: { $0.id == currentStory.id }) {
            allStories.append(currentStory)
        }
    }
}

struct StorySelectionCard: View {
    let story: Story
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 4) {
                Text(story.title)
                    .font(.headline)
                    .foregroundColor(isSelected ? AppColors.accentCyan : AppColors.textPrimary)
                    .lineLimit(1)
                
                Text(story.genres.map { $0.name }.joined(separator: ", "))
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(1)
                
                Text("\(story.chapters.count) chapter\(story.chapters.count == 1 ? "" : "s")")
                    .font(.caption2)
                    .foregroundColor(AppColors.textTertiary)
            }
            .padding(12)
            .frame(minWidth: 120)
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

struct ChapterCard: View {
    let chapter: StoryChapter
    let onEdit: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Chapter")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Spacer()
                
                if chapter.isEdited {
                    Text("Edited")
                        .font(.caption)
                        .foregroundColor(AppColors.accentOrange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(AppColors.accentOrange.opacity(0.2))
                        )
                }
                
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(AppColors.accentCyan)
                }
            }
            
            Text(chapter.text)
                .font(.body)
                .foregroundColor(AppColors.textPrimary)
                .lineSpacing(4)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.darkBlueTertiary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(AppColors.accentCyan.opacity(0.3), lineWidth: 1)
        )
    }
}
