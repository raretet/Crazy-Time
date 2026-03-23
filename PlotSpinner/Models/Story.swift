import Foundation

struct Story: Identifiable, Codable {
    let id: UUID
    var title: String
    var genres: [Genre]
    var chapters: [StoryChapter]
    var elements: [StoryElement]
    let createdAt: Date
    var updatedAt: Date
    
    init(id: UUID = UUID(), title: String, genres: [Genre], chapters: [StoryChapter] = [], elements: [StoryElement] = [], createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.genres = genres
        self.chapters = chapters
        self.elements = elements
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    var fullText: String {
        chapters.map { $0.text }.joined(separator: "\n\n")
    }
}
