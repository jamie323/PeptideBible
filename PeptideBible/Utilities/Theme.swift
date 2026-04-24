import SwiftUI

// MARK: - Color Palette

enum PBColors {
    // Primary
    static let deepSpaceNavy = Color(hex: 0x0A1929)
    static let midnightPurple = Color(hex: 0x1A0F3D)
    static let electricBlue = Color(hex: 0x00B4D8)
    static let neonCyan = Color(hex: 0x90E0EF)

    // Premium
    static let moltenGold = Color(hex: 0xFFD700)
    static let goldShimmer = Color(hex: 0xFFC107)
    static let goldDeep = Color(hex: 0xB8860B)

    // Per-section accents (gives each tab its own identity)
    static let bibleViolet = Color(hex: 0x9B5DE5)      // Encyclopedia
    static let bibleMagenta = Color(hex: 0xF15BB5)     // Encyclopedia gradient pair
    static let journeyEmerald = Color(hex: 0x00C896)   // Journey
    static let journeyLime = Color(hex: 0xA1E887)      // Journey pair
    static let goalOrange = Color(hex: 0xFF6B35)       // Goal search
    static let goalCoral = Color(hex: 0xFF9F1C)        // Goal search pair
    static let homeAzure = Color(hex: 0x3A86FF)        // Home
    static let homeTeal = Color(hex: 0x06D6A0)         // Home pair

    // Surface
    static let iceWhite = Color(hex: 0xF0F4F8)
    static let cardDark = Color(hex: 0x0F2744)
    static let cardDarkElevated = Color(hex: 0x142F50)
    static let cardVioletTint = Color(hex: 0x1F1140)
    static let cardEmeraldTint = Color(hex: 0x0A2A24)
    static let cardOrangeTint = Color(hex: 0x2E1710)

    // Semantic
    static let bioGreen = Color(hex: 0x00C853)
    static let warningAmber = Color(hex: 0xFFAB00)
    static let errorRed = Color(hex: 0xFF1744)

    // Text
    static let textPrimary = Color(hex: 0xF5F9FF)
    static let textSecondary = Color(hex: 0xB8CADF)
    static let textMuted = Color(hex: 0x7A96B5)

    // Gradients
    static let headerGradient = LinearGradient(
        colors: [deepSpaceNavy, electricBlue.opacity(0.8)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let heroGradient = LinearGradient(
        colors: [midnightPurple, bibleViolet, electricBlue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let premiumGradient = LinearGradient(
        colors: [moltenGold, goldShimmer, moltenGold.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let premiumGradientDeep = LinearGradient(
        colors: [goldDeep, moltenGold, goldShimmer],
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

    static let bibleGradient = LinearGradient(
        colors: [bibleViolet, bibleMagenta],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let journeyGradient = LinearGradient(
        colors: [journeyEmerald, journeyLime],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let goalGradient = LinearGradient(
        colors: [goalOrange, goalCoral],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let homeGradient = LinearGradient(
        colors: [deepSpaceNavy, Color(hex: 0x174564), homeTeal.opacity(0.92)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let secretLabGradient = LinearGradient(
        colors: [midnightPurple, deepSpaceNavy, goldDeep.opacity(0.3)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Typography
// All sizes bumped ~1.5x for readability. Uses SF Pro Rounded for a friendly, game-y feel.

enum PBFont {
    static func rounded(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    // Display — massive, dramatic
    static let heroTitle = rounded(52, weight: .heavy)       // was 34
    static let screenTitle = rounded(40, weight: .bold)      // was 28
    static let sectionTitle = rounded(30, weight: .bold)     // was 22

    // Body — much easier to read
    static let bodyLarge = rounded(22, weight: .regular)     // was 17
    static let bodyMedium = rounded(19, weight: .regular)    // was 15
    static let bodySmall = rounded(16, weight: .regular)     // was 13

    // Labels
    static let labelLarge = rounded(22, weight: .semibold)   // was 17
    static let labelMedium = rounded(19, weight: .semibold)  // was 15
    static let labelSmall = rounded(16, weight: .semibold)   // was 13
    static let labelMicro = rounded(13, weight: .medium)     // was 11

    // Numbers
    static let statLarge = rounded(60, weight: .heavy)       // was 42
    static let statMedium = rounded(40, weight: .bold)       // was 28
    static let statSmall = rounded(28, weight: .bold)        // was 20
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
    static let lg: CGFloat = 18
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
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
            self.shadow(color: PBColors.electricBlue.opacity(0.45), radius: 18, y: 0)
        case .goldGlow:
            self.shadow(color: PBColors.moltenGold.opacity(0.45), radius: 18, y: 0)
        case .violetGlow:
            self.shadow(color: PBColors.bibleViolet.opacity(0.45), radius: 18, y: 0)
        case .emeraldGlow:
            self.shadow(color: PBColors.journeyEmerald.opacity(0.45), radius: 18, y: 0)
        case .orangeGlow:
            self.shadow(color: PBColors.goalOrange.opacity(0.45), radius: 18, y: 0)
        }
    }
}

enum PBShadowLevel {
    case subtle, medium, heavy, glow, goldGlow, violetGlow, emeraldGlow, orangeGlow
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
    var gradient: LinearGradient = PBColors.homeGradient
    var glow: PBShadowLevel = .glow

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBFont.labelLarge)
            .foregroundStyle(.white)
            .padding(.horizontal, PBSpacing.lg)
            .padding(.vertical, PBSpacing.md + 4)
            .frame(minHeight: 56)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
            .pbShadow(glow)
    }
}

struct PBGoldButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBFont.labelLarge)
            .foregroundStyle(PBColors.deepSpaceNavy)
            .padding(.horizontal, PBSpacing.lg)
            .padding(.vertical, PBSpacing.md + 4)
            .frame(minHeight: 56)
            .background(PBColors.premiumGradient)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
            .pbShadow(.goldGlow)
    }
}

struct PBSecondaryButtonStyle: ButtonStyle {
    var tint: Color = PBColors.electricBlue

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBFont.labelMedium)
            .foregroundStyle(tint)
            .padding(.horizontal, PBSpacing.lg)
            .padding(.vertical, PBSpacing.md)
            .frame(minHeight: 52)
            .background(tint.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.xl)
                    .stroke(tint.opacity(0.4), lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Card Modifier

struct PBCardModifier: ViewModifier {
    var isPremium: Bool = false
    var accent: Color? = nil

    func body(content: Content) -> some View {
        let strokeColor: Color = isPremium
            ? PBColors.moltenGold.opacity(0.45)
            : (accent ?? PBColors.electricBlue).opacity(0.18)
        return content
            .padding(PBSpacing.md + 2)
            .background(PBColors.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.xl)
                    .stroke(strokeColor, lineWidth: 1.5)
            )
            .pbShadow(.medium)
    }
}

extension View {
    func pbCard(isPremium: Bool = false, accent: Color? = nil) -> some View {
        modifier(PBCardModifier(isPremium: isPremium, accent: accent))
    }
}

// MARK: - Section Background

struct PBSectionBackground: ViewModifier {
    var gradient: LinearGradient
    var imageAsset: String? = nil

    func body(content: Content) -> some View {
        ZStack {
            PBColors.deepSpaceNavy.ignoresSafeArea()

            if let imageAsset {
                Image(imageAsset)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.55)
                    .overlay(
                        LinearGradient(
                            colors: [
                                PBColors.deepSpaceNavy.opacity(0.35),
                                PBColors.deepSpaceNavy.opacity(0.85)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea()
                    )
                    .blur(radius: 2)
            }

            gradient
                .opacity(imageAsset == nil ? 0.18 : 0.08)
                .ignoresSafeArea()

            content
        }
    }
}

extension View {
    func pbSectionBackground(_ gradient: LinearGradient, imageAsset: String? = nil) -> some View {
        modifier(PBSectionBackground(gradient: gradient, imageAsset: imageAsset))
    }
}

// MARK: - Premium Teaser Banner

struct PremiumTeaserBanner: View {
    let title: String
    let subtitle: String
    let cta: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: PBSpacing.md) {
                VStack(alignment: .leading, spacing: PBSpacing.sm) {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(PBColors.moltenGold)
                        Text("BIBLE PASS")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .tracking(1.6)
                            .foregroundStyle(PBColors.moltenGold)
                    }

                    Text(title)
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)
                        .multilineTextAlignment(.leading)

                    Text(subtitle)
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }

                Spacer()

                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(PBColors.premiumGradient)
                            .frame(width: 54, height: 54)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 20, weight: .heavy))
                            .foregroundStyle(PBColors.deepSpaceNavy)
                    }

                    Text(cta)
                        .font(PBFont.labelSmall)
                        .foregroundStyle(PBColors.moltenGold)
                }
            }
            .padding(PBSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: PBRadius.xl)
                    .fill(PBColors.cardDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: PBRadius.xl)
                            .stroke(PBColors.moltenGold.opacity(0.5), lineWidth: 1.5)
                    )
            )
            .pbShadow(.goldGlow)
        }
        .buttonStyle(.plain)
    }
}
