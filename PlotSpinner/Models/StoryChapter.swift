import Foundation

struct StoryChapter: Identifiable, Codable {
    let id: UUID
    var text: String
    let elementsUsed: [UUID]
    let timestamp: Date
    var isEdited: Bool
    
    init(id: UUID = UUID(), text: String, elementsUsed: [UUID] = [], timestamp: Date = Date(), isEdited: Bool = false) {
        self.id = id
        self.text = text
        self.elementsUsed = elementsUsed
        self.timestamp = timestamp
        self.isEdited = isEdited
    }
}
