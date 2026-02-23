import SwiftUI

struct ContentView: View {
    @State private var showSplash = true
    @State private var showOnboarding = false // Could check UserDefaults
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashScreen()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation {
                                showSplash = false
                                // Logic provided: show onboarding if first time, else home
                                // For demo, we show onboarding or home directly
                                showOnboarding = true 
                            }
                        }
                    }
            } else if showOnboarding {
                OnboardingView(isOnboardingComplete: $showOnboarding)
            } else {
                MainTabView()
            }
        }
    }
}
