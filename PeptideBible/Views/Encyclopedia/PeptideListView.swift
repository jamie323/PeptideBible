import SwiftUI

struct PeptideListView: View {
    @State private var searchText = ""
    @State private var selectedCategory: PeptideCategory?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.md) {
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: PBSpacing.sm) {
                            CategoryChip(
                                name: "All",
                                icon: "square.grid.2x2.fill",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }

                            ForEach(PeptideCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    name: category.rawValue,
                                    icon: category.icon,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Peptide list placeholder
                    VStack(spacing: PBSpacing.sm) {
                        ForEach(0..<5) { index in
                            PeptideRowPlaceholder(index: index)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top)
            }
            .background(PBColors.deepSpaceNavy)
            .navigationTitle("The Bible")
            .searchable(text: $searchText, prompt: "Search peptides...")
        }
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let name: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: PBSpacing.xs) {
                Image(systemName: icon)
                    .font(.caption)
                Text(name)
                    .font(PBFont.labelSmall)
            }
            .padding(.horizontal, PBSpacing.md)
            .padding(.vertical, PBSpacing.sm)
            .background(isSelected ? PBColors.electricBlue : PBColors.cardDark)
            .foregroundStyle(isSelected ? .white : PBColors.textSecondary)
            .clipShape(Capsule())
        }
    }
}

// MARK: - Peptide Row Placeholder

struct PeptideRowPlaceholder: View {
    let index: Int

    private let sampleNames = ["BPC-157", "Semaglutide", "GHK-Cu", "TB-500", "Epithalon"]
    private let sampleCategories = ["Recovery", "Weight Loss", "Anti-Aging", "Recovery", "Longevity"]

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            // Evidence circle
            ZStack {
                Circle()
                    .stroke(PBColors.electricBlue.opacity(0.3), lineWidth: 3)
                    .frame(width: 44, height: 44)
                Circle()
                    .trim(from: 0, to: CGFloat(65 + index * 5) / 100)
                    .stroke(PBColors.electricBlue, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(-90))
                Text("\(65 + index * 5)")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(sampleNames[index])
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
                Text(sampleCategories[index])
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textSecondary)
            }

            Spacer()

            if index < 3 {
                Text("FREE")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.bioGreen)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(PBColors.bioGreen.opacity(0.15))
                    .clipShape(Capsule())
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(PBColors.textMuted)
        }
        .pbCard()
    }
}

#Preview {
    PeptideListView()
        .preferredColorScheme(.dark)
}
