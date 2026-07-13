import SwiftUI

// Additional shared button styles and modifiers

struct GlowingBorderModifier: ViewModifier {
    let color: Color
    @State private var pulse = false

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: PB.Radius.lg)
                    .stroke(color.opacity(pulse ? 0.6 : 0.2), lineWidth: 2)
            )
            .shadow(color: color.opacity(pulse ? 0.3 : 0.1), radius: pulse ? 12 : 6)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
    }
}

extension View {
    func glowingBorder(_ color: Color = PB.Section.electricBlue) -> some View {
        modifier(GlowingBorderModifier(color: color))
    }
}

// Tag view for categories
struct PBTag: View {
    let text: String
    var color: Color = PB.Section.electricBlue

    var body: some View {
        Text(text)
            .font(PBType.micro)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}
