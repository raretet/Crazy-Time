import SwiftUI

struct CustomButton: View {
    let title: String
    let action: () -> Void
    var backgroundColor: Color = AppColors.accentPurple
    var foregroundColor: Color = AppColors.textPrimary
    var isEnabled: Bool = true
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isEnabled ? backgroundColor : backgroundColor.opacity(0.5))
                )
        }
        .disabled(!isEnabled)
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    var isEnabled: Bool = true
    
    var body: some View {
        CustomButton(
            title: title,
            action: action,
            backgroundColor: AppColors.darkBlueTertiary,
            foregroundColor: AppColors.textSecondary,
            isEnabled: isEnabled
        )
    }
}
