import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var showingResetAlert = false
    @State private var purchaseManager = PurchaseManager.shared
    @State private var showPaywall = false
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Header
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: "tractor.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.teraPrimary)
                    
                    Text("SETTINGS")
                        .font(.spaceGrotesk(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .tracking(1)
                }
                
                Spacer()
                
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.teraPrimary.opacity(0.4))
                    .overlay(
                        Circle().stroke(Color.teraPrimary.opacity(0.2), lineWidth: 1)
                    )
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 24)
            .background(Color.teraBackgroundDark.opacity(0.8))
            .background(.ultraThinMaterial)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    
                    // SECTION: PREMIUM
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel(title: "PREMIUM")
                        
                        VStack(spacing: 0) {
                            // Current Plan
                            Button(action: {
                                if !purchaseManager.isSubscribed {
                                    showPaywall = true
                                }
                            }) {
                                HStack(spacing: 16) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.teraPrimary.opacity(0.1))
                                            .frame(width: 44, height: 44)
                                        Image(systemName: "crown.fill")
                                            .foregroundColor(.teraPrimary)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(purchaseManager.isSubscribed ? "Current Plan" : "Upgrade to Pro")
                                            .font(.spaceGrotesk(size: 14, weight: .medium))
                                            .foregroundColor(.white)
                                        Text(purchaseManager.isSubscribed ? "PREMIUM STATUS: ACTIVE" : "PREMIUM STATUS: INACTIVE")
                                            .font(.spaceGrotesk(size: 10, weight: .bold))
                                            .foregroundColor(purchaseManager.isSubscribed ? .teraPrimary : .gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: purchaseManager.isSubscribed ? "checkmark.circle.fill" : "chevron.right")
                                        .foregroundColor(purchaseManager.isSubscribed ? .teraPrimary : .gray.opacity(0.5))
                                }
                                .padding(16)
                            }
                            
                            Divider().background(Color.teraPrimary.opacity(0.1))
                            
                            // Restore Purchases
                            Button(action: {
                                Task {
                                    try? await purchaseManager.restorePurchases()
                                }
                            }) {
                                HStack(spacing: 16) {
                                    Image(systemName: "arrow.clockwise.circle")
                                        .font(.system(size: 20))
                                        .foregroundColor(.teraPrimary.opacity(0.6))
                                    
                                    Text("Restore Purchases")
                                        .font(.spaceGrotesk(size: 14))
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    Spacer()
                                    
                                    if purchaseManager.isLoading {
                                        ProgressView().tint(.teraPrimary)
                                    } else {
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 12))
                                            .foregroundColor(.gray.opacity(0.5))
                                    }
                                }
                                .padding(16)
                            }
                        }
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                        )
                    }
                    
                    /*
                    // SECTION: DATA
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel(title: "DATA")
                        
                        VStack(spacing: 0) {
                            // Clear History
                            Button(action: {}) {
                                HStack(spacing: 16) {
                                    Image(systemName: "trash.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.teraPrimary.opacity(0.6))
                                    
                                    Text("Clear Local History")
                                        .font(.spaceGrotesk(size: 14))
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    Spacer()
                                    
                                    Text("14.2 MB")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundColor(.gray)
                                }
                                .padding(16)
                            }
                            
                            Divider().background(Color.teraPrimary.opacity(0.1))
                            
                            // Reset Parameters
                            Button(action: { showingResetAlert = true }) {
                                HStack(spacing: 16) {
                                    Image(systemName: "arrow.counterclockwise")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.red.opacity(0.6))
                                    
                                    Text("Reset Parameters")
                                        .font(.spaceGrotesk(size: 14))
                                        .foregroundColor(.red.opacity(0.7))
                                    
                                    Spacer()
                                }
                                .padding(16)
                            }
                            
                        }
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                        )
                    }
                    */
                    
                    // SECTION: LEGAL
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel(title: "DATOS")
                        
                        VStack(spacing: 0) {
                            LegalRow(title: "Terms and Conditions", icon: "arrow.up.right.square", url: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")
                            Divider().background(Color.teraPrimary.opacity(0.1))
                            LegalRow(title: "Privacy Policy", icon: "arrow.up.right.square", url: "https://sites.google.com/view/teralab-privacy-policy/inicio")
                        }
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                        )
                    }
                    
                    Color.clear.frame(height: 120) // Spacing for TabBar
                }
                .padding(24)
            }
        }
        .background(Color.teraBackgroundDark.ignoresSafeArea())
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .presentationDragIndicator(.visible)
        }
        .alert("Reset Data", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                // Clear SwiftData logic here
            }
        } message: {
            Text("This will permanently delete your local history and cached analysis parameters. This action cannot be undone.")
        }
    }
}

struct SectionLabel: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.spaceGrotesk(size: 10, weight: .bold))
            .foregroundColor(.teraPrimary)
            .tracking(2)
            .padding(.horizontal, 16)
    }
}

struct LegalRow: View {
    let title: String
    let icon: String
    let url: String
    
    var body: some View {
        Button(action: {
            if let link = URL(string: url) {
                UIApplication.shared.open(link)
            }
        }) {
            HStack {
                Text(title)
                    .font(.spaceGrotesk(size: 14))
                    .foregroundColor(.white.opacity(0.9))
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(.gray.opacity(0.6))
            }
            .padding(16)
        }
    }
}
