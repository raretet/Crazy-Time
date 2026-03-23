import Foundation

struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let category: AchievementCategory
    var isUnlocked: Bool
    var unlockedAt: Date?
    
    init(id: String, title: String, description: String, iconName: String, category: AchievementCategory, isUnlocked: Bool = false, unlockedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.iconName = iconName
        self.category = category
        self.isUnlocked = isUnlocked
        self.unlockedAt = unlockedAt
    }
}

enum AchievementCategory: String, Codable {
    case stories = "Stories"
    case chapters = "Chapters"
    case elements = "Elements"
    case genres = "Genres"
    case editing = "Editing"
    case completion = "Completion"
    case exploration = "Exploration"
}

struct AchievementDefinitions {
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "first_story",
            title: "First Story",
            description: "Create your first story",
            iconName: "book.fill",
            category: .stories
        ),
        Achievement(
            id: "writer",
            title: "Writer",
            description: "Create 5 stories",
            iconName: "book.closed.fill",
            category: .stories
        ),
        Achievement(
            id: "story_master",
            title: "Story Master",
            description: "Create 10 stories",
            iconName: "books.vertical.fill",
            category: .stories
        ),
        
        Achievement(
            id: "first_chapter",
            title: "First Chapter",
            description: "Create your first chapter",
            iconName: "doc.text.fill",
            category: .chapters
        ),
        Achievement(
            id: "plot_development",
            title: "Plot Development",
            description: "Create 5 chapters",
            iconName: "doc.on.doc.fill",
            category: .chapters
        ),
        Achievement(
            id: "epic_saga",
            title: "Epic Saga",
            description: "Create 10 chapters",
            iconName: "scroll.fill",
            category: .chapters
        ),
        
        Achievement(
            id: "first_element",
            title: "First Element",
            description: "Add your first plot element",
            iconName: "sparkles",
            category: .elements
        ),
        Achievement(
            id: "element_collector",
            title: "Element Collector",
            description: "Add 10 elements",
            iconName: "square.stack.3d.up.fill",
            category: .elements
        ),
        
        Achievement(
            id: "genre_diversity",
            title: "Genre Diversity",
            description: "Use 3 different genres",
            iconName: "paintpalette.fill",
            category: .genres
        ),
        Achievement(
            id: "genre_master",
            title: "Genre Master",
            description: "Use 5 different genres",
            iconName: "paintbrush.fill",
            category: .genres
        ),
        
        Achievement(
            id: "editor",
            title: "Editor",
            description: "Edit a chapter",
            iconName: "pencil",
            category: .editing
        ),
        Achievement(
            id: "perfectionist",
            title: "Perfectionist",
            description: "Edit 5 chapters",
            iconName: "pencil.and.outline",
            category: .editing
        ),
        
        Achievement(
            id: "completion",
            title: "Completion",
            description: "Complete a story",
            iconName: "checkmark.circle.fill",
            category: .completion
        ),
        Achievement(
            id: "prolific_author",
            title: "Prolific Author",
            description: "Complete 3 stories",
            iconName: "star.fill",
            category: .completion
        ),
        
        Achievement(
            id: "experimenter",
            title: "Experimenter",
            description: "Use all element categories",
            iconName: "flask.fill",
            category: .exploration
        )
    ]
}
