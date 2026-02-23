import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingComplete: Bool
    @State private var currentPage = 0
    
    let pages = [
        OnboardingPage(title: "Capture Sample", description: "Take a soil photo and get instant agronomic analysis.", icon: "camera.viewfinder"),
        OnboardingPage(title: "Local Analysis", description: "100% processing on your device. No internet connection required.", icon: "cpu"),
        OnboardingPage(title: "Precise Data", description: "Combine images with satellite data for accurate recommendations.", icon: "chart.bar.doc.horizontal")
    ]
    
    var body: some View {
        ZStack {
            Color.teraBackgroundDark.ignoresSafeArea()
            
            VStack {
                HStack {
                    Spacer()
                    Button(action: { isOnboardingComplete = false }) {
                        Text("Skip")
                            .font(.spaceGrotesk(size: 14, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                            .padding()
                    }
                }
                
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        VStack(spacing: 20) {
                            Spacer()
                            Image(systemName: pages[index].icon)
                                .font(.system(size: 80))
                                .foregroundColor(.teraPrimary)
                                .padding()
                                .background(Circle().fill(Color.teraBrandMedium.opacity(0.2)))
                            
                            Text(pages[index].title)
                                .font(.teraDisplayMedium)
                                .foregroundColor(.white)
                            
                            Text(pages[index].description)
                                .font(.teraBody)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.horizontal, 40)
                            Spacer()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle())
                
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        isOnboardingComplete = false
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                        .font(.teraTitle)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.teraPrimary)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                }
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
}
