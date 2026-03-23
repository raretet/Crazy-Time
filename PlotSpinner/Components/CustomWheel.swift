import SwiftUI
import Foundation

struct CustomWheel: View {
    let categories: [ElementCategory]
    @Binding var selectedCategory: ElementCategory?
    @Binding var isSpinning: Bool
    
    @State private var rotationAngle: Double = 0
    @State private var targetRotation: Double = 0
    
    private let wheelSize: CGFloat = 280
    private let arrowSize: CGFloat = 30
    
    var body: some View {
        ZStack {
            Circle()
                .fill(AppColors.darkBlueSecondary)
                .frame(width: wheelSize, height: wheelSize)
                .overlay(
                    Circle()
                        .stroke(AppColors.accentCyan.opacity(0.3), lineWidth: 3)
                )
            
            ForEach(Array(categories.indices), id: \.self) { index in
                WheelSegment(
                    category: categories[index],
                    index: index,
                    total: categories.count,
                    size: wheelSize
                )
            }
            
            Circle()
                .fill(AppColors.darkBlue)
                .frame(width: 60, height: 60)
                .overlay(
                    Circle()
                        .stroke(AppColors.accentPurple, lineWidth: 2)
                )
        }
        .rotationEffect(.degrees(rotationAngle))
        .animation(isSpinning ? .easeOut(duration: AppConstants.wheelSpinDuration) : .default, value: rotationAngle)
        .overlay(
            Image("feather")
                .resizable()
                .frame(width: arrowSize * 1.7, height: arrowSize * 1.7)
                .offset(x: arrowSize * 0.65, y: -wheelSize / 2 - arrowSize / 2 - 5)
        )
        .onChange(of: isSpinning) { newValue in
            if newValue {
                spinWheel()
            }
        }
    }
    
    private func spinWheel() {
        let randomRotations = AppConstants.wheelMinRotations + Double.random(in: 0...2)
        let randomOffset = Double.random(in: 0...360)
        targetRotation = rotationAngle + (randomRotations * 360) + randomOffset
        
        withAnimation(.easeOut(duration: AppConstants.wheelSpinDuration)) {
            rotationAngle = targetRotation
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + AppConstants.wheelSpinDuration) {
            let normalizedAngle = (360 - (targetRotation.truncatingRemainder(dividingBy: 360))) / (360.0 / Double(categories.count))
            let selectedIndex = Int(normalizedAngle) % categories.count
            selectedCategory = categories[selectedIndex]
            isSpinning = false
        }
    }
}

struct WheelSegment: View {
    let category: ElementCategory
    let index: Int
    let total: Int
    let size: CGFloat
    
    private var segmentColor: Color {
        AppColors.wheelColors[index % AppColors.wheelColors.count]
    }
    
    private var segmentAngle: Double {
        360.0 / Double(total)
    }
    
    private var startAngle: Double {
        Double(index) * segmentAngle - 90.0
    }
    
    private var endAngle: Double {
        startAngle + segmentAngle
    }
    
    private var centerAngle: Double {
        let baseAngle = Double(index) * segmentAngle - 90.0
        return baseAngle + segmentAngle / 2.0
    }
    
    var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            let center = CGPoint(x: centerX, y: centerY)
            let radius = min(geometry.size.width, geometry.size.height) / 2
            
            let segmentClipPath = Path { path in
                path.move(to: center)
                path.addArc(
                    center: center,
                    radius: radius,
                    startAngle: .degrees(startAngle),
                    endAngle: .degrees(endAngle),
                    clockwise: false
                )
                path.closeSubpath()
            }
            
            ZStack {
                segmentClipPath
                    .fill(segmentColor.opacity(0.8))
                    .overlay(
                        segmentClipPath
                            .stroke(AppColors.darkBlue, lineWidth: 2)
                    )
                    .clipShape(segmentClipPath)
                
                let centerAngleRad = centerAngle * .pi / 180.0
                let textRadius = radius * 0.65
                
                Text(category.rawValue)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.9), radius: 4, x: 0, y: 2)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .rotationEffect(.degrees(centerAngle + 90))
                    .offset(
                        x: cos(centerAngleRad) * textRadius,
                        y: sin(centerAngleRad) * textRadius
                    )
            }
        }
        .frame(width: size, height: size)
    }
}

