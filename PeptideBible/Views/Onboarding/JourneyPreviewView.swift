import SwiftUI

// MARK: - JourneyPreviewView (redesign v1, step 07)
// Implements `S07Journey` — tracker tools preview.

struct JourneyPreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Tool: Identifiable {
        let id = UUID()
        let name: String
        let sub: String
        let icon: String
    }

    private var tools: [Tool] { [
        Tool(name: "Dose Diary", sub: "Log each dose with optional notes", icon: "syringe"),
        Tool(name: "Dose Activity", sub: "See your recent logging rhythm", icon: "calendar"),
        Tool(name: "Reminders", sub: "Stay on schedule, recurring", icon: "bell"),
        Tool(name: "Progress Signals", sub: "Track energy, sleep, mood, weight", icon: "chart.line.uptrend.xyaxis"),
        Tool(name: "Site Rotation Map", sub: "Track injection areas over time", icon: "map")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 7, total: 11, label: "Journey", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Track what you try —\ncleanly.")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                    Text("Doses, reminders, and the signals you care about, in one place.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    VStack(spacing: 8) {
                        ForEach(tools) { tool in
                            toolRow(tool)
                        }
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private func toolRow(_ tool: Tool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: tool.icon)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(PB.Accent.bg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(PB.Accent.a500.opacity(0.25), lineWidth: 1)
                        )
                )
            VStack(alignment: .leading, spacing: 2) {
                Text(tool.name)
                    .font(PBType.sans(14, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(tool.sub)
                    .font(PBType.sans(12))
                    .foregroundColor(PB.Text.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(PB.Hairline.regular, lineWidth: 1)
                )
        )
    }
}

#Preview {
    JourneyPreviewView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
