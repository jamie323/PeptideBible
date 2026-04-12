import SwiftUI

// MARK: - Color Palette

enum PBColors {
    // Primary
    static let deepSpaceNavy = Color(hex: 0x0A1929)
    static let electricBlue = Color(hex: 0x00B4D8)
    static let neonCyan = Color(hex: 0x90E0EF)

    // Premium
    static let moltenGold = Color(hex: 0xFFD700)
    static let goldShimmer = Color(hex: 0xFFC107)

    // Surface
    static let iceWhite = Color(hex: 0xF0F4F8)
    static let cardDark = Color(hex: 0x0F2744)
    static let cardDarkElevated = Color(hex: 0x142F50)

    // Semantic
    static let bioGreen = Color(hex: 0x00C853)
    static let warningAmber = Color(hex: 0xFFAB00)
    static let errorRed = Color(hex: 0xFF1744)

    // Text
    static let textPrimary = Color(hex: 0xE8EDF2)
    static let textSecondary = Color(hex: 0x8DA4BF)
    static let textMuted = Color(hex: 0x5A7A9A)

    // Gradients
    static let headerGradient = LinearGradient(
        colors: [deepSpaceNavy, electricBlue.opacity(0.8)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let premiumGradient = LinearGradient(
        colors: [moltenGold, goldShimmer, moltenGold.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [cardDark, cardDarkElevated],
        startPoint: .top,
        endPoint: .bottom
    )

    static let evidenceGradient = LinearGradient(
        colors: [electricBlue, neonCyan],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Typography

enum PBFont {
    static func rounded(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    // Display
    static let heroTitle = rounded(34, weight: .bold)
    static let screenTitle = rounded(28, weight: .bold)
    static let sectionTitle = rounded(22, weight: .semibold)

    // Body
    static let bodyLarge = rounded(17, weight: .regular)
    static let bodyMedium = rounded(15, weight: .regular)
    static let bodySmall = rounded(13, weight: .regular)

    // Labels
    static let labelLarge = rounded(17, weight: .semibold)
    static let labelMedium = rounded(15, weight: .semibold)
    static let labelSmall = rounded(13, weight: .semibold)
    static let labelMicro = rounded(11, weight: .medium)

    // Numbers
    static let statLarge = rounded(42, weight: .bold)
    static let statMedium = rounded(28, weight: .bold)
    static let statSmall = rounded(20, weight: .semibold)
}

// MARK: - Spacing

enum PBSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius

enum PBRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let pill: CGFloat = 100
}

// MARK: - Shadows

extension View {
    func pbShadow(_ level: PBShadowLevel = .medium) -> some View {
        switch level {
        case .subtle:
            self.shadow(color: .black.opacity(0.15), radius: 4, y: 2)
        case .medium:
            self.shadow(color: .black.opacity(0.25), radius: 8, y: 4)
        case .heavy:
            self.shadow(color: .black.opacity(0.35), radius: 16, y: 8)
        case .glow:
            self.shadow(color: PBColors.electricBlue.opacity(0.3), radius: 12, y: 0)
        case .goldGlow:
            self.shadow(color: PBColors.moltenGold.opacity(0.3), radius: 12, y: 0)
        }
    }
}

enum PBShadowLevel {
    case subtle, medium, heavy, glow, goldGlow
}

// MARK: - Color Extension

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

// MARK: - Button Styles

struct PBPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBFont.labelLarge)
            .foregroundStyle(.white)
            .padding(.horizontal, PBSpacing.lg)
            .padding(.vertical, PBSpacing.md)
            .background(PBColors.electricBlue)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
            .pbShadow(.glow)
    }
}

struct PBGoldButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBFont.labelLarge)
            .foregroundStyle(PBColors.deepSpaceNavy)
            .padding(.horizontal, PBSpacing.lg)
            .padding(.vertical, PBSpacing.md)
            .background(PBColors.premiumGradient)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
            .pbShadow(.goldGlow)
    }
}

struct PBSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBFont.labelMedium)
            .foregroundStyle(PBColors.electricBlue)
            .padding(.horizontal, PBSpacing.lg)
            .padding(.vertical, PBSpacing.md)
            .background(PBColors.electricBlue.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Card Modifier

struct PBCardModifier: ViewModifier {
    var isPremium: Bool = false

    func body(content: Content) -> some View {
        content
            .padding(PBSpacing.md)
            .background(PBColors.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.lg)
                    .stroke(
                        isPremium ? PBColors.moltenGold.opacity(0.3) : PBColors.electricBlue.opacity(0.1),
                        lineWidth: 1
                    )
            )
            .pbShadow(.medium)
    }
}

extension View {
    func pbCard(isPremium: Bool = false) -> some View {
        modifier(PBCardModifier(isPremium: isPremium))
    }
}
