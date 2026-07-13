import SwiftUI

// MARK: - PBCardVariant

enum PBCardVariant {
    case regular, elevated, glass
}

// MARK: - PBCard
// Matches `.pb-card` + `.elev` + `.glass` variants in pb-tokens.css.

struct PBCard<Content: View>: View {
    var variant: PBCardVariant = .regular
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .pbCardStyle(variant)
    }
}

// MARK: - Reusable card styling modifier

extension View {
    func pbCardStyle(_ variant: PBCardVariant = .regular) -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(PB.Space.s4)
            .background(PBCardBackground(variant: variant))
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: PB.Radius.lg, style: .continuous)
                    .stroke(
                        variant == .glass ? PB.Hairline.strong : PB.Hairline.regular,
                        lineWidth: 1
                    )
            )
    }
}

private struct PBCardBackground: View {
    let variant: PBCardVariant

    var body: some View {
        switch variant {
        case .regular:
            PB.Surface.bg3
        case .elevated:
            PB.Surface.bg4
        case .glass:
            ZStack {
                PB.Surface.bg3.opacity(0.70)
                Rectangle().fill(.ultraThinMaterial)
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        PBCard { Text("Regular card").foregroundColor(PB.Text.primary) }
        PBCard(variant: .elevated) { Text("Elevated card").foregroundColor(PB.Text.primary) }
        PBCard(variant: .glass) { Text("Glass card").foregroundColor(PB.Text.primary) }
    }
    .padding()
    .background(PB.Surface.bg1)
    .preferredColorScheme(.dark)
}

// MARK: - Premium Intelligence Components

struct AppLogoHeader: View {
    var title: String = "Peptide Bible"
    var subtitle: String? = nil
    var compact: Bool = false

    var body: some View {
        VStack(spacing: compact ? PB.Space.s2 : PB.Space.s3) {
            logo
            VStack(spacing: 4) {
                Text(title)
                    .font(compact ? PBType.title1 : PBType.display)
                    .tracking(-0.9)
                    .foregroundColor(PB.Text.primary)
                    .multilineTextAlignment(.center)
                if let subtitle {
                    Text(subtitle)
                        .font(PBType.body)
                        .foregroundColor(PB.Text.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var logo: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [PB.Accent.a300.opacity(0.26), PB.Accent.a700.opacity(0.10), .clear],
                        center: .center,
                        startRadius: 8,
                        endRadius: compact ? 58 : 78
                    )
                )
                .frame(width: compact ? 86 : 118, height: compact ? 86 : 118)
            Circle()
                .stroke(PB.Accent.a300.opacity(0.36), lineWidth: 1)
                .frame(width: compact ? 72 : 98, height: compact ? 72 : 98)
            Image("HeroWelcome")
                .resizable()
                .scaledToFill()
                .frame(width: compact ? 62 : 86, height: compact ? 62 : 86)
                .clipShape(RoundedRectangle(cornerRadius: compact ? 16 : 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: compact ? 16 : 22, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
            Image(systemName: "sparkle")
                .font(.system(size: compact ? 12 : 16, weight: .bold))
                .foregroundColor(PB.Gold.g500)
                .offset(x: compact ? 28 : 38, y: compact ? -24 : -34)
        }
        .shadow(color: PB.Accent.a500.opacity(0.32), radius: compact ? 18 : 28)
        .accessibilityHidden(true)
    }
}

struct AnimatedWelcome<Content: View>: View {
    @State private var pulse = false
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            Circle()
                .stroke(PB.Accent.a300.opacity(pulse ? 0.20 : 0.08), lineWidth: 1)
                .scaleEffect(pulse ? 1.12 : 0.88)
                .blur(radius: 0.5)
            Circle()
                .fill(PB.Accent.a500.opacity(pulse ? 0.12 : 0.05))
                .blur(radius: 24)
            content()
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

struct PrimaryActionCard: View {
    let title: String
    var subtitle: String? = nil
    let icon: String
    var accent: Color = PB.Accent.a300
    var locked: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: PB.Space.s3) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(accent)
                    .frame(width: 48, height: 48)
                    .background(Circle().fill(accent.opacity(0.15)))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(PBType.title3)
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(1)
                    if let subtitle {
                        Text(subtitle)
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 8)
                Image(systemName: locked ? "lock.fill" : "arrow.up.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(locked ? PB.Gold.g500 : accent)
            }
            .padding(PB.Space.s4)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.13), PB.Surface.bg3],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                            .stroke(accent.opacity(0.30), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct SelectableCard: View {
    let title: String
    var subtitle: String? = nil
    let icon: String
    let isSelected: Bool
    var accent: Color = PB.Accent.a300
    var minHeight: CGFloat = 116
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                HStack(alignment: .top) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(isSelected ? 0.95 : 0.22))
                            .frame(width: 62, height: 62)
                            .shadow(color: accent.opacity(isSelected ? 0.45 : 0.18), radius: isSelected ? 18 : 8)
                        Circle()
                            .stroke(Color.white.opacity(isSelected ? 0.32 : 0.12), lineWidth: 1)
                            .frame(width: 62, height: 62)
                        Image(systemName: icon)
                            .font(.system(size: 29, weight: .heavy))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundColor(isSelected ? PB.Surface.bg0 : accent)
                    }
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(PB.Semantic.ok)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                Text(title)
                    .font(PBType.title3)
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(2)
                if let subtitle {
                    Text(subtitle)
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(3)
                }
            }
            .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .topLeading)
            .padding(PB.Space.s4)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isSelected
                                ? [accent.opacity(0.30), PB.Surface.bg4]
                                : [PB.Surface.bg3, accent.opacity(0.055)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        Circle()
                            .fill(accent.opacity(isSelected ? 0.20 : 0.08))
                            .frame(width: 118, height: 118)
                            .offset(x: 54, y: 52)
                            .blur(radius: 2),
                        alignment: .bottomTrailing
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                            .stroke(isSelected ? accent.opacity(0.78) : accent.opacity(0.22), lineWidth: isSelected ? 2 : 1)
                    )
                    .shadow(color: isSelected ? accent.opacity(0.22) : .clear, radius: 18)
            )
            .scaleEffect(isSelected ? 1.015 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

struct OnboardingStep<Content: View>: View {
    let step: Int
    let label: String
    let title: String
    var subtitle: String? = nil
    var onBack: () -> Void = {}
    var onSkip: (() -> Void)? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: step, total: 11, label: label, onBack: onBack, onSkip: onSkip)
            ScrollView {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    VStack(alignment: .leading, spacing: PB.Space.s2) {
                        Text(title)
                            .font(PBType.title1)
                            .tracking(-0.75)
                            .foregroundColor(PB.Text.primary)
                            .lineSpacing(1)
                        if let subtitle {
                            Text(subtitle)
                                .font(PBType.body)
                                .foregroundColor(PB.Text.secondary)
                                .lineLimit(2)
                        }
                    }
                    content()
                }
                .padding(.horizontal, PB.Space.s5)
                .padding(.top, PB.Space.s3)
                .padding(.bottom, 140)
            }
            .scrollIndicators(.hidden)
        }
    }
}

struct EvidenceBadge: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: PB.Space.s2) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 48, height: 48)
                .background(Circle().fill(color.opacity(0.14)))
            Text(title)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(color.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(color.opacity(0.28), lineWidth: 1))
        )
    }
}

struct SectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .center) {
            Text(title)
                .font(PBType.title2)
                .tracking(-0.4)
                .foregroundColor(PB.Text.primary)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(PBType.label)
                    .foregroundColor(PB.Accent.a300)
                    .buttonStyle(.plain)
            }
        }
    }
}

struct FrontierSignalCard: View {
    let title: String
    var subtitle: String? = nil
    var score: String? = nil
    var icon: String = "scope"
    var accent: Color = PB.Accent.a300
    var action: (() -> Void)? = nil

    var body: some View {
        Group {
            if let action {
                Button(action: action) { content }
                    .buttonStyle(.plain)
            } else {
                content
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(accent)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(accent.opacity(0.14)))
                Spacer()
                if let score {
                    Text(score)
                        .pbMicro(color: accent)
                        .padding(.horizontal, 8)
                        .frame(height: 24)
                        .background(Capsule().fill(accent.opacity(0.12)))
                }
            }
            Text(title)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
                .lineLimit(2)
            if let subtitle {
                Text(subtitle)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [accent.opacity(0.12), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous).stroke(accent.opacity(0.28), lineWidth: 1))
        )
    }
}

struct SignalSweepView: View {
    @State private var spin = false
    var accent: Color = PB.Accent.a300

    var body: some View {
        ZStack {
            ForEach([0.35, 0.62, 0.88], id: \.self) { scale in
                Circle()
                    .stroke(accent.opacity(0.16), lineWidth: 1)
                    .scaleEffect(scale)
            }
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [accent.opacity(0.52), accent.opacity(0.10), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 2)
                .rotationEffect(.degrees(spin ? 360 : 0), anchor: .bottom)
                .offset(y: -50)
            Circle()
                .fill(PB.Gold.g500)
                .frame(width: 7, height: 7)
                .offset(x: 36, y: -24)
                .shadow(color: PB.Gold.g500, radius: 10)
        }
        .frame(width: 132, height: 132)
        .background(Circle().fill(accent.opacity(0.06)))
        .clipShape(Circle())
        .onAppear {
            withAnimation(.linear(duration: 3.4).repeatForever(autoreverses: false)) {
                spin = true
            }
        }
    }
}

// MARK: - Pokédex-Inspired Intelligence Components

enum PBRarity: String {
    case common = "Common"
    case uncommon = "Uncommon"
    case rare = "Rare"
    case legendary = "Legendary"
    case watch = "Watch"
    case caution = "Caution"

    var color: Color {
        switch self {
        case .common: PB.Text.tertiary
        case .uncommon: PB.Semantic.ok
        case .rare: PB.Accent.a300
        case .legendary: PB.Gold.g500
        case .watch: PB.Semantic.warn
        case .caution: PB.Semantic.err
        }
    }

    var stars: Int {
        switch self {
        case .common: 1
        case .uncommon: 2
        case .rare: 3
        case .legendary: 4
        case .watch, .caution: 0
        }
    }

    var shortLabel: String {
        switch self {
        case .common: "Research"
        case .uncommon: "B-Tier"
        case .rare: "A-Tier"
        case .legendary: "S-Tier"
        case .watch: "Watchlist"
        case .caution: "Caution"
        }
    }
}

extension PeptideDisplayClass {
    var accentColor: Color {
        switch self {
        case .metabolic: Color(hex: 0x62D7F5)
        case .repair: Color(hex: 0x64D98B)
        case .skin: Color(hex: 0xF0A7D8)
        case .sleep: Color(hex: 0x8A7CFF)
        case .cognitive: PB.Section.electricBlue
        case .hormonal: Color(hex: 0xC68DFF)
        case .immune: PB.Semantic.ok
        case .mitochondrial: Color(hex: 0xF4C95D)
        case .frontier: PB.Gold.g500
        case .caution: PB.Semantic.err
        }
    }

    var shortPurposeLabel: String {
        switch self {
        case .metabolic: "Weight / metabolic"
        case .repair: "Repair / recovery"
        case .skin: "Skin / hair"
        case .sleep: "Sleep"
        case .cognitive: "Cognitive"
        case .hormonal: "Hormonal"
        case .immune: "Immune"
        case .mitochondrial: "Mitochondrial"
        case .frontier: "Frontier"
        case .caution: "Caution"
        }
    }
}

extension PeptideCategory {
    var accentColor: Color {
        switch self {
        case .weightLoss: Color(hex: 0x62D7F5)
        case .recovery: Color(hex: 0x64D98B)
        case .skinHair: Color(hex: 0xF0A7D8)
        case .sleep: Color(hex: 0x8A7CFF)
        case .cognitive: PB.Section.electricBlue
        case .muscleGrowth: Color(hex: 0xC68DFF)
        case .sexualHealth: Color(hex: 0xFF7DAA)
        case .moodAnxiety: Color(hex: 0xF4C95D)
        case .longevity: Color(hex: 0x7CE7C8)
        case .antiAging: Color(hex: 0x9FD7FF)
        case .immune: PB.Semantic.ok
        case .experimental: PB.Gold.g500
        }
    }
}

extension Peptide {
    var pbRarity: PBRarity {
        if verificationStatus == .blocked { return .caution }
        if verificationStatus == .draft { return .watch }
        if evidenceScore >= 85 || developmentStage == .approved || developmentStage == .phase3 { return .legendary }
        if evidenceScore >= 65 { return .rare }
        if evidenceScore >= 40 { return .uncommon }
        return .common
    }

    var pbDexNumber: String {
        PeptideDexNumber.label(for: slug)
    }

    var pbHypeScore: Int {
        PeptideRankingEngine.hypeScore(for: self)
    }
}

struct PBRarityBadge: View {
    let rarity: PBRarity
    var showStars = true

    var body: some View {
        HStack(spacing: 5) {
            if showStars && rarity.stars > 0 {
                ForEach(0..<rarity.stars, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.system(size: 8, weight: .black))
                }
            }
            Text(rarity.shortLabel)
                .font(PBType.mono(9, weight: .heavy))
                .tracking(0.8)
        }
        .foregroundColor(rarity == .legendary ? PB.Surface.bg0 : rarity.color)
        .padding(.horizontal, 8)
        .frame(height: 24)
        .background(
            Capsule()
                .fill(rarity == .legendary ? rarity.color : rarity.color.opacity(0.13))
                .overlay(Capsule().stroke(rarity.color.opacity(0.38), lineWidth: 1))
        )
    }
}

struct PeptideOrb: View {
    let peptide: Peptide
    var size: CGFloat = 54

    var body: some View {
        let accent = peptide.category.accentColor
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent.opacity(0.92), PB.Surface.bg4, PB.Surface.bg0],
                        center: .topLeading,
                        startRadius: 4,
                        endRadius: size
                    )
                )
            Circle()
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
            Image(systemName: peptide.category.icon)
                .font(.system(size: size * 0.42, weight: .heavy))
                .symbolRenderingMode(.hierarchical)
                .foregroundColor(accent)
            Circle()
                .fill(Color.white.opacity(0.26))
                .frame(width: size * 0.20, height: size * 0.20)
                .offset(x: -size * 0.18, y: -size * 0.20)
        }
        .frame(width: size, height: size)
        .shadow(color: accent.opacity(0.30), radius: 12)
        .accessibilityHidden(true)
    }
}

struct PeptideSignalCard: View {
    let peptide: Peptide
    var signal: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        Group {
            if let action {
                Button(action: action) { content }
                    .buttonStyle(.plain)
            } else {
                content
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack(alignment: .center) {
                PBRarityBadge(rarity: peptide.pbRarity)
                Spacer()
                Text(signal ?? peptide.pbDexNumber)
                    .font(PBType.mono(11, weight: .semibold))
                    .foregroundColor(signal == nil ? PB.Text.tertiary : peptide.pbRarity.color)
            }

            HStack(alignment: .center, spacing: PB.Space.s3) {
                PeptideOrb(peptide: peptide, size: 62)
                VStack(alignment: .leading, spacing: 4) {
                    Text(peptide.name)
                        .font(PBType.title3)
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.76)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(peptide.category.rawValue) • \(peptide.peptideClass.shortPurposeLabel)")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            HStack(spacing: 6) {
                stat("Evidence", value: peptide.verificationStatus == .draft ? "?" : "\(peptide.evidenceScore)", color: peptide.pbRarity.color)
                stat("Attention", value: "\(peptide.pbHypeScore)", color: PB.Gold.g500)
                stat("Sources", value: "\(peptide.displaySourceCount)", color: PB.Accent.a300)
            }
        }
        .padding(PB.Space.s3)
        .frame(maxWidth: .infinity, minHeight: 168, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [peptide.pbRarity.color.opacity(0.18), PB.Surface.bg3, PB.Surface.bg0.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(peptide.pbRarity == .legendary || peptide.pbRarity == .rare ? 0.11 : 0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .stroke(peptide.pbRarity.color.opacity(0.42), lineWidth: 1.4)
                )
                .shadow(color: peptide.pbRarity.color.opacity(0.22), radius: 18)
        )
    }

    private func stat(_ label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(PBType.mono(8, weight: .heavy))
                .foregroundColor(PB.Text.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.68)
            Text(value)
                .font(PBType.mono(14, weight: .semibold))
                .foregroundColor(PB.Text.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 7)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xs)
                .fill(Color.white.opacity(0.055))
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: 3)
                }
        )
    }
}
