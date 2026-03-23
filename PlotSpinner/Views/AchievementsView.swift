import SwiftUI

struct AchievementsView: View {
    @ObservedObject var achievementViewModel: AchievementViewModel
    @State private var selectedCategory: AchievementCategory? = nil
    
    var body: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    Text("Achievements")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.textPrimary)
                    
                    HStack(spacing: 16) {
                        VStack(spacing: 4) {
                            Text("\(achievementViewModel.unlockedCount)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.accentPurple)
                            
                            Text("of \(achievementViewModel.totalCount)")
                                .font(.caption)
                                .foregroundColor(AppColors.textSecondary)
                        }
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(AppColors.darkBlueTertiary)
                                    .frame(height: 8)
                                    .cornerRadius(4)
                                
                                Rectangle()
                                    .fill(
                                        LinearGradient(
                                            colors: [AppColors.accentPurple, AppColors.accentCyan],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(
                                        width: geometry.size.width * CGFloat(achievementViewModel.unlockedCount) / CGFloat(achievementViewModel.totalCount),
                                        height: 8
                                    )
                                    .cornerRadius(4)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.horizontal)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(AppColors.darkBlueSecondary)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryButton(
                            title: "All",
                            isSelected: selectedCategory == nil,
                            action: { selectedCategory = nil }
                        )
                        
                        ForEach(AchievementCategory.allCases, id: \.self) { category in
                            CategoryButton(
                                title: category.rawValue,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = category }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 12)
                .background(AppColors.darkBlueSecondary)
                
                ScrollView {
                    LazyVStack(spacing: 16) {
                        let filteredAchievements = selectedCategory == nil
                            ? achievementViewModel.achievements
                            : achievementViewModel.achievementsByCategory(selectedCategory!)
                        
                        ForEach(filteredAchievements) { achievement in
                            AchievementRow(achievement: achievement)
                        }
                    }
                    .padding()
                }
            }
        }
        .forceDarkAppearance()
        .onAppear {
            if !achievementViewModel.recentlyUnlocked.isEmpty {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    achievementViewModel.clearRecentlyUnlocked()
                }
            }
        }
    }
}

struct AchievementRow: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        achievement.isUnlocked
                            ? LinearGradient(
                                colors: [AppColors.accentPurple.opacity(0.3), AppColors.accentCyan.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [AppColors.darkBlueTertiary, AppColors.darkBlueTertiary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.iconName)
                    .font(.title2)
                    .foregroundColor(
                        achievement.isUnlocked
                            ? AppColors.accentPurple
                            : AppColors.textTertiary
                    )
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.headline)
                    .foregroundColor(
                        achievement.isUnlocked
                            ? AppColors.textPrimary
                            : AppColors.textSecondary
                    )
                
                Text(achievement.description)
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                
                if achievement.isUnlocked, let unlockedAt = achievement.unlockedAt {
                    Text("Unlocked: \(formatDate(unlockedAt))")
                        .font(.caption)
                        .foregroundColor(AppColors.textTertiary)
                }
            }
            
            Spacer()
            
            Image(systemName: achievement.isUnlocked ? "checkmark.circle.fill" : "lock.fill")
                .font(.title3)
                .foregroundColor(
                    achievement.isUnlocked
                        ? AppColors.accentGreen
                        : AppColors.textTertiary
                )
        }
        .padding()
        .background(AppColors.darkBlueTertiary)
        .cornerRadius(12)
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date)
    }
}

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(
                    isSelected
                        ? AppColors.accentPurple
                        : AppColors.textSecondary
                )
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected
                        ? AppColors.accentPurple.opacity(0.2)
                        : AppColors.darkBlueTertiary
                )
                .cornerRadius(20)
        }
    }
}

extension AchievementCategory: CaseIterable {
    static var allCases: [AchievementCategory] {
        [.stories, .chapters, .elements, .genres, .editing, .completion, .exploration]
    }
}
