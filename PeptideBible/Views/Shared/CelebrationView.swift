import SwiftUI
import Combine

// MARK: - Celebration Event
// Declarative events that trigger the celebration overlay. Each event picks the
// right intensity, color, emoji, and message so the firing site stays a one-liner.

enum CelebrationEvent: String {
    case firstDose           // User logged their first-ever dose
    case firstStackAdd       // Added their first active peptide
    case firstSiteRotation   // Used a new injection site for the first time
    case firstBookmark       // Bookmarked first goal match (unused; kept for future)
    case streak3             // 3-day streak hit
    case streak7             // 7-day streak hit (big)
    case streak30            // 30-day streak hit (huge)
    case streak100           // 100-day legendary
    case firstMetricLog      // First time logging health metrics
    case onboardingComplete  // Finished onboarding
    case subscribed          // Became a Bible Pass member

    var title: String {
        switch self {
        case .firstDose: "FIRST DOSE LOGGED"
        case .firstStackAdd: "STACK STARTED"
        case .firstSiteRotation: "SITE LOGGED"
        case .firstBookmark: "SAVED"
        case .streak3: "3-DAY STREAK"
        case .streak7: "ONE WEEK STRONG"
        case .streak30: "30-DAY LEGEND"
        case .streak100: "100 DAYS — LEGENDARY"
        case .firstMetricLog: "FIRST CHECK-IN"
        case .onboardingComplete: "WELCOME TO THE BIBLE"
        case .subscribed: "BIBLE PASS UNLOCKED"
        }
    }

    var subtitle: String {
        switch self {
        case .firstDose: "You're on the board. Let's keep the chain alive."
        case .firstStackAdd: "Your protocol is live. Time to track it."
        case .firstSiteRotation: "Rotation tracked — healthier tissue ahead."
        case .firstBookmark: "Added to your list."
        case .streak3: "Three in a row — momentum is real."
        case .streak7: "Seven days locked in. You're building a habit."
        case .streak30: "Thirty days. This is who you are now."
        case .streak100: "Elite territory. One in a thousand."
        case .firstMetricLog: "Tracking outcomes is the secret to results."
        case .onboardingComplete: "You have access to 3 free peptides."
        case .subscribed: "\(PeptideCatalog.shippedCount) curated peptides, Secret Lab, full tracker."
        }
    }

    var emoji: String {
        switch self {
        case .firstDose, .firstSiteRotation, .firstMetricLog: "💉"
        case .firstStackAdd: "🎯"
        case .firstBookmark: "⭐"
        case .streak3: "🔥"
        case .streak7: "🚀"
        case .streak30: "👑"
        case .streak100: "💎"
        case .onboardingComplete: "📖"
        case .subscribed: "🔓"
        }
    }

    var style: CelebrationStyle {
        switch self {
        case .firstDose, .firstSiteRotation, .firstBookmark, .firstMetricLog:
            return .stars
        case .firstStackAdd, .streak3, .onboardingComplete:
            return .confetti
        case .streak7, .subscribed:
            return .fireworks
        case .streak30, .streak100:
            return .fireworksBig
        }
    }

    var primaryColor: Color {
        switch self {
        case .firstDose, .firstStackAdd, .streak3: PBColors.journeyEmerald
        case .firstSiteRotation, .firstMetricLog: PBColors.electricBlue
        case .streak7, .streak30, .streak100, .subscribed: PBColors.moltenGold
        case .firstBookmark: PBColors.goalOrange
        case .onboardingComplete: PBColors.bibleViolet
        }
    }
}

enum CelebrationStyle {
    case stars        // twinkling star burst — smaller
    case confetti     // multi-color confetti fall
    case fireworks    // centered fireworks burst
    case fireworksBig // huge fireworks + confetti rain
}

// MARK: - Celebration Manager
// Global @Observable that views subscribe to. Anywhere in the app can call
// `CelebrationManager.shared.trigger(.firstDose)` to fire an overlay.

@Observable
final class CelebrationManager {
    static let shared = CelebrationManager()
    private init() {}

    /// Current event being shown. `nil` when idle.
    var currentEvent: CelebrationEvent?

    /// Monotonically-incremented id so the overlay can reset its animation state
    /// if the same event fires twice in a row.
    var eventID: Int = 0

    func trigger(_ event: CelebrationEvent) {
        // De-dupe per lifetime — use UserDefaults for "first-time" events so they
        // only fire once ever per install.
        if isFirstTimeEvent(event) {
            let key = "celebrated.\(event.rawValue)"
            if UserDefaults.standard.bool(forKey: key) { return }
            UserDefaults.standard.set(true, forKey: key)
        }

        eventID += 1
        currentEvent = event

        // Auto-dismiss after animation completes.
        let duration: TimeInterval
        switch event.style {
        case .stars: duration = 2.4
        case .confetti: duration = 3.0
        case .fireworks: duration = 3.4
        case .fireworksBig: duration = 4.2
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self, eventID = self.eventID] in
            guard let self, self.eventID == eventID else { return }
            self.currentEvent = nil
        }
    }

    func dismiss() { currentEvent = nil }

    private func isFirstTimeEvent(_ event: CelebrationEvent) -> Bool {
        switch event {
        case .firstDose, .firstStackAdd, .firstSiteRotation, .firstBookmark,
             .firstMetricLog, .onboardingComplete, .subscribed:
            return true
        case .streak3, .streak7, .streak30, .streak100:
            return false // streaks always celebrate their own dedupe via internal logic
        }
    }
}

// MARK: - Celebration Root Overlay
// Add this once at the top level (ContentView). Listens to the shared manager
// and renders the right animation when `currentEvent` is non-nil.

struct CelebrationRootOverlay: View {
    var manager = CelebrationManager.shared

    var body: some View {
        ZStack {
            if let event = manager.currentEvent {
                CelebrationView(event: event)
                    .id(manager.eventID) // reset animation state on re-trigger
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }
        }
        .animation(.easeOut(duration: 0.25), value: manager.currentEvent)
    }
}

// MARK: - Celebration View (per-event)

struct CelebrationView: View {
    let event: CelebrationEvent

    @State private var labelScale: CGFloat = 0.3
    @State private var labelOpacity: Double = 0
    @State private var labelOffset: CGFloat = 20

    var body: some View {
        ZStack {
            // Darken the background slightly
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            // Particles / stars / fireworks layer
            Group {
                switch event.style {
                case .stars: StarsBurstView(color: event.primaryColor)
                case .confetti: ConfettiView(primary: event.primaryColor)
                case .fireworks:
                    ZStack {
                        FireworksView(color: event.primaryColor, bursts: 3)
                        ConfettiView(primary: event.primaryColor, density: 0.6)
                    }
                case .fireworksBig:
                    ZStack {
                        FireworksView(color: PBColors.moltenGold, bursts: 6)
                        FireworksView(color: event.primaryColor, bursts: 4)
                        ConfettiView(primary: event.primaryColor, density: 1)
                    }
                }
            }

            // Message card
            VStack(spacing: PBSpacing.sm) {
                Text(event.emoji)
                    .font(.system(size: 80))
                    .shadow(color: event.primaryColor.opacity(0.7), radius: 20)

                Text(event.title)
                    .font(PBFont.rounded(28, weight: .heavy))
                    .tracking(2)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .shadow(color: event.primaryColor.opacity(0.8), radius: 12)

                Text(event.subtitle)
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(Color.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, PBSpacing.xl)
            .padding(.vertical, PBSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: PBRadius.xxl)
                    .fill(PBColors.deepSpaceNavy.opacity(0.85))
                    .overlay(
                        RoundedRectangle(cornerRadius: PBRadius.xxl)
                            .stroke(event.primaryColor.opacity(0.7), lineWidth: 2)
                    )
            )
            .shadow(color: event.primaryColor.opacity(0.5), radius: 30)
            .scaleEffect(labelScale)
            .opacity(labelOpacity)
            .offset(y: labelOffset)
            .padding(.horizontal, PBSpacing.xl)
        }
        .onAppear {
            // Haptic punch
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)

            withAnimation(.spring(response: 0.55, dampingFraction: 0.65)) {
                labelScale = 1
                labelOpacity = 1
                labelOffset = 0
            }
        }
    }
}

// MARK: - Stars Burst

private struct StarsBurstView: View {
    let color: Color
    @State private var animating = false

    var body: some View {
        TimelineView(.animation) { ctx in
            Canvas { gc, size in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let startTime = ctx.date.timeIntervalSinceReferenceDate

                for i in 0..<40 {
                    let seed = Double(i)
                    let angle = (seed / 40) * .pi * 2
                    let progress = min(1.0, (t.truncatingRemainder(dividingBy: 2.4)) / 2.4)
                    let distance = progress * 320 * (0.7 + (sin(seed * 3.7) * 0.5 + 0.5) * 0.6)
                    let x = center.x + cos(angle) * distance
                    let y = center.y + sin(angle) * distance
                    let size: CGFloat = 4 + CGFloat(sin(seed * 2.1) * 0.5 + 0.5) * 6
                    let alpha = max(0, 1 - progress)
                    let rect = CGRect(x: x - size/2, y: y - size/2, width: size, height: size)
                    gc.fill(starPath(in: rect), with: .color(color.opacity(alpha)))
                }
                _ = startTime
            }
        }
        .ignoresSafeArea()
    }

    private func starPath(in rect: CGRect) -> Path {
        var path = Path()
        let points = 5
        let cx = rect.midX
        let cy = rect.midY
        let outerR = rect.width / 2
        let innerR = outerR * 0.45
        for i in 0..<(points * 2) {
            let r: Double = Double(i.isMultiple(of: 2) ? outerR : innerR)
            let angle = (Double(i) / Double(points * 2)) * .pi * 2 - .pi / 2
            let p = CGPoint(x: Double(cx) + cos(angle) * r, y: Double(cy) + sin(angle) * r)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Confetti

private struct ConfettiView: View {
    let primary: Color
    var density: Double = 1.0
    @State private var startTime: Date = .now

    private var colors: [Color] {
        [primary, PBColors.moltenGold, PBColors.neonCyan, PBColors.bibleMagenta, PBColors.journeyLime]
    }

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { ctx in
                let elapsed = ctx.date.timeIntervalSince(startTime)
                Canvas { gc, size in
                    let count = Int(90 * density)
                    for i in 0..<count {
                        let seed = Double(i) * 0.734
                        let startX = (sin(seed) * 0.5 + 0.5) * size.width
                        let velocity = 80 + (sin(seed * 3.1) * 0.5 + 0.5) * 240 // px/sec
                        let y = -20 + velocity * elapsed
                        if y > size.height + 40 { continue }
                        let sway = CGFloat(sin(elapsed * 3 + seed) * 40)
                        let x = startX + sway
                        let rotation = elapsed * (2 + sin(seed) * 3) + seed
                        let color = colors[i % colors.count]
                        let rect = CGRect(x: x - 5, y: y - 3, width: 10, height: 6)
                        var path = Path(rect)
                        path = path.applying(CGAffineTransform(translationX: -x, y: -y)
                            .concatenating(.init(rotationAngle: rotation))
                            .concatenating(.init(translationX: x, y: y)))
                        gc.fill(path, with: .color(color.opacity(0.95)))
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .onAppear { startTime = .now }
    }
}

// MARK: - Fireworks

private struct FireworksView: View {
    let color: Color
    var bursts: Int = 3
    @State private var startTime: Date = .now

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { ctx in
                let elapsed = ctx.date.timeIntervalSince(startTime)
                Canvas { gc, size in
                    for b in 0..<bursts {
                        let delay = Double(b) * 0.55
                        let localT = elapsed - delay
                        guard localT >= 0 else { continue }

                        // Burst position deterministic by seed
                        let seed = Double(b) * 7.31
                        let bx = (sin(seed) * 0.5 + 0.5) * size.width * 0.8 + size.width * 0.1
                        let by = (cos(seed * 1.7) * 0.5 + 0.5) * size.height * 0.5 + size.height * 0.12

                        let cycle: Double = 1.6
                        if localT > cycle { continue }
                        let progress = localT / cycle

                        let particleCount = 32
                        for i in 0..<particleCount {
                            let ang = (Double(i) / Double(particleCount)) * .pi * 2
                            let radius = progress * 220 * (0.7 + (sin(Double(i)) * 0.5 + 0.5) * 0.6)
                            let fall = CGFloat(progress * progress * 120) // gravity
                            let x = bx + cos(ang) * radius
                            let y = by + sin(ang) * radius + fall
                            let alpha = max(0, 1 - progress)
                            let pr: CGFloat = 3
                            let rect = CGRect(x: x - pr, y: y - pr, width: pr * 2, height: pr * 2)
                            gc.fill(Path(ellipseIn: rect), with: .color(color.opacity(alpha)))
                            // Glow
                            let glowRect = CGRect(x: x - pr * 2, y: y - pr * 2, width: pr * 4, height: pr * 4)
                            gc.fill(Path(ellipseIn: glowRect), with: .color(color.opacity(alpha * 0.25)))
                        }

                        // Launch trail at start
                        if progress < 0.1 {
                            let trailAlpha = 1 - progress / 0.1
                            let trail = CGRect(x: bx - 1.5, y: by, width: 3, height: 50)
                            gc.fill(Path(trail), with: .color(color.opacity(trailAlpha)))
                        }
                    }
                }
                .blendMode(.plusLighter)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .onAppear { startTime = .now }
    }
}

#Preview("Fireworks") {
    ZStack {
        PBColors.deepSpaceNavy.ignoresSafeArea()
        CelebrationView(event: .streak7)
    }
}

#Preview("Stars") {
    ZStack {
        PBColors.deepSpaceNavy.ignoresSafeArea()
        CelebrationView(event: .firstDose)
    }
}
