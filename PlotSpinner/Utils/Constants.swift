import Foundation

struct AppConstants {
    static let deepSeekAPIKey = "sk-eaf30cb9c2294cd0b4aebc54e5b3695f"
    static let deepSeekAPIURL = "https://api.deepseek.com/v1/chat/completions"
    static let deepSeekModel = "deepseek-chat"
    
    static let minStoryLength = 300
    static let maxStoryLength = 500
    
    static let wheelSpinDuration: Double = 3.0
    static let wheelMinRotations: Double = 5.0
    
    static let storiesStorageKey = "saved_stories"
    static let currentStoryKey = "current_story"
    static let hasCompletedOnboardingKey = "has_completed_onboarding"
}
