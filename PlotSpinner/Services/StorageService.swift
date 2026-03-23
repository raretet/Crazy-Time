import Foundation

class StorageService {
    static let shared = StorageService()
    
    private let userDefaults = UserDefaults.standard
    
    private init() {}
    
    func saveStory(_ story: Story) {
        if (try? JSONEncoder().encode(story)) != nil {
            var stories = loadAllStories()
            
            if let index = stories.firstIndex(where: { $0.id == story.id }) {
                stories[index] = story
            } else {
                stories.append(story)
            }
            
            if let storiesData = try? JSONEncoder().encode(stories) {
                userDefaults.set(storiesData, forKey: AppConstants.storiesStorageKey)
            }
        }
    }
    
    func loadAllStories() -> [Story] {
        guard let data = userDefaults.data(forKey: AppConstants.storiesStorageKey),
              let stories = try? JSONDecoder().decode([Story].self, from: data) else {
            return []
        }
        return stories
    }
    
    func deleteStory(_ story: Story) {
        var stories = loadAllStories()
        stories.removeAll { $0.id == story.id }
        
        if let storiesData = try? JSONEncoder().encode(stories) {
            userDefaults.set(storiesData, forKey: AppConstants.storiesStorageKey)
        }
    }
    
    func saveCurrentStory(_ story: Story?) {
        if let story = story, let encoded = try? JSONEncoder().encode(story) {
            userDefaults.set(encoded, forKey: AppConstants.currentStoryKey)
        } else {
            userDefaults.removeObject(forKey: AppConstants.currentStoryKey)
        }
    }
    
    func loadCurrentStory() -> Story? {
        guard let data = userDefaults.data(forKey: AppConstants.currentStoryKey),
              let story = try? JSONDecoder().decode(Story.self, from: data) else {
            return nil
        }
        return story
    }
    
    func hasCompletedOnboarding() -> Bool {
        return userDefaults.bool(forKey: AppConstants.hasCompletedOnboardingKey)
    }
    
    func completeOnboarding() {
        userDefaults.set(true, forKey: AppConstants.hasCompletedOnboardingKey)
    }
}
