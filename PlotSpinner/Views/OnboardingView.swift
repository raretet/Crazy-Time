import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @Binding var isPresented: Bool
    @State private var showContent = false
    @State private var featherRotation: Double = 0
    @State private var featherOffset: CGFloat = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Welcome to Crazy Time",
            description: "Create unique stories with AI-powered plot generation. Spin the wheel, add your creative input, and watch your story come to life.",
            assetName: "storyIcon",
            color: AppColors.accentPurple
        ),
        OnboardingPage(
            title: "Spin the Wheel",
            description: "The wheel selects story elements: Location, Character, Object, Event, Quote, or Atmosphere. Each spin adds a new dimension to your narrative.",
            assetName: "wheelIcon",
            color: AppColors.accentCyan
        ),
        OnboardingPage(
            title: "AI-Powered Stories",
            description: "After each spin, enter your input and AI generates 3 creative interpretations. Choose one, edit it, or create your own custom version.",
            assetName: "storyIcon",
            color: AppColors.accentOrange
        ),
        OnboardingPage(
            title: "Build Your Story",
            description: "Continue generating chapters, edit any part of your story, track your progress, and unlock achievements as you create amazing narratives.",
            assetName: "achievesIcon",
            color: AppColors.accentGreen
        )
    ]
    
    var body: some View {
        ZStack {
            backgroundView
            mainContentView
        }
        .forceDarkAppearance()
        .onAppear {
            showContent = true
            startFeatherAnimations()
        }
    }
    
    private var backgroundView: some View {
        ZStack {
            AppColors.darkBlue
                .ignoresSafeArea()
            
            decorativeFeathers
        }
    }
    
    private var decorativeFeathers: some View {
        ForEach(0..<3, id: \.self) { index in
            featherView(for: index)
        }
    }
    
    private func featherView(for index: Int) -> some View {
        let rotation = featherRotation + Double(index * 120)
        let angle = featherRotation * .pi / 180 + Double(index) * 2 * .pi / 3
        let offsetX = cos(angle) * featherOffset
        let offsetY = sin(angle) * featherOffset
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        let positionX = screenWidth * (0.2 + CGFloat(index) * 0.3)
        let positionY = screenHeight * (0.15 + CGFloat(index % 2) * 0.7)
        
        return Image("feather")
            .resizable()
            .scaledToFit()
            .frame(width: 60, height: 60)
            .opacity(0.15)
            .rotationEffect(.degrees(rotation))
            .offset(x: offsetX, y: offsetY)
            .position(x: positionX, y: positionY)
    }
    
    private var mainContentView: some View {
        VStack(spacing: 0) {
            pageIndicatorView
            pageContentView
            navigationButtonsView
        }
    }
    
    private var pageIndicatorView: some View {
        HStack(spacing: 12) {
            ForEach(0..<pages.count, id: \.self) { index in
                indicatorCapsule(for: index)
            }
        }
        .padding(.top, 30)
        .padding(.bottom, 20)
    }
    
    private func indicatorCapsule(for index: Int) -> some View {
        let isActive = index == currentPage
        let activeColor = pages[currentPage].color
        let inactiveColor = AppColors.darkBlueTertiary
        
        return Capsule()
            .fill(isActive ? activeColor : inactiveColor)
            .frame(width: isActive ? 32 : 8, height: 8)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
    }
    
    private var pageContentView: some View {
        TabView(selection: $currentPage) {
            ForEach(0..<pages.count, id: \.self) { index in
                OnboardingPageView(
                    page: pages[index],
                    showContent: showContent && currentPage == index
                )
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .onChange(of: currentPage) { _ in
            handlePageChange()
        }
    }
    
    private var navigationButtonsView: some View {
        HStack(spacing: 16) {
            skipButton
            nextButton
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 50)
    }
    
    @ViewBuilder
    private var skipButton: some View {
        if currentPage < pages.count - 1 {
            Button(action: completeOnboarding) {
                Text("Skip")
                    .font(.headline)
                    .foregroundColor(AppColors.textSecondary)
                    .opacity(0.7)
            }
        } else {
            Spacer()
        }
    }
    
    private var nextButton: some View {
        let buttonTitle = currentPage == pages.count - 1 ? "Get Started" : "Next"
        let buttonColor = pages[currentPage].color
        
        return CustomButton(
            title: buttonTitle,
            action: handleNextButtonTap,
            backgroundColor: buttonColor,
            isEnabled: true
        )
    }
    
    private func handlePageChange() {
        showContent = false
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
            showContent = true
        }
    }
    
    private func handleNextButtonTap() {
        if currentPage < pages.count - 1 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                currentPage += 1
            }
        } else {
            completeOnboarding()
        }
    }
    
    private func startFeatherAnimations() {
        withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
            featherRotation = 360
        }
        withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
            featherOffset = 30
        }
    }
    
    private func completeOnboarding() {
        StorageService.shared.completeOnboarding()
        isPresented = false
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let showContent: Bool
    @State private var iconScale: CGFloat = 0.5
    @State private var iconRotation: Double = -180
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            iconView
            titleView
            descriptionView
            
            Spacer()
                .frame(minHeight: 40)
        }
        .padding(.bottom, 20)
        .animation(.easeOut(duration: 0.6).delay(0.2), value: showContent)
    }
    
    private var iconView: some View {
        ZStack {
            backgroundCircles
            mainIconCircle
            assetImage
        }
        .frame(minWidth: 160, minHeight: 160)
        .padding(.bottom, 20)
        .onAppear {
            handleIconAppear()
        }
        .onChange(of: showContent) { newValue in
            handleShowContentChange(newValue)
        }
    }
    
    private var backgroundCircles: some View {
        Group {
            Circle()
                .fill(page.color.opacity(0.15))
                .frame(width: 160, height: 160)
                .scaleEffect(showContent ? 1.0 : 0.3)
                .opacity(showContent ? 1.0 : 0)
            
            Circle()
                .fill(page.color.opacity(0.25))
                .frame(width: 140, height: 140)
                .scaleEffect(showContent ? 1.0 : 0.5)
                .opacity(showContent ? 1.0 : 0)
        }
    }
    
    private var mainIconCircle: some View {
        Circle()
            .fill(page.color.opacity(0.2))
            .frame(width: 120, height: 120)
            .scaleEffect(iconScale)
            .rotationEffect(.degrees(iconRotation))
    }
    
    private var assetImage: some View {
        Image(page.assetName)
            .resizable()
            .scaledToFit()
            .frame(width: 70, height: 70)
            .scaleEffect(iconScale)
            .rotationEffect(.degrees(iconRotation))
            .shadow(color: page.color.opacity(0.3), radius: 10, x: 0, y: 5)
    }
    
    private var titleView: some View {
        Text(page.title)
            .font(.system(size: 32, weight: .bold, design: .rounded))
            .foregroundColor(AppColors.textPrimary)
            .multilineTextAlignment(.center)
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 32)
            .opacity(showContent ? 1.0 : 0)
            .offset(y: showContent ? 0 : 20)
    }
    
    private var descriptionView: some View {
        Text(page.description)
            .font(.system(size: 17, weight: .regular))
            .foregroundColor(AppColors.textSecondary)
            .multilineTextAlignment(.center)
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .lineSpacing(6)
            .padding(.horizontal, 32)
            .opacity(showContent ? 1.0 : 0)
            .offset(y: showContent ? 0 : 20)
    }

    private func handleIconAppear() {
        if showContent {
            animateIconToVisible()
        }
    }
    
    private func handleShowContentChange(_ newValue: Bool) {
        if newValue {
            iconScale = 0.5
            iconRotation = -180
            animateIconToVisible()
        }
    }
    
    private func animateIconToVisible() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            iconScale = 1.0
            iconRotation = 0
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let assetName: String
    let color: Color
}
