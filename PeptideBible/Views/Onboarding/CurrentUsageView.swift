import SwiftUI

// MARK: - CurrentUsageView (redesign v1, step 04)
// Implements `S04Usage` from Onboarding.jsx — pill chip row + "None yet"
// dashed pill + privacy callout.

struct CurrentUsageView: View {
    @Binding var selectedPeptides: Set<String>
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private let pool = [
        "BPC-157", "Semaglutide", "Tirzepatide", "GHK-Cu", "TB-500",
        "CJC-1295", "Ipamorelin", "PT-141", "Epithalon", "Melanotan II",
        "Selank", "Semax", "AOD-9604", "DSIP", "Thymosin Alpha-1"
    ]

    private let noneKey = "__none__"

    private var noneSelected: Bool { selectedPeptides.contains(noneKey) }

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 4, total: 11, label: "Usage", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Any peptides in\nyour routine?")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                    Text("Select anything you're researching, using, or have tried.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    chipsWrap.padding(.top, 16)
                    privacyCallout.padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private var chipsWrap: some View {
        FlexibleWrap(items: pool + ["— None yet"], spacing: 8) { label in
            if label == "— None yet" {
                noneChip
            } else {
                peptideChip(label)
            }
        }
    }

    private func peptideChip(_ name: String) -> some View {
        let isOn = selectedPeptides.contains(name) && !noneSelected
        return Button {
            if noneSelected { selectedPeptides.remove(noneKey) }
            if selectedPeptides.contains(name) {
                selectedPeptides.remove(name)
            } else {
                selectedPeptides.insert(name)
            }
        } label: {
            Text(name)
                .font(PBType.sans(13, weight: isOn ? .semibold : .medium))
                .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.primary)
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(
                    Capsule()
                        .fill(isOn ? PB.Accent.a500 : PB.Surface.bg3)
                        .overlay(
                            Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1)
                        )
                )
                .opacity(noneSelected ? 0.35 : 1)
        }
        .buttonStyle(.plain)
    }

    private var noneChip: some View {
        Button {
            if noneSelected {
                selectedPeptides.remove(noneKey)
            } else {
                selectedPeptides.removeAll()
                selectedPeptides.insert(noneKey)
            }
        } label: {
            Text("— None yet")
                .font(PBType.sans(13, weight: .medium))
                .foregroundColor(noneSelected ? PB.Text.primary : PB.Text.tertiary)
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(
                    Capsule()
                        .fill(noneSelected ? PB.Surface.bg4 : Color.clear)
                        .overlay(
                            Capsule().strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                                .foregroundColor(noneSelected ? PB.Hairline.stronger : PB.Hairline.regular)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private var privacyCallout: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "shield")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .padding(.top, 2)
            Text("Your selections stay on-device. We use them only to prioritise profiles in your library.")
                .font(PBType.sans(12))
                .foregroundColor(PB.Text.secondary)
                .lineSpacing(2)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Accent.bg)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(PB.Accent.a500.opacity(0.25), lineWidth: 1)
                )
        )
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
