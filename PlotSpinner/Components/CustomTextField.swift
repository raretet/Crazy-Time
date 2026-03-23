import SwiftUI

struct CustomTextField: View {
    @Binding var text: String
    let placeholder: String
    var isMultiline: Bool = false
    
    var body: some View {
        Group {
            if isMultiline {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppColors.darkBlueTertiary)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(AppColors.accentCyan.opacity(0.3), lineWidth: 1)
                        )
                    
                    TextEditor(text: $text)
                        .foregroundColor(AppColors.textPrimary)
                        .background(Color.clear)
                        .padding(8)
                }
                .frame(minHeight: 100)
                .onAppear {
                    UITextView.appearance().backgroundColor = .clear
                }
            } else {
                TextField(placeholder, text: $text)
                    .foregroundColor(AppColors.textPrimary)
                    .padding()
                    .background(AppColors.darkBlueTertiary)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppColors.accentCyan.opacity(0.3), lineWidth: 1)
                    )
            }
        }
    }
}
