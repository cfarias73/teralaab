import SwiftUI

// MARK: - Colors
extension Color {
    static let teraPrimary = Color(hex: "2f7f33")
    static let teraBackgroundLight = Color(hex: "f6f8f6")
    static let teraBackgroundDark = Color(hex: "141e15")
    static let teraSurfaceDark = Color(hex: "1c2a1d")
    static let teraBrandDeep = Color(hex: "1B5E20")
    static let teraBrandMedium = Color(hex: "2E7D32")
    
    // Hex initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
// Using "Space Grotesk" if available, otherwise system sans-serif.
extension Font {
    static func spaceGrotesk(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .bold:
            name = "SpaceGrotesk-Bold"
        case .semibold:
            name = "SpaceGrotesk-SemiBold"
        case .medium:
            name = "SpaceGrotesk-Medium"
        case .light:
            name = "SpaceGrotesk-Light"
        default:
            name = "SpaceGrotesk-Regular"
        }
        return Font.custom(name, size: size)
    }
    
    static let teraDisplayLarge = spaceGrotesk(size: 48, weight: .bold)
    static let teraDisplayMedium = spaceGrotesk(size: 32, weight: .semibold)
    static let teraTitle = spaceGrotesk(size: 24, weight: .bold)
    static let teraBody = spaceGrotesk(size: 16, weight: .regular)
    static let teraCaption = spaceGrotesk(size: 12, weight: .light)
    static let teraButton = spaceGrotesk(size: 16, weight: .bold)
}

// MARK: - View Modifiers

struct GlassBlobModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.thinMaterial) // SwiftUI's native glass material
            .background(Color.white.opacity(0.03))
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 10)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
            )
    }
}

struct LiquidGradientBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            LinearGradient(
                colors: [Color.teraBrandDeep, Color.teraBrandMedium],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Decorative blobs could go here
            content
        }
    }
}

extension View {
    func glassCard() -> some View {
        self.modifier(GlassBlobModifier())
    }
    
    func liquidBackground() -> some View {
        self.modifier(LiquidGradientBackground())
    }
}
