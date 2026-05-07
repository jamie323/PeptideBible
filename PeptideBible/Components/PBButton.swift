import SwiftUI

// MARK: - PBSolidButtonStyle
// Single solid-accent CTA per view. Teal fill, dark-inset text.
// Named "Solid" (not "Primary") to avoid collision with the legacy
// PBPrimaryButtonStyle in Utilities/Theme.swift during migration.

struct PBSolidButtonStyle: ButtonStyle {
    var tone: Tone = .accent

    enum Tone {
        case accent   // teal fill, primary affordance (one per view)
        case gold     // premium / unlock
        case destructive
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBType.title3)
            .foregroundColor(foreground)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .padding(.horizontal, PB.Space.s5)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch tone {
        case .accent:      return PB.Surface.bg0
        case .gold:        return PB.Surface.bg0
        case .destructive: return Color.white
        }
    }

    private var background: Color {
        switch tone {
        case .accent:      return PB.Accent.a500
        case .gold:        return PB.Gold.g500
        case .destructive: return PB.Semantic.err
        }
    }
}

// MARK: - Secondary / ghost button (renamed: avoid legacy collision)

struct PBOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(PBType.title3)
            .foregroundColor(PB.Accent.a300)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .padding(.horizontal, PB.Space.s5)
            .background(PB.Accent.bg)
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous)
                    .stroke(PB.Accent.a500.opacity(0.30), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Sticky glass CTA container
// Use at the bottom of a screen. Enforces 28pt bottom inset and provides a
// translucent blurred surface so the scrolling content fades underneath.

struct PBStickyBottomCTA<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            content()
                .padding(.horizontal, PB.Space.s5)
                .padding(.top, PB.Space.s4)
                .padding(.bottom, PB.SafeArea.ctaBottomInset)
        }
        .background(
            ZStack {
                PB.Surface.bg1.opacity(0.85)
                Rectangle().fill(.ultraThinMaterial)
            }
            .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(PB.Hairline.regular)
                .frame(height: 1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

#Preview {
    VStack(spacing: PB.Space.s4) {
        Button("Add to my stack") {}.buttonStyle(PBSolidButtonStyle(tone: .accent))
        Button("Unlock Bible Pass") {}.buttonStyle(PBSolidButtonStyle(tone: .gold))
        Button("Remove from stack") {}.buttonStyle(PBSolidButtonStyle(tone: .destructive))
        Button("Read full profile") {}.buttonStyle(PBOutlineButtonStyle())
    }
    .padding()
    .background(PB.Surface.bg1)
    .preferredColorScheme(.dark)
}
