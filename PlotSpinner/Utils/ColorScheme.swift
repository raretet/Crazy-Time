import SwiftUI

struct AppColors {
    static let darkBlue = Color(red: 0.98, green: 0.96, blue: 0.90)
    static let darkBlueSecondary = Color(red: 0.99, green: 0.97, blue: 0.92)
    static let darkBlueTertiary = Color(red: 1.0, green: 0.98, blue: 0.94)
    
    static let accentPurple = Color(red: 0.75, green: 0.65, blue: 0.85)
    static let accentCyan = Color(red: 0.65, green: 0.85, blue: 0.90)
    static let accentOrange = Color(red: 0.95, green: 0.75, blue: 0.55)
    static let accentPink = Color(red: 0.95, green: 0.75, blue: 0.80)
    static let accentGreen = Color(red: 0.70, green: 0.85, blue: 0.70)
    
    static let textPrimary = Color(red: 0.15, green: 0.12, blue: 0.10)
    static let textSecondary = Color(red: 0.35, green: 0.32, blue: 0.30)
    static let textTertiary = Color(red: 0.50, green: 0.47, blue: 0.45)
    
    static let wheelColors: [Color] = [
        accentPurple,
        accentCyan,
        accentOrange,
        accentPink,
        accentGreen,
        Color(red: 0.90, green: 0.80, blue: 0.75)
    ]
}

extension View {
    func forceDarkAppearance() -> some View {
        self.preferredColorScheme(.light)
            .background(AppColors.darkBlue)
    }
}
