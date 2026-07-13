import SwiftUI

struct MoleculeAnimationView: View {
    let particleCount: Int
    let radius: CGFloat
    let color: Color

    @State private var rotation: Double = 0

    init(particleCount: Int = 8, radius: CGFloat = 50, color: Color = PB.Section.electricBlue) {
        self.particleCount = particleCount
        self.radius = radius
        self.color = color
    }

    var body: some View {
        ZStack {
            // Orbiting particles
            ForEach(0..<particleCount, id: \.self) { i in
                particleCircle(index: i)
            }

            // Center node
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
                .shadow(color: color.opacity(0.5), radius: 8)
        }
        .frame(width: radius * 2 + 20, height: radius * 2 + 20)
        .onAppear {
            withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
                rotation = .pi * 2
            }
        }
    }

    private func particleCircle(index i: Int) -> some View {
        let angle = (Double(i) / Double(particleCount)) * .pi * 2 + rotation
        let opacity = 0.4 + 0.6 * Double(i) / Double(particleCount)
        let xOffset = radius * cos(angle)
        let yOffset = radius * sin(angle)
        return Circle()
            .fill(color.opacity(opacity))
            .frame(width: 6, height: 6)
            .offset(x: xOffset, y: yOffset)
    }
}

#Preview {
    MoleculeAnimationView()
        .background(PB.Section.deepSpaceNavy)
}
