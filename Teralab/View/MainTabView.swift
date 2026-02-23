import SwiftUI

class AppNavigation: ObservableObject {
    @Published var selectedTab: Int = 0
}

struct MainTabView: View {
    @StateObject private var nav = AppNavigation()
    @State private var purchaseManager = PurchaseManager.shared
    @State private var showPaywall = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // MARK: - Tab Content
            Group {
                switch nav.selectedTab {
                case 0:
                    HomeView()
                        .environmentObject(nav)
                case 1:
                    HistoryView()
                        .environmentObject(nav)
                case 2:
                    AnalysisFlowView()
                        .environmentObject(nav)
                case 3:
                    SettingsView()
                        .environmentObject(nav)
                default:
                    HomeView()
                        .environmentObject(nav)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // MARK: - Persistent Custom Tab Bar
            VStack(spacing: 0) {
                HStack {
                    TabItem(icon: "house", label: "Home", index: 0, selection: $nav.selectedTab)
                    
                    TabItem(icon: "clock.arrow.circlepath", label: "History", index: 1, selection: $nav.selectedTab, onTap: {
                        if !purchaseManager.isSubscribed {
                            showPaywall = true
                        } else {
                            withAnimation(.spring()) {
                                nav.selectedTab = 1
                            }
                        }
                    })
                    
                    TabItem(icon: "flask.fill", label: "Labs", index: 2, selection: $nav.selectedTab)
                    TabItem(icon: "gearshape", label: "Settings", index: 3, selection: $nav.selectedTab)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 34) // Extra padding for safe area
                .background(Color.teraBackgroundDark.opacity(0.8))
                .background(.ultraThinMaterial)
                .clipShape(
                    CustomCorner(corners: [.topLeft, .topRight], radius: 24)
                )
                .overlay(
                    CustomCorner(corners: [.topLeft, .topRight], radius: 24)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            }
        }
        .environmentObject(nav)
        .ignoresSafeArea(edges: .bottom)
        .navigationBarHidden(true)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .presentationDragIndicator(.visible)
        }
    }
}

struct TabItem: View {
    let icon: String
    let label: String
    let index: Int
    @Binding var selection: Int
    var onTap: (() -> Void)? = nil
    
    var isActive: Bool { selection == index }
    
    var body: some View {
        Button(action: {
            if let onTap = onTap {
                onTap()
            } else {
                withAnimation(.spring()) {
                    selection = index
                }
            }
        }) {
            VStack(spacing: 4) {
                ZStack {
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(isActive ? .teraPrimary : .white.opacity(0.4))
                    
                    if isActive {
                        Circle()
                            .fill(Color.teraPrimary)
                            .frame(width: 6, height: 6)
                            .offset(x: 12, y: -12)
                    }
                }
                
                Text(label)
                    .font(.spaceGrotesk(size: 10, weight: .medium))
                    .foregroundColor(isActive ? .teraPrimary : .white.opacity(0.4))
            }
        }
        .frame(maxWidth: .infinity)
    }
}
