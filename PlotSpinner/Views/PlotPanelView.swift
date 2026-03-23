import SwiftUI

struct PlotPanelView: View {
    let story: Story
    var storyViewModel: StoryViewModel? = nil
    @Environment(\.dismiss) var dismiss
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Text("Plot Panel")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textPrimary)
                    
                    Spacer()
                    
                    if storyViewModel != nil {
                        Button(action: {
                            showDeleteConfirmation = true
                        }) {
                            Image(systemName: "trash")
                                .font(.title3)
                                .foregroundColor(AppColors.accentPink)
                        }
                        .padding(.trailing, 8)
                    }
                    
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .padding()
                .background(AppColors.darkBlueSecondary)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Story: \(story.title)")
                                .font(.headline)
                                .foregroundColor(AppColors.textPrimary)
                            
                            Text("Genres: \(story.genres.map { $0.name }.joined(separator: ", "))")
                                .font(.subheadline)
                                .foregroundColor(AppColors.textSecondary)
                            
                            Text("Chapters: \(story.chapters.count)")
                                .font(.subheadline)
                                .foregroundColor(AppColors.textSecondary)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(AppColors.darkBlueTertiary)
                        )
                        
                        if !story.elements.isEmpty {
                            Text("Elements Used")
                                .font(.headline)
                                .foregroundColor(AppColors.textPrimary)
                            
                            ForEach(story.elements) { element in
                                ElementCard(element: element)
                            }
                        }
                        
                        if !story.chapters.isEmpty {
                            Text("Chapters Timeline")
                                .font(.headline)
                                .foregroundColor(AppColors.textPrimary)
                                .padding(.top)
                            
                            ForEach(Array(story.chapters.enumerated()), id: \.element.id) { index, chapter in
                                ChapterTimelineCard(
                                    chapter: chapter,
                                    index: index + 1,
                                    elements: story.elements.filter { chapter.elementsUsed.contains($0.id) }
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .forceDarkAppearance()
        .alert("Delete Story?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let viewModel = storyViewModel {
                    viewModel.deleteStory(story)
                    dismiss()
                }
            }
        } message: {
            Text("Story \"\(story.title)\" will be deleted permanently and cannot be recovered.")
        }
    }
}

struct ElementCard: View {
    let element: StoryElement
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(element.category.rawValue)
                    .font(.headline)
                    .foregroundColor(AppColors.accentCyan)
                
                Spacer()
            }
            
            Text("\"\(element.userInput)\"")
                .font(.subheadline)
                .foregroundColor(AppColors.textPrimary)
                .italic()
            
            if let interpretation = element.selectedInterpretation {
                Text("→ \(interpretation)")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColors.darkBlueTertiary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.accentCyan.opacity(0.3), lineWidth: 1)
        )
    }
}

struct ChapterTimelineCard: View {
    let chapter: StoryChapter
    let index: Int
    let elements: [StoryElement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Chapter \(index)")
                    .font(.headline)
                    .foregroundColor(AppColors.accentPurple)
                
                Spacer()
                
                if chapter.isEdited {
                    Image(systemName: "pencil")
                        .foregroundColor(AppColors.accentOrange)
                        .font(.caption)
                }
            }
            
            if !elements.isEmpty {
                HStack {
                    Text("Elements:")
                        .font(.caption)
                        .foregroundColor(AppColors.textSecondary)
                    
                    ForEach(elements) { element in
                        Text(element.category.rawValue)
                            .font(.caption)
                            .foregroundColor(AppColors.accentCyan)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(AppColors.accentCyan.opacity(0.2))
                            )
                    }
                }
            }
            
            Text(chapter.text)
                .font(.caption)
                .foregroundColor(AppColors.textSecondary)
                .lineLimit(3)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColors.darkBlueTertiary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.accentPurple.opacity(0.3), lineWidth: 1)
        )
    }
}
