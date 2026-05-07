import SwiftUI

// MARK: - JourneyPreviewView (redesign v1, step 07)
// Implements `S07Journey` — tracker tools preview.

struct JourneyPreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Tool: Identifiable {
        let id = UUID()
        let name: String
        let icon: String
    }

    private var tools: [Tool] { [
        Tool(name: "Doses", icon: "syringe"),
        Tool(name: "Reminders", icon: "bell.fill"),
        Tool(name: "Signals", icon: "chart.line.uptrend.xyaxis")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 7,
                label: "Track",
                title: "Track what you try.",
                onBack: onBack,
                onSkip: onNext
            ) {
                LazyVGrid(columns: [.init(.flexible()), .init(.flexible()), .init(.flexible())], spacing: PB.Space.s2) {
                    ForEach(tools) { tool in
                        toolRow(tool)
                    }
                }
            }
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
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
                .foregroundColor(PB.Text.primary)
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
