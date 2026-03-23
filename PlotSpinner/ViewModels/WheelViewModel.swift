import Foundation
import SwiftUI
import Combine

class WheelViewModel: ObservableObject {
    @Published var isSpinning: Bool = false
    @Published var selectedCategory: ElementCategory?
    
    let categories: [ElementCategory] = ElementCategory.allCases
    
    func spin() {
        guard !isSpinning else { return }
        selectedCategory = nil
        isSpinning = true
    }
    
    func reset() {
        isSpinning = false
        selectedCategory = nil
    }
}
