import SwiftUI

// MARK: - JourneyPreviewView (redesign v1, step 07)
// Implements `S07Journey` — tracker log tools preview.

struct JourneyPreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Tool: Identifiable {
        let id = UUID()
        let name: String
        let icon: String
    }

    private var tools: [Tool] { [
        Tool(name: "Entries", icon: "square.and.pencil"),
        Tool(name: "Reminders", icon: "bell.fill"),
        Tool(name: "Signals", icon: "chart.line.uptrend.xyaxis")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 7,
                label: "Track",
                title: "Track what you try.",
                subtitle: "A private diary for routines you already follow.",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s4) {
                    diaryMockup
                    LazyVGrid(columns: [.init(.flexible()), .init(.flexible()), .init(.flexible())], spacing: PB.Space.s2) {
                        ForEach(tools) { tool in
                            toolRow(tool)
                        }
                    }
                }
            }
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private var diaryMockup: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("PERSONAL LOG")
                        .font(PBType.mono(11, weight: .heavy))
                        .tracking(1.5)
                        .foregroundColor(PB.Accent.a300)
                    Text("Today")
                        .font(PBType.title1)
                        .foregroundColor(.white)
                }
                Spacer()
                Image(systemName: "heart.text.clipboard.fill")
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundColor(PB.Semantic.ok)
            }

            VStack(spacing: PB.Space.s2) {
                logPreviewRow("Vitamin D", "Reminder set", PB.Section.goalOrange)
                logPreviewRow("Custom item", "Tracker note", PB.Semantic.ok)
            }
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl)
                .fill(
                    LinearGradient(
                        colors: [PB.Semantic.ok.opacity(0.15), PB.Accent.a700.opacity(0.10), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Semantic.ok.opacity(0.28), lineWidth: 1))
                .shadow(color: PB.Semantic.ok.opacity(0.16), radius: 20, y: 10)
        )
    }

    private func logPreviewRow(_ name: String, _ status: String, _ color: Color) -> some View {
        HStack(spacing: PB.Space.s2) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(name)
                .font(PBType.sans(15, weight: .heavy))
                .foregroundColor(.white)
            Spacer()
            Text(status)
                .font(PBType.sans(12, weight: .heavy))
                .foregroundColor(PB.Text.primary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(Color.white.opacity(0.07))
        )
    }

    private func toolRow(_ tool: Tool) -> some View {
        VStack(spacing: PB.Space.s2) {
            Image(systemName: tool.icon)
                .font(.system(size: 23, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 50, height: 50)
                .background(Circle().fill(PB.Accent.bg))
            Text(tool.name)
                .font(PBType.title3)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 132)
        .padding(PB.Space.s3)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.lg)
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
