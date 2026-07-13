import SwiftUI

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
            self.shadow(color: PB.Section.electricBlue.opacity(0.45), radius: 18, y: 0)
        case .goldGlow:
            self.shadow(color: PB.Gold.g500.opacity(0.45), radius: 18, y: 0)
        case .violetGlow:
            self.shadow(color: PB.Section.bibleViolet.opacity(0.45), radius: 18, y: 0)
        case .emeraldGlow:
            self.shadow(color: PB.Section.journeyEmerald.opacity(0.45), radius: 18, y: 0)
        case .orangeGlow:
            self.shadow(color: PB.Section.goalOrange.opacity(0.45), radius: 18, y: 0)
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
    var gradient: LinearGradient = PB.Gradient.home
    var glow: PBShadowLevel = .glow

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
            .foregroundStyle(.white)
            .padding(.horizontal, PB.Space.s6)
            .padding(.vertical, PB.Space.s4 + 4)
            .frame(minHeight: 56)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
            .pbShadow(glow)
    }
}

struct PBGoldButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
            .foregroundStyle(PB.Section.deepSpaceNavy)
            .padding(.horizontal, PB.Space.s6)
            .padding(.vertical, PB.Space.s4 + 4)
            .frame(minHeight: 56)
            .background(PB.Gradient.premium)
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
            .pbShadow(.goldGlow)
    }
}

struct PBSecondaryButtonStyle: ButtonStyle {
    var tint: Color = PB.Section.electricBlue

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBType.label)
            .foregroundStyle(tint)
            .padding(.horizontal, PB.Space.s6)
            .padding(.vertical, PB.Space.s4)
            .frame(minHeight: 52)
            .background(tint.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: PB.Radius.xl)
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
            ? PB.Gold.g500.opacity(0.45)
            : (accent ?? PB.Section.electricBlue).opacity(0.18)
        return content
            .padding(PB.Space.s4 + 2)
            .background(PB.Section.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: PB.Radius.xl)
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
            PB.Section.deepSpaceNavy.ignoresSafeArea()

            if let imageAsset {
                Image(imageAsset)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.55)
                    .overlay(
                        LinearGradient(
                            colors: [
                                PB.Section.deepSpaceNavy.opacity(0.35),
                                PB.Section.deepSpaceNavy.opacity(0.85)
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
            HStack(alignment: .center, spacing: PB.Space.s4) {
                VStack(alignment: .leading, spacing: PB.Space.s2) {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(PB.Gold.g500)
                        Text("PEPTIDE PASS")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .tracking(1.6)
                            .foregroundStyle(PB.Gold.g500)
                    }

                    Text(title)
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Text.primary)
                        .multilineTextAlignment(.leading)

                    Text(subtitle)
                        .font(PBType.sans(13, relativeTo: .footnote))
                        .foregroundStyle(PB.Text.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }

                Spacer()

                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(PB.Gradient.premium)
                            .frame(width: 54, height: 54)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 20, weight: .heavy))
                            .foregroundStyle(PB.Section.deepSpaceNavy)
                    }

                    Text(cta)
                        .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                        .foregroundStyle(PB.Gold.g500)
                }
            }
            .padding(PB.Space.s4)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xl)
                    .fill(PB.Section.cardDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xl)
                            .stroke(PB.Gold.g500.opacity(0.5), lineWidth: 1.5)
                    )
            )
            .pbShadow(.goldGlow)
        }
        .buttonStyle(.plain)
    }
}
