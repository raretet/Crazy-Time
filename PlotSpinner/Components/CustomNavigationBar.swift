import SwiftUI

struct CustomNavigationBar: View {
    let tabs: [NavigationTab]
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                NavigationTabButton(
                    tab: tab,
                    isSelected: selectedTab == index,
                    action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = index
                        }
                    }
                )
                
                if index < tabs.count - 1 {
                    Spacer()
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.darkBlueSecondary)
                .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

struct NavigationTab: Identifiable {
    let id = UUID()
    let assetName: String
    let title: String
    let color: Color
}

struct NavigationTabButton: View {
    let tab: NavigationTab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [tab.color.opacity(0.3), tab.color.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 44, height: 44)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    Image(tab.assetName)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                        .foregroundColor(isSelected ? tab.color : AppColors.textSecondary)
                        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isSelected)
                }
                .frame(width: 44, height: 44)
                
                VStack(spacing: 4) {
                    Text(tab.title)
                        .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? tab.color : AppColors.textSecondary)
                        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isSelected)
                    
                    if isSelected {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(tab.color)
                            .frame(width: 24, height: 3)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .frame(minWidth: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}
