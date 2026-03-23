import Foundation
import Combine

class DeepSeekService {
    static let shared = DeepSeekService()
    
    private init() {}
    
    func generateInterpretations(element: ElementCategory, userInput: String, genres: [Genre]) async throws -> [String] {
        let genreNames = genres.map { $0.name }.joined(separator: ", ")
        let prompt = """
        Generate 3 creative and distinct interpretations for a \(element.rawValue.lowercased()) element in a \(genreNames) story.
        
        User input: "\(userInput)"
        
        Each interpretation should be:
        - Creative and unique
        - Fits the \(element.rawValue.lowercased()) category
        - Suitable for \(genreNames) genre
        - One sentence or short paragraph
        
        Return ONLY the 3 interpretations, one per line, numbered 1, 2, 3.
        """
        
        let interpretations = try await makeAPIRequest(prompt: prompt)
        return parseInterpretations(interpretations)
    }
    
    func generateStoryOptions(element: ElementCategory, userInput: String, genres: [Genre], currentStory: String = "") async throws -> [String] {
        let genreNames = genres.map { $0.name }.joined(separator: ", ")
        let storyContext = currentStory.isEmpty ? "Begin a new story." : "Current story so far:\n\(currentStory)"
        
        let prompt = """
        Generate 3 creative and distinct story options (300-500 characters each) for a \(genreNames) story.
        
        Element category: \(element.rawValue)
        User input: "\(userInput)"
        
        \(storyContext)
        
        Each story option should:
        - Be creative and unique
        - Incorporate the element "\(userInput)" (category: \(element.rawValue))
        - Be 300-500 characters long
        - Fit the \(genreNames) genre
        - Be engaging and well-written
        
        Return ONLY the 3 story options, one per line, numbered 1, 2, 3.
        Each story should be a complete narrative segment.
        """
        
        let response = try await makeAPIRequest(prompt: prompt)
        return parseStoryOptions(response)
    }
    
    func generateStoryContinuation(
        currentStory: String,
        selectedElement: StoryElement,
        genres: [Genre]
    ) async throws -> String {
        let genreNames = genres.map { $0.name }.joined(separator: ", ")
        let elementDescription = selectedElement.selectedInterpretation ?? selectedElement.userInput
        
        let prompt = """
        Continue this \(genreNames) story. Use and creatively incorporate the element: "\(elementDescription)" (category: \(selectedElement.category.rawValue)).
        
        Current story so far:
        \(currentStory)
        
        Requirements:
        - Continue naturally from where the story left off
        - Creatively use the element: "\(elementDescription)"
        - Length: 300-500 characters
        - Maintain consistency with previous story
        - Write engaging prose
        
        Continue the story:
        """
        
        let continuation = try await makeAPIRequest(prompt: prompt)
        return continuation.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func makeAPIRequest(prompt: String) async throws -> String {
        guard let url = URL(string: AppConstants.deepSeekAPIURL) else {
            throw NSError(domain: "DeepSeekService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid API URL"])
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(AppConstants.deepSeekAPIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody: [String: Any] = [
            "model": AppConstants.deepSeekModel,
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "temperature": 0.8,
            "max_tokens": 1000
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "DeepSeekService", code: -2, userInfo: [NSLocalizedDescriptionKey: "API request failed"])
        }
        
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let choices = json?["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw NSError(domain: "DeepSeekService", code: -3, userInfo: [NSLocalizedDescriptionKey: "Invalid API response"])
        }
        
        return content
    }
    
    private func parseInterpretations(_ text: String) -> [String] {
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        var interpretations: [String] = []
        
        for line in lines {
            let cleaned = line.replacingOccurrences(of: "^\\d+\\.\\s*", with: "", options: .regularExpression)
            if !cleaned.isEmpty {
                interpretations.append(cleaned)
            }
        }
        
        while interpretations.count < 3 {
            interpretations.append("")
        }
        
        return Array(interpretations.prefix(3))
    }
    
    private func parseStoryOptions(_ text: String) -> [String] {
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        var storyOptions: [String] = []
        var currentStory = ""
        
        for line in lines {
            if let _ = line.range(of: "^\\d+\\.", options: .regularExpression) {
                if !currentStory.isEmpty {
                    let trimmed = currentStory.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        storyOptions.append(trimmed)
                    }
                }
                currentStory = line.replacingOccurrences(of: "^\\d+\\.\\s*", with: "", options: .regularExpression)
            } else {
                if !currentStory.isEmpty {
                    currentStory += " " + line
                } else {
                    currentStory = line
                }
            }
        }
        
        if !currentStory.isEmpty {
            let trimmed = currentStory.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                storyOptions.append(trimmed)
            }
        }
        
        storyOptions = storyOptions.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        
        if storyOptions.isEmpty {
            let alternativeSplit = text.components(separatedBy: "\n\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            
            if !alternativeSplit.isEmpty {
                storyOptions = Array(alternativeSplit.prefix(3))
            }
        }
        
        return storyOptions
    }
}
