import Foundation
import SwiftUI
import Combine

class StoryViewModel: ObservableObject {
    @Published var currentStory: Story?
    @Published var currentElement: StoryElement?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var storyOptions: [String] = []
    @Published var selectedStoryOption: String? = nil
    @Published var shouldNavigateToTab: Int? = nil
    
    private let deepSeekService = DeepSeekService.shared
    private let storageService = StorageService.shared
    
    func startNewStory(genres: [Genre], title: String = "Untitled Story") {
        currentStory = Story(
            title: title,
            genres: genres,
            chapters: [],
            elements: []
        )
        saveCurrentStory()
        AchievementViewModel.shared.trackStoryCreated(genres: genres)
    }
    
    func addElement(_ element: StoryElement) {
        guard var story = currentStory else { return }
        story.elements.append(element)
        currentElement = element
        currentStory = story
        AchievementViewModel.shared.trackElementAdded(category: element.category)
    }
    
    func updateElementInterpretations(_ interpretations: [String]) {
        guard var element = currentElement, var story = currentStory else { return }
        element.interpretations = interpretations
        
        if let index = story.elements.firstIndex(where: { $0.id == element.id }) {
            story.elements[index] = element
        }
        
        currentElement = element
        currentStory = story
    }
    
    func selectInterpretation(_ interpretation: String) {
        guard var element = currentElement, var story = currentStory else { return }
        element.selectedInterpretation = interpretation
        
        if let index = story.elements.firstIndex(where: { $0.id == element.id }) {
            story.elements[index] = element
        }
        
        currentElement = element
        currentStory = story
    }
    
    func generateInterpretationsForCurrentElement() async {
        guard let story = currentStory,
              let element = currentElement else {
            await MainActor.run {
                errorMessage = "No element or story available"
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let interpretations = try await deepSeekService.generateInterpretations(
                element: element.category,
                userInput: element.userInput,
                genres: story.genres
            )
            
            await MainActor.run {
                updateElementInterpretations(interpretations)
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = "Failed to generate interpretations: \(error.localizedDescription)"
            }
        }
    }
    
    func generateStoryOptions() async {
        guard let story = currentStory,
              let element = currentElement else {
            await MainActor.run {
                errorMessage = "No element or story available"
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
            storyOptions = []
            selectedStoryOption = nil
        }
        
        do {
            let currentText = story.fullText
            let options = try await deepSeekService.generateStoryOptions(
                element: element.category,
                userInput: element.userInput,
                genres: story.genres,
                currentStory: currentText
            )
            
            await MainActor.run {
                storyOptions = options
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = "Failed to generate story options: \(error.localizedDescription)"
            }
        }
    }
    
    func selectAndSaveStoryOption(_ storyText: String) {
        guard var story = currentStory,
              let element = currentElement else {
            errorMessage = "No story or element available"
            return
        }
        
        selectedStoryOption = storyText
        
        if var updatedElement = currentElement {
            updatedElement.selectedInterpretation = storyText
            currentElement = updatedElement
            
            if let index = story.elements.firstIndex(where: { $0.id == element.id }) {
                story.elements[index] = updatedElement
            }
        }
        
        let newChapter = StoryChapter(
            text: storyText,
            elementsUsed: [element.id]
        )
        story.chapters.append(newChapter)
        story.updatedAt = Date()
        currentStory = story
        saveCurrentStory()
        storageService.saveStory(story)
        
        AchievementViewModel.shared.trackChapterCreated()
    }
    
    func autoGenerateStory() async {
        guard let story = currentStory,
              let element = currentElement else {
            await MainActor.run {
                errorMessage = "No element or story available"
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let interpretations = try await deepSeekService.generateInterpretations(
                element: element.category,
                userInput: element.userInput,
                genres: story.genres
            )
            
            await MainActor.run {
                updateElementInterpretations(interpretations)
            }
            
            guard let firstInterpretation = interpretations.first else {
                await MainActor.run {
                    isLoading = false
                    errorMessage = "No interpretations generated"
                }
                return
            }
            
            await MainActor.run {
                selectInterpretation(firstInterpretation)
            }
            
            let updatedElement = await MainActor.run { currentElement }
            let updatedStory = await MainActor.run { currentStory }
            
            guard let element = updatedElement,
                  let story = updatedStory,
                  element.selectedInterpretation != nil else {
                await MainActor.run {
                    isLoading = false
                    errorMessage = "Failed to select interpretation"
                }
                return
            }
            
            let currentText = story.fullText
            let continuation = try await deepSeekService.generateStoryContinuation(
                currentStory: currentText.isEmpty ? "Begin a new story." : currentText,
                selectedElement: element,
                genres: story.genres
            )
            
            await MainActor.run {
                var finalStory = currentStory!
                let newChapter = StoryChapter(
                    text: continuation,
                    elementsUsed: [element.id]
                )
                finalStory.chapters.append(newChapter)
                finalStory.updatedAt = Date()
                currentStory = finalStory
                isLoading = false
                saveCurrentStory()
                storageService.saveStory(finalStory)
                AchievementViewModel.shared.trackChapterCreated()
            }
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = "Failed to generate story: \(error.localizedDescription)"
            }
        }
    }
    
    func generateStoryContinuation() async {
        guard let story = currentStory,
              let element = currentElement,
              let _ = element.selectedInterpretation else {
            await MainActor.run {
                errorMessage = "Please select a story first"
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let currentText = story.fullText
            let continuation = try await deepSeekService.generateStoryContinuation(
                currentStory: currentText.isEmpty ? "Begin a new story." : currentText,
                selectedElement: element,
                genres: story.genres
            )
            
            await MainActor.run {
                var updatedStory = story
                let newChapter = StoryChapter(
                    text: continuation,
                    elementsUsed: [element.id]
                )
                updatedStory.chapters.append(newChapter)
                updatedStory.updatedAt = Date()
                currentStory = updatedStory
                isLoading = false
                saveCurrentStory()
                storageService.saveStory(updatedStory)
                AchievementViewModel.shared.trackChapterCreated()
            }
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = "Failed to generate story: \(error.localizedDescription)"
            }
        }
    }
    
    func finishChapter() {
        guard let story = currentStory else { return }
        storageService.saveStory(story)
        saveCurrentStory()
        currentElement = nil
        storyOptions = []
        selectedStoryOption = nil
        if !story.chapters.isEmpty {
            AchievementViewModel.shared.trackStoryCompleted(storyId: story.id)
        }
    }
    
    func updateChapter(_ chapterId: UUID, newText: String) {
        guard var story = currentStory else { return }
        
        if let index = story.chapters.firstIndex(where: { $0.id == chapterId }) {
            let wasAlreadyEdited = story.chapters[index].isEdited
            story.chapters[index].text = newText
            story.chapters[index].isEdited = true
            story.updatedAt = Date()
            currentStory = story
            saveCurrentStory()
            storageService.saveStory(story)
            if !wasAlreadyEdited {
                AchievementViewModel.shared.trackChapterEdited()
            }
        }
    }
    
    private func saveCurrentStory() {
        if let story = currentStory {
            storageService.saveCurrentStory(story)
        }
    }
    
    func loadSavedStory() {
        if let story = storageService.loadCurrentStory() {
            currentStory = story
        }
    }
    
    func updateGenres(_ genres: [Genre]) {
        guard var story = currentStory else { return }
        story.genres = genres
        currentStory = story
        saveCurrentStory()
        AchievementViewModel.shared.trackGenresUsed(genres)
    }
    
    func updateStoryTitle(_ newTitle: String) {
        guard var story = currentStory else { return }
        story.title = newTitle
        story.updatedAt = Date()
        currentStory = story
        saveCurrentStory()
        storageService.saveStory(story)
    }
    
    func deleteStory(_ story: Story) {
        storageService.deleteStory(story)
        
        if currentStory?.id == story.id {
            currentStory = nil
            currentElement = nil
            storyOptions = []
            selectedStoryOption = nil
            saveCurrentStory()
        }
    }
}
