import SwiftUI

struct HomeView: View {
    @EnvironmentObject var nav: AppNavigation
    @StateObject private var viewModel = HomeViewModel()
    @State private var ringAnimation = 0.0
    @State private var floatAnimation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // MARK: - Radial Background (User Specification)
                RadialGradient(
                    gradient: Gradient(colors: [Color(hex: "2E7D32"), Color(hex: "1B5E20")]),
                    center: .center,
                    startRadius: 0,
                    endRadius: 500
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // MARK: - Header
                    HStack {
                        Text("Teralab")
                            .font(.spaceGrotesk(size: 28, weight: .semibold))
                            .foregroundColor(.white.opacity(0.95))
                        
                        Spacer()
                        
                        Button(action: {}) {
                            Image(systemName: "gearshape")
                                .font(.system(size: 22))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    // MARK: - Center Hero (The Scanner)
                    ZStack {
                        // Holographic Inner Ring
                        Circle()
                            .stroke(Color(hex: "10b981").opacity(0.25), lineWidth: 1)
                            .frame(width: 280, height: 280)
                            .scaleEffect(1.0 + ringAnimation * 0.05)
                        
                        // Holographic Outer Ring
                        Circle()
                            .stroke(Color(hex: "10b981").opacity(0.12), lineWidth: 1)
                            .frame(width: 330, height: 330)
                            .scaleEffect(1.0 + (1.0 - ringAnimation) * 0.05)
                        
                        // Glass Scan Button
                        Button(action: {
                            withAnimation {
                                nav.selectedTab = 2
                            }
                        }) {
                            VStack(spacing: 12) {
                                ZStack {
                                    // Central Glow
                                    Circle()
                                        .fill(Color(hex: "00FF7F").opacity(0.15))
                                        .frame(width: 80, height: 80)
                                        .blur(radius: 20)
                                    
                                    // Inner Circle (Transparent Liquid style)
                                    Circle()
                                        .fill(Color.white.opacity(0.05))
                                        .frame(width: 64, height: 64)
                                        .overlay(
                                            Circle()
                                                .stroke(Color(hex: "00FF7F").opacity(0.5), lineWidth: 1)
                                        )
                                    
                                    Image(systemName: "plus")
                                        .font(.system(size: 32, weight: .medium))
                                        .foregroundColor(Color(hex: "00FF7F")) // Neon Green
                                        .shadow(color: Color(hex: "00FF7F").opacity(1.0), radius: 12)
                                }
                                
                                Text("SCAN SOIL")
                                    .font(.spaceGrotesk(size: 10, weight: .bold))
                                    .tracking(2.5)
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            .frame(width: 220, height: 220)
                            .background(
                                // Pure Glassmorphism: Background blur without the gray material tint
                                Circle()
                                    .fill(Color.white.opacity(0.05))
                                    .background(.ultraThinMaterial)
                            )
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
                            )
                            // Outer Shadow (Diffuse Glow)
                            .shadow(color: Color(hex: "2E7D32").opacity(0.4), radius: 30, x: 0, y: 15)
                        }
                        .offset(y: floatAnimation ? -15 : 0)
                    }
                    .padding(.top, -40)
                    
                    VStack(spacing: 8) {
                        Text("New Analysis")
                            .font(.spaceGrotesk(size: 22, weight: .medium))
                            .foregroundColor(.white)
                        
                        Text("Ready for precision scanning")
                            .font(.spaceGrotesk(size: 14, weight: .light))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.top, 60)
                    
                    Spacer()
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                    ringAnimation = 1.0
                }
                withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
                    floatAnimation = true
                }
            }
        }
    }
}

class HomeViewModel: ObservableObject {}
