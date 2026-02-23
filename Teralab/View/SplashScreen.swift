import SwiftUI

struct SplashScreen: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [.teraBrandDeep, .teraBrandMedium],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Ambient Blobs (Simulated)
            Circle()
                .fill(Color.teraPrimary.opacity(0.2))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: -100, y: -200)
            
            Circle()
                .fill(Color.green.opacity(0.1))
                .frame(width: 250, height: 250)
                .blur(radius: 50)
                .offset(x: 100, y: 150)
            
            // Content
            VStack(spacing: 20) {
                // Logo Icon
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Color.teraPrimary.opacity(0.4))
                        .frame(width: 160, height: 160)
                        .blur(radius: 30)
                        
                    // Glass Container
                    RoundedRectangle(cornerRadius: 30)
                        .fill(.ultraThinMaterial)
                        .frame(width: 120, height: 120)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        .shadow(radius: 10)
                    
                    // Icon
                    Image("Logo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .shadow(color: .teraPrimary.opacity(0.5), radius: 10)
                }
                .scaleEffect(isAnimating ? 1.0 : 0.8)
                .opacity(isAnimating ? 1.0 : 0.0)
                
                // Text
                VStack(spacing: 8) {
                    Text("Teralab")
                        .font(.teraDisplayLarge)
                        .foregroundColor(.white)
                    
                    Text("PROFESSIONAL AGRONOMIC DIAGNOSIS")
                        .font(.teraCaption)
                        .tracking(2)
                        .foregroundColor(.white.opacity(0.6))
                }
                .offset(y: isAnimating ? 0 : 20)
                .opacity(isAnimating ? 1.0 : 0.0)
            }
            
            // Footer
            VStack {
                Spacer()
                HStack(spacing: 8) {
                    Rectangle().fill(Color.white.opacity(0.5)).frame(width: 30, height: 1)
                    Text("PREMIUM BIO-TECH SYSTEM")
                        .font(.spaceGrotesk(size: 10, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                    Rectangle().fill(Color.white.opacity(0.5)).frame(width: 30, height: 1)
                }
                .padding(.bottom, 40)
                .opacity(isAnimating ? 1.0 : 0.0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                isAnimating = true
            }
        }
    }
}
