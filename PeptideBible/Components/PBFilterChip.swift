import SwiftUI

// MARK: - PBFilterChip
// Selectable pill used in filter strips under nav bars (Encyclopedia, Goal Search).
// Selected: accent fill + contrast text. Unselected: bg3 + hairline.

struct PBFilterChip: View {
    let label: String
    let isSelected: Bool
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(PBType.label)
                .foregroundColor(isSelected ? PB.Surface.bg0 : PB.Text.secondary)
                .padding(.horizontal, 14)
                .frame(height: 32)
                .background(
                    Capsule()
                        .fill(isSelected ? PB.Accent.a500 : PB.Surface.bg3)
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : PB.Hairline.regular, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Horizontal filter strip
// Sticky under the nav bar. Use with a horizontal scroll.

struct PBFilterStrip: View {
    let labels: [String]
    @Binding var selected: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PB.Space.s2) {
                ForEach(labels, id: \.self) { label in
                    PBFilterChip(label: label, isSelected: selected == label) {
                        selected = label
                    }
                }
            }
            .padding(.horizontal, PB.Space.s5)
        }
    }
}

#Preview {
    struct Demo: View {
        @State var selected = "All"
        var body: some View {
            VStack(spacing: 16) {
                PBFilterStrip(
                    labels: ["All", "A-tier", "Research", "Clinical", "Recovery", "Weight loss"],
                    selected: $selected
                )
            }
            .padding(.vertical)
            .background(PB.Surface.bg1)
        }
    }
    return Demo().preferredColorScheme(.dark)
}
