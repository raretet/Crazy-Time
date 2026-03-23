import SwiftUI

struct StoryEditorView: View {
    let chapterId: UUID
    let storyId: UUID?
    @ObservedObject var storyViewModel: StoryViewModel
    let onDismiss: () -> Void
    
    @State private var editedText: String
    @State private var originalText: String = ""
    @State private var isLoading: Bool = true
    @State private var loadedChapter: StoryChapter?
    
    private var chapter: StoryChapter? {
       
        if let currentStory = storyViewModel.currentStory,
           currentStory.id == storyId || storyId == nil {
            if let chapter = currentStory.chapters.first(where: { $0.id == chapterId }) {
                return chapter
            }
        }
        
        if let storyId = storyId {
            let allStories = StorageService.shared.loadAllStories()
            if let story = allStories.first(where: { $0.id == storyId }) {
               
                if storyViewModel.currentStory?.id != storyId {
                    storyViewModel.currentStory = story
                }
                return story.chapters.first(where: { $0.id == chapterId })
            }
        }
        
        if storyId == nil {
            if let currentStory = storyViewModel.currentStory {
                return currentStory.chapters.first(where: { $0.id == chapterId })
            }
            
            let allStories = StorageService.shared.loadAllStories()
            for story in allStories {
                if let chapter = story.chapters.first(where: { $0.id == chapterId }) {
                    
                    storyViewModel.currentStory = story
                    return chapter
                }
            }
        }
        return nil
    }
    
    private var canSave: Bool {
        return editedText != originalText && !editedText.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    init(chapterId: UUID, storyId: UUID? = nil, storyViewModel: StoryViewModel, onDismiss: @escaping () -> Void) {
        self.chapterId = chapterId
        self.storyId = storyId
        self.storyViewModel = storyViewModel
        self.onDismiss = onDismiss
        _editedText = State(initialValue: "")
    }
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            if isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentCyan))
                    Text("Loading chapter...")
                        .font(.headline)
                        .foregroundColor(AppColors.textSecondary)
                }
            } else if (loadedChapter ?? chapter) != nil {
                VStack(spacing: 24) {
                    HStack {
                        Text("Edit Chapter")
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
                    .padding(.horizontal)
                    .padding(.top)
                    
                    CustomTextField(text: $editedText, placeholder: "Edit chapter text...", isMultiline: true)
                        .padding(.horizontal)
                    
                    Spacer()
                    
                    HStack(spacing: 16) {
                        SecondaryButton(title: "Cancel") {
                            onDismiss()
                        }
                        
                        CustomButton(
                            title: "Save Changes",
                            action: {
                                if let storyId = storyId,
                                   storyViewModel.currentStory?.id != storyId {
                                    let allStories = StorageService.shared.loadAllStories()
                                    if let story = allStories.first(where: { $0.id == storyId }) {
                                        storyViewModel.currentStory = story
                                    }
                                }
                                storyViewModel.updateChapter(chapterId, newText: editedText)
                                originalText = editedText
                                
                                if var updatedChapter = loadedChapter {
                                    updatedChapter.text = editedText
                                    updatedChapter.isEdited = true
                                    loadedChapter = updatedChapter
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    onDismiss()
                                }
                            },
                            backgroundColor: AppColors.accentCyan,
                            isEnabled: canSave
                        )
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            } else {
                VStack(spacing: 16) {
                    Text("Chapter not found")
                        .font(.headline)
                        .foregroundColor(AppColors.textPrimary)
                    
                    SecondaryButton(title: "Close") {
                        onDismiss()
                    }
                    .padding(.horizontal)
                }
            }
        }
        .forceDarkAppearance()
        .onAppear {
            loadChapterText()
        }
        .onChange(of: storyViewModel.currentStory?.id) { _ in
            if isLoading || loadedChapter == nil {
                loadChapterText()
            }
        }
        .onChange(of: loadedChapter?.text) { newText in
            if let newText = newText {
                if editedText == originalText || editedText.isEmpty {
                    editedText = newText
                    originalText = newText
                }
            }
        }
        .onChange(of: chapter?.text) { newText in
            if let newText = newText, loadedChapter == nil {
                if editedText == originalText || editedText.isEmpty {
                    editedText = newText
                    originalText = newText
                }
            }
        }
    }
    
    
    private func loadChapterText() {
        isLoading = true
        
        let allStories = StorageService.shared.loadAllStories()
        
        if let storyId = storyId {
            if let story = allStories.first(where: { $0.id == storyId }) {
                if storyViewModel.currentStory?.id != storyId {
                    storyViewModel.currentStory = story
                }
                
                if let foundChapter = story.chapters.first(where: { $0.id == chapterId }) {
                    loadedChapter = foundChapter
                    editedText = foundChapter.text
                    originalText = foundChapter.text
                    isLoading = false
                    return
                }
            }
        }
        
        if let currentStory = storyViewModel.currentStory,
           let foundChapter = currentStory.chapters.first(where: { $0.id == chapterId }) {
            loadedChapter = foundChapter
            editedText = foundChapter.text
            originalText = foundChapter.text
            isLoading = false
            return
        }
        
        for story in allStories {
            if let foundChapter = story.chapters.first(where: { $0.id == chapterId }) {
                storyViewModel.currentStory = story
                loadedChapter = foundChapter
                editedText = foundChapter.text
                originalText = foundChapter.text
                isLoading = false
                return
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let allStories = StorageService.shared.loadAllStories()
            
            if let storyId = self.storyId,
               let story = allStories.first(where: { $0.id == storyId }),
               let foundChapter = story.chapters.first(where: { $0.id == self.chapterId }) {
                self.storyViewModel.currentStory = story
                self.loadedChapter = foundChapter
                self.editedText = foundChapter.text
                self.originalText = foundChapter.text
                self.isLoading = false
                return
            }
            
            for story in allStories {
                if let foundChapter = story.chapters.first(where: { $0.id == self.chapterId }) {
                    self.storyViewModel.currentStory = story
                    self.loadedChapter = foundChapter
                    self.editedText = foundChapter.text
                    self.originalText = foundChapter.text
                    self.isLoading = false
                    return
                }
            }
            
            self.isLoading = false
        }
    }
}
