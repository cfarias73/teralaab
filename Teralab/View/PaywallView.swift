import SwiftUI
import RevenueCat

struct PaywallView: View {
    @Environment(\.dismiss) var dismiss
    var onPurchase: () -> Void = {}
    
    @State private var selectedPlan: PlanType = .yearly
    @State private var purchaseManager = PurchaseManager.shared
    @State private var errorMessage: String? = nil
    @State private var showAlert = false
    
    enum PlanType: String {
        case monthly = "rc_monthly"
        case yearly = "rc_annual"
        case lifetime = "rc_lifetime"
        
        func getPackage(from offerings: Offerings?) -> Package? {
            guard let offering = offerings?.current else { return nil }
            switch self {
            case .monthly: return offering.monthly
            case .yearly: return offering.annual
            case .lifetime: return offering.lifetime
            }
        }
        
        func getDisplayPrice(from offerings: Offerings?) -> String {
            return getPackage(from: offerings)?.localizedPriceString ?? defaultPrice
        }
        
        private var defaultPrice: String {
            switch self {
            case .monthly: return "$4.99"
            case .yearly: return "$39.99"
            case .lifetime: return "$79.99"
            }
        }
        
        var period: String {
            switch self {
            case .monthly: return "/ month"
            case .yearly: return "/ year"
            case .lifetime: return "one-time"
            }
        }
        
        var title: String {
            switch self {
            case .monthly: return "Monthly"
            case .yearly: return "Yearly"
            case .lifetime: return "Lifetime"
            }
        }
    }
    
    var body: some View {
        ZStack {
            // Background
            Color(hex: "141e15").ignoresSafeArea()
            
            // Loading Overlay
            if purchaseManager.isLoading {
                Color.black.opacity(0.4).ignoresSafeArea()
                    .overlay(ProgressView().tint(.white))
                    .zIndex(10)
            }
            
            // Mesh/Blob Background Effect
            ZStack {
                Circle()
                    .fill(Color(hex: "2f7f33").opacity(0.3))
                    .frame(width: 300, height: 300)
                    .blur(radius: 120)
                    .offset(x: 150, y: -300)
                
                Circle()
                    .fill(Color(hex: "14532d").opacity(0.4)) // Green-900 like
                    .frame(width: 250, height: 250)
                    .blur(radius: 100)
                    .offset(x: -150, y: 300)
            }
            
            VStack(spacing: 0) {
                // Close Button
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white.opacity(0.5))
                            .padding(12)
                            .background(Color.white.opacity(0.05))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        // Header Icon (Resized ~50-60%)
                        ZStack {
                            Circle()
                                .fill(Color(hex: "2f7f33").opacity(0.2))
                                .frame(width: 70, height: 70) 
                                .blur(radius: 15)
                            
                            RoundedRectangle(cornerRadius: 14)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "2f7f33"), Color(hex: "14532d")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 56, height: 56)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                )
                                .shadow(color: Color(hex: "2f7f33").opacity(0.2), radius: 15, x: 0, y: 8)
                            
                            Image("Logo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 28, height: 28)
                                .foregroundColor(.white)
                        }
                        .padding(.top, 10)
                        
                        // Headlines
                        VStack(spacing: 8) {
                            Text("Go Professional")
                                .font(.spaceGrotesk(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Take your analysis to the next level")
                                .font(.spaceGrotesk(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "94a3b8")) 
                        }
                        
                        // Benefits List
                        VStack(spacing: 12) {
                            BenefitRow(text: "Unlimited history")
                            BenefitRow(text: "Advanced analysis")
                            BenefitRow(text: "Export reports")
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.03))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        
                        // Pricing Plans
                        VStack(spacing: 12) {
                            PlanOptionView(type: .monthly, selected: selectedPlan, offerings: purchaseManager.offerings)
                                .onTapGesture { withAnimation { selectedPlan = .monthly } }
                            
                            PlanOptionView(type: .yearly, selected: selectedPlan, offerings: purchaseManager.offerings, badge: "BEST VALUE")
                                .onTapGesture { withAnimation { selectedPlan = .yearly } }
                            
                            PlanOptionView(type: .lifetime, selected: selectedPlan, offerings: purchaseManager.offerings)
                                .onTapGesture { withAnimation { selectedPlan = .lifetime } }
                        }
                        
                        // CTA Buttons
                        VStack(spacing: 16) {
                            Button(action: {
                                handlePurchase()
                            }) {
                                Text(selectedPlan == .lifetime ? "Get Lifetime Access" : "Subscribe")
                                    .font(.spaceGrotesk(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color(hex: "2f7f33"))
                                    .cornerRadius(12)
                                    .shadow(color: Color(hex: "2f7f33").opacity(0.25), radius: 12, x: 0, y: 6)
                            }
                        }
                        .padding(.top, 8)
                        
                        // Footer Legal
                        VStack(spacing: 16) {
                            Text("Auto-renewable subscription. Payment will be charged to your Apple account at confirmation of purchase. Subscription automatically renews unless canceled at least 24 hours before the end of the current period. Manage your subscriptions in your account settings.")
                                .font(.spaceGrotesk(size: 11))
                                .foregroundColor(Color(hex: "64748b")) 
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                            
                            HStack(spacing: 12) {
                                Button(action: {
                                    if let url = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/") {
                                        UIApplication.shared.open(url)
                                    }
                                }) {
                                    LinkText(text: "Terms of service")
                                }
                                
                                Text("|")
                                    .foregroundColor(Color(hex: "334155"))
                                
                                Button(action: {
                                    if let url = URL(string: "https://sites.google.com/view/teralab-privacy-policy/inicio") {
                                        UIApplication.shared.open(url)
                                    }
                                }) {
                                    LinkText(text: "Privacy policy")
                                }
                                Text("|")
                                    .foregroundColor(Color(hex: "334155"))
                                Button(action: {
                                    handleRestore()
                                }) {
                                    LinkText(text: "Restore purchases")
                                }
                            }
                        }
                        .padding(.top, 10)
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .alert("Status", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "Success!")
        }
    }
    
    private func handlePurchase() {
        guard let package = selectedPlan.getPackage(from: purchaseManager.offerings) else {
            errorMessage = "Product not available."
            showAlert = true
            return
        }
        
        Task {
            do {
                let success = try await purchaseManager.purchase(package: package)
                if success {
                    onPurchase()
                    dismiss()
                }
            } catch {
                errorMessage = error.localizedDescription
                showAlert = true
            }
        }
    }
    
    private func handleRestore() {
        Task {
            do {
                try await purchaseManager.restorePurchases()
                if purchaseManager.isSubscribed {
                    errorMessage = "Purchases restored successfully!"
                    showAlert = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        dismiss()
                    }
                } else {
                    errorMessage = "No active subscriptions found."
                    showAlert = true
                }
            } catch {
                errorMessage = error.localizedDescription
                showAlert = true
            }
        }
    }
}

struct BenefitRow: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color(hex: "2f7f33").opacity(0.2))
                .frame(width: 32, height: 32)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: "2f7f33"))
                )
            
            Text(text)
                .font(.spaceGrotesk(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
        }
    }
}

struct LinkText: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.spaceGrotesk(size: 11, weight: .medium))
            .foregroundColor(Color(hex: "94a3b8"))
    }
}

struct PlanOptionView: View {
    let type: PaywallView.PlanType
    let selected: PaywallView.PlanType
    let offerings: Offerings?
    var badge: String? = nil
    
    var isSelected: Bool { type == selected }
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            HStack(alignment: .center, spacing: 16) {
                // Radio Circle
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color(hex: "2f7f33") : Color.white.opacity(0.2), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if isSelected {
                        Circle()
                            .fill(Color(hex: "2f7f33"))
                            .frame(width: 12, height: 12)
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(type.title)
                        .font(.spaceGrotesk(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    
                    if type == .lifetime {
                        Text("Pay once, own forever")
                            .font(.spaceGrotesk(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(type.getDisplayPrice(from: offerings))
                        .font(.spaceGrotesk(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(type.period)
                        .font(.spaceGrotesk(size: 12))
                        .foregroundColor(.gray)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color(hex: "2f7f33").opacity(0.1) : Color.white.opacity(0.03))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color(hex: "2f7f33") : Color.white.opacity(0.1), lineWidth: isSelected ? 2 : 1)
            )
            
            if let badge = badge {
                Text(badge)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(hex: "2f7f33"))
                    .clipShape(
                        CustomCorner(corners: [.bottomLeft, .topRight], radius: 14)
                    )
                    // Offset to align precisely with the corner
                    .offset(x: 1, y: -1)
            }
        }
    }
}


#Preview {
    PaywallView()
}
