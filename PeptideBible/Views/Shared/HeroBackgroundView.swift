import SwiftUI

// MARK: - Hero Background
// Animated cosmic/molecular background for Welcome screen and major hero sections.
// Combines a radial gradient, orbital particles, DNA helix strands, and floating sparkles.

struct HeroBackgroundView: View {
    var gradient: LinearGradient = PB.Gradient.hero
    var intensity: Double = 1.0
    /// Optional Asset Catalog image name. If provided, it's drawn behind the
    /// animated layers for a rich, polished backdrop.
    var imageAsset: String? = nil

    @State private var orbitPhase: Double = 0
    @State private var helixPhase: Double = 0
    @State private var pulsePhase: Double = 0

    var body: some View {
        ZStack {
            // Base gradient
            gradient
                .ignoresSafeArea()

            // Optional generated hero image (scaled, tinted down slightly so text reads)
            if let imageAsset {
                Image(imageAsset)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.85)
                    .overlay(
                        LinearGradient(
                            colors: [.black.opacity(0.15), .clear, .black.opacity(0.35)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea()
                    )
            }

            // Radial glow hotspots
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [PB.Section.electricBlue.opacity(0.6 * intensity), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 220
                        )
                    )
                    .frame(width: 440, height: 440)
                    .offset(x: -120, y: -180)
                    .blur(radius: 20)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [PB.Section.bibleMagenta.opacity(0.5 * intensity), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(x: 140, y: 220)
                    .blur(radius: 20)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [PB.Section.neonCyan.opacity(0.35 * intensity), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 180
                        )
                    )
                    .frame(width: 360, height: 360)
                    .offset(x: 100, y: -280)
                    .blur(radius: 20)
            }
            .ignoresSafeArea()

            // Double helix lines (DNA feel)
            TimelineView(.animation) { ctx in
                Canvas { gc, size in
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    drawHelix(gc, size: size, time: t, phaseOffset: 0, color: PB.Section.neonCyan.opacity(0.55))
                    drawHelix(gc, size: size, time: t, phaseOffset: .pi, color: PB.Section.bibleMagenta.opacity(0.45))
                }
            }
            .blendMode(.plusLighter)
            .ignoresSafeArea()

            // Floating particles
            TimelineView(.animation) { ctx in
                Canvas { gc, size in
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    drawParticles(gc, size: size, time: t)
                }
            }
            .blendMode(.plusLighter)
            .ignoresSafeArea()

            // Subtle vignette
            RadialGradient(
                colors: [.clear, .black.opacity(0.55)],
                center: .center,
                startRadius: 200,
                endRadius: 600
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    // Draws a single sinusoidal helix strand
    private func drawHelix(_ gc: GraphicsContext, size: CGSize, time: Double, phaseOffset: Double, color: Color) {
        let midX = size.width / 2
        let amplitude: CGFloat = 120
        let frequency: CGFloat = 0.018
        let step: CGFloat = 6

        var path = Path()
        var first = true
        var y: CGFloat = -20
        while y < size.height + 20 {
            let wave = sin(Double(y) * Double(frequency) + time * 0.6 + phaseOffset)
            let x = midX + amplitude * CGFloat(wave)
            if first {
                path.move(to: CGPoint(x: x, y: y))
                first = false
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
            y += step
        }

        gc.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))

        // Dots along the helix
        var dotY: CGFloat = 0
        while dotY < size.height {
            let wave = sin(Double(dotY) * Double(frequency) + time * 0.6 + phaseOffset)
            let x = midX + amplitude * CGFloat(wave)
            let dotRect = CGRect(x: x - 3, y: dotY - 3, width: 6, height: 6)
            gc.fill(Path(ellipseIn: dotRect), with: .color(color.opacity(0.9)))
            dotY += 42
        }
    }

    private func drawParticles(_ gc: GraphicsContext, size: CGSize, time: Double) {
        let count = 28
        for i in 0..<count {
            let seed = Double(i) * 13.37
            let x = (sin(seed) * 0.5 + 0.5) * size.width
            let baseY = (cos(seed * 1.3) * 0.5 + 0.5) * size.height
            let drift = CGFloat(sin(time * 0.4 + seed) * 30)
            let y = baseY + drift
            let radius = 1.2 + (sin(time + seed) * 0.5 + 0.5) * 2.5
            let alpha = 0.35 + (sin(time * 0.8 + seed) * 0.5 + 0.5) * 0.55

            let colorChoice: Color
            switch i % 3 {
            case 0: colorChoice = PB.Section.neonCyan
            case 1: colorChoice = PB.Section.bibleMagenta
            default: colorChoice = PB.Gold.g500
            }

            let rect = CGRect(x: x - CGFloat(radius), y: y - CGFloat(radius), width: CGFloat(radius * 2), height: CGFloat(radius * 2))
            gc.fill(Path(ellipseIn: rect), with: .color(colorChoice.opacity(alpha)))
        }
    }
}

// Simplified static variant (for previews/cards where animation is overkill)
struct HeroStaticGradient: View {
    var gradient: LinearGradient = PB.Gradient.hero

    var body: some View {
        ZStack {
            gradient.ignoresSafeArea()
            Circle()
                .fill(PB.Section.electricBlue.opacity(0.45))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: -80, y: -200)
            Circle()
                .fill(PB.Section.bibleMagenta.opacity(0.4))
                .frame(width: 260, height: 260)
                .blur(radius: 60)
                .offset(x: 100, y: 180)
        }
    }
}

#Preview {
    HeroBackgroundView()
}
