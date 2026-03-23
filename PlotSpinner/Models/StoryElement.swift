import Foundation

enum ElementCategory: String, Codable, CaseIterable {
    case location = "Location"
    case character = "Character"
    case object = "Object"
    case event = "Event"
    case quote = "Quote"
    case atmosphere = "Atmosphere"
    
    var description: String {
        switch self {
        case .location:
            return "Place of action"
        case .character:
            return "Key hero, ally, or antagonist"
        case .object:
            return "Magical artifact, technological curiosity, or simple item"
        case .event:
            return "Unexpected turn"
        case .quote:
            return "Key line or phrase"
        case .atmosphere:
            return "Feeling, weather, or scene mood"
        }
    }
}

struct StoryElement: Identifiable, Codable, Equatable {
    let id: UUID
    let category: ElementCategory
    var userInput: String
    var interpretations: [String]
    var selectedInterpretation: String?
    let timestamp: Date
    
    init(id: UUID = UUID(), category: ElementCategory, userInput: String = "", interpretations: [String] = [], selectedInterpretation: String? = nil) {
        self.id = id
        self.category = category
        self.userInput = userInput
        self.interpretations = interpretations
        self.selectedInterpretation = selectedInterpretation
        self.timestamp = Date()
    }
}
