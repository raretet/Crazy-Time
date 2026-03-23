import Foundation
import SwiftUI
import Combine

class AchievementViewModel: ObservableObject {
    static let shared = AchievementViewModel()
    
    @Published var achievements: [Achievement] = []
    @Published var recentlyUnlocked: [Achievement] = []
    
    private let storageService = StorageService.shared
    private let achievementStorageKey = "user_achievements"
    
    private var stats: AchievementStats {
        didSet {
            checkAchievements()
        }
    }
    
    private init() {
        self.stats = AchievementStats.load()
        
        loadAchievements()
        
        checkAchievements()
    }
    
    private func loadAchievements() {
        if let data = UserDefaults.standard.data(forKey: achievementStorageKey),
           let savedAchievements = try? JSONDecoder().decode([Achievement].self, from: data) {
            let definitions = AchievementDefinitions.allAchievements
            var mergedAchievements: [Achievement] = []
            
            for definition in definitions {
                if let savedAchievement = savedAchievements.first(where: { $0.id == definition.id }) {
                    var _ = savedAchievement
                    mergedAchievements.append(
                        Achievement(
                            id: definition.id,
                            title: definition.title,
                            description: definition.description,
                            iconName: definition.iconName,
                            category: definition.category,
                            isUnlocked: savedAchievement.isUnlocked,
                            unlockedAt: savedAchievement.unlockedAt
                        )
                    )
                } else {
                    mergedAchievements.append(definition)
                }
            }
            
            achievements = mergedAchievements
            saveAchievements()
        } else {
            achievements = AchievementDefinitions.allAchievements
            saveAchievements()
        }
    }
    
    private func saveAchievements() {
        if let encoded = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: achievementStorageKey)
        }
    }
    
    private func checkAchievements() {
        var newlyUnlocked: [Achievement] = []
        
        for index in achievements.indices {
            let achievement = achievements[index]
            
            if achievement.isUnlocked {
                continue
            }
            
            var shouldUnlock = false
            
            switch achievement.id {
            case "first_story":
                shouldUnlock = stats.storiesCreated >= 1
            case "writer":
                shouldUnlock = stats.storiesCreated >= 5
            case "story_master":
                shouldUnlock = stats.storiesCreated >= 10
            case "first_chapter":
                shouldUnlock = stats.chaptersCreated >= 1
            case "plot_development":
                shouldUnlock = stats.chaptersCreated >= 5
            case "epic_saga":
                shouldUnlock = stats.chaptersCreated >= 10
            case "first_element":
                shouldUnlock = stats.elementsAdded >= 1
            case "element_collector":
                shouldUnlock = stats.elementsAdded >= 10
            case "genre_diversity":
                shouldUnlock = stats.uniqueGenresUsed >= 3
            case "genre_master":
                shouldUnlock = stats.uniqueGenresUsed >= 5
            case "editor":
                shouldUnlock = stats.chaptersEdited >= 1
            case "perfectionist":
                shouldUnlock = stats.chaptersEdited >= 5
            case "completion":
                shouldUnlock = stats.storiesCompleted >= 1
            case "prolific_author":
                shouldUnlock = stats.storiesCompleted >= 3
            case "experimenter":
                shouldUnlock = stats.uniqueElementCategoriesUsed >= ElementCategory.allCases.count
            default:
                break
            }
            
            if shouldUnlock {
                achievements[index].isUnlocked = true
                achievements[index].unlockedAt = Date()
                newlyUnlocked.append(achievements[index])
            }
        }
        
        if !newlyUnlocked.isEmpty {
            recentlyUnlocked.append(contentsOf: newlyUnlocked)
            saveAchievements()
            stats.save()
        }
    }
    
    func trackStoryCreated(genres: [Genre]) {
        stats.storiesCreated += 1
        
        let genreIds = Set(genres.map { $0.id })
        stats.uniqueGenreIds.formUnion(genreIds)
        stats.uniqueGenresUsed = stats.uniqueGenreIds.count
        
        stats.save()
    }
    
    func trackGenresUsed(_ genres: [Genre]) {
        let genreIds = Set(genres.map { $0.id })
        stats.uniqueGenreIds.formUnion(genreIds)
        stats.uniqueGenresUsed = stats.uniqueGenreIds.count
        stats.save()
    }
    
    func trackChapterCreated() {
        stats.chaptersCreated += 1
        stats.save()
    }
    
    func trackElementAdded(category: ElementCategory) {
        stats.elementsAdded += 1
        
        stats.uniqueElementCategoryIds.insert(category.rawValue)
        stats.uniqueElementCategoriesUsed = stats.uniqueElementCategoryIds.count
        
        stats.save()
    }
    
    func trackChapterEdited() {
        stats.chaptersEdited += 1
        stats.save()
    }
    
    func trackStoryCompleted(storyId: UUID) {
        if !stats.completedStoryIds.contains(storyId) {
            stats.completedStoryIds.insert(storyId)
            stats.storiesCompleted += 1
            stats.save()
        }
    }
    
    func clearRecentlyUnlocked() {
        recentlyUnlocked.removeAll()
    }
    
    func achievementsByCategory(_ category: AchievementCategory) -> [Achievement] {
        achievements.filter { $0.category == category }
    }
    
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var totalCount: Int {
        achievements.count
    }
}

private struct AchievementStats: Codable {
    var storiesCreated: Int = 0
    var chaptersCreated: Int = 0
    var elementsAdded: Int = 0
    var chaptersEdited: Int = 0
    var storiesCompleted: Int = 0
    var completedStoryIds: Set<UUID> = []
    var uniqueGenreIds: Set<UUID> = []
    var uniqueGenresUsed: Int = 0
    var uniqueElementCategoryIds: Set<String> = []
    var uniqueElementCategoriesUsed: Int = 0
    
    private static let storageKey = "achievement_stats"
    
    static func load() -> AchievementStats {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let stats = try? JSONDecoder().decode(AchievementStats.self, from: data) {
            return stats
        }
        return AchievementStats()
    }
    
    func save() {
        if let encoded = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }
}
