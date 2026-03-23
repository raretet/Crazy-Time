import Foundation

struct Genre: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let description: String
    
    init(id: UUID = UUID(), name: String, description: String) {
        self.id = id
        self.name = name
        self.description = description
    }
    
    static let availableGenres: [Genre] = [
        Genre(name: "Cyberpunk", description: "High-tech, low-life dystopian futures"),
        Genre(name: "Fantasy", description: "Magic, mythical creatures, and enchanted worlds"),
        Genre(name: "Detective", description: "Mysteries, investigations, and crime solving"),
        Genre(name: "Romance", description: "Love stories and emotional connections"),
        Genre(name: "Post-Apocalypse", description: "Survival in a devastated world"),
        Genre(name: "Fairy Tale", description: "Magical stories with moral lessons"),
        Genre(name: "Sci-Fi", description: "Science fiction and futuristic technology"),
        Genre(name: "Horror", description: "Fear, suspense, and supernatural elements"),
        Genre(name: "Adventure", description: "Journeys, quests, and exciting escapades"),
        Genre(name: "Historical", description: "Stories set in the past")
    ]
}
