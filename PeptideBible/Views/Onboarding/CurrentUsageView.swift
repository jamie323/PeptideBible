import SwiftUI

// MARK: - CurrentUsageView (redesign v1, step 04)
// Implements `S04Usage` from Onboarding.jsx — pill chip row + "None yet"
// dashed pill + privacy callout.

struct CurrentUsageView: View {
    @Binding var selectedPeptides: Set<String>
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private let pool = [
        "BPC-157", "Semaglutide", "Tirzepatide", "GHK-Cu",
        "TB-500", "CJC-1295", "Ipamorelin", "Retatrutide"
    ]

    private let noneKey = "__none__"

    private var noneSelected: Bool { selectedPeptides.contains(noneKey) }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 4,
                label: "Tracker",
                title: "Anything already on your list?",
                subtitle: "Pick what you know. Or skip it.",
                onBack: onBack,
                onSkip: onNext
            ) {
                LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PB.Space.s3) {
                    ForEach(pool, id: \.self) { peptide in
                        peptideChip(peptide)
                    }
                    noneChip
                }
            }
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private func peptideChip(_ name: String) -> some View {
        let isOn = selectedPeptides.contains(name) && !noneSelected
        return SelectableCard(
            title: name,
            icon: icon(for: name),
            isSelected: isOn,
            accent: accent(for: name),
            minHeight: 112
        ) {
            if noneSelected { selectedPeptides.remove(noneKey) }
            if selectedPeptides.contains(name) {
                selectedPeptides.remove(name)
            } else {
                selectedPeptides.insert(name)
            }
        }.opacity(noneSelected ? 0.45 : 1)
    }

    private var noneChip: some View {
        SelectableCard(title: "None yet", icon: "sparkles", isSelected: noneSelected, accent: PB.Gold.g500, minHeight: 112) {
            if noneSelected {
                selectedPeptides.remove(noneKey)
            } else {
                selectedPeptides.removeAll()
                selectedPeptides.insert(noneKey)
            }
        }
    }

    private func icon(for name: String) -> String {
        switch name {
        case "BPC-157", "TB-500": "bandage.fill"
        case "Semaglutide", "Tirzepatide", "Retatrutide": "drop.fill"
        case "GHK-Cu": "sparkles"
        case "CJC-1295", "Ipamorelin": "figure.strengthtraining.traditional"
        default: "capsule.fill"
        }
    }

    private func accent(for name: String) -> Color {
        switch name {
        case "Semaglutide", "Tirzepatide", "Retatrutide": PB.Gold.g500
        case "BPC-157", "TB-500": PB.Semantic.ok
        case "GHK-Cu": PB.Accent.a300
        default: PB.Semantic.warn
        }
    }
}

// MARK: - FlexibleWrap (tiny flex-wrap for chip rows)

struct FlexibleWrap<Item: Hashable, Content: View>: View {
    let items: [Item]
    var spacing: CGFloat = 8
    @ViewBuilder let content: (Item) -> Content

    var body: some View {
        GeometryReader { geo in
            wrapBody(totalWidth: geo.size.width)
        }
        .frame(minHeight: 100)
    }

    private func wrapBody(totalWidth: CGFloat) -> some View {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowH: CGFloat = 0
        return ZStack(alignment: .topLeading) {
            ForEach(items, id: \.self) { item in
                content(item)
                    .alignmentGuide(.leading) { d in
                        if x + d.width > totalWidth {
                            x = 0
                            y += rowH + spacing
                            rowH = 0
                        }
                        let result = x
                        x += d.width + spacing
                        rowH = max(rowH, d.height)
                        return -result
                    }
                    .alignmentGuide(.top) { _ in -y }
            }
        }
    }
}

#Preview {
    CurrentUsageView(selectedPeptides: .constant(["BPC-157", "Semaglutide"]))
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
