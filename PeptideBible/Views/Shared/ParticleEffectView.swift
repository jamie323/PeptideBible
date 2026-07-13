import SwiftUI

struct ParticleEffectView: View {
    let color: Color
    let count: Int

    @State private var particles: [Particle] = []

    init(color: Color = PB.Section.electricBlue, count: Int = 20) {
        self.color = color
        self.count = count
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(color.opacity(particle.opacity))
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .blur(radius: particle.size > 4 ? 1 : 0)
                }
            }
            .onAppear {
                particles = (0..<count).map { _ in
                    Particle(
                        position: CGPoint(
                            x: .random(in: 0...geometry.size.width),
                            y: .random(in: 0...geometry.size.height)
                        ),
                        size: .random(in: 2...6),
                        opacity: .random(in: 0.1...0.5),
                        speed: .random(in: 0.5...2)
                    )
                }
                animateParticles(in: geometry.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func animateParticles(in size: CGSize) {
        for i in particles.indices {
            let duration = Double.random(in: 3...8)
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                particles[i].position = CGPoint(
                    x: .random(in: 0...size.width),
                    y: .random(in: 0...size.height)
                )
                particles[i].opacity = .random(in: 0.1...0.5)
            }
        }
    }
}

struct Particle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat
    var opacity: Double
    var speed: Double
}
