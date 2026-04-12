import SwiftUI

struct PeptideDetailView: View {
    let peptide: Peptide

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                // Header
                VStack(spacing: PBSpacing.sm) {
                    Text(peptide.name)
                        .font(PBFont.heroTitle)
                        .foregroundStyle(PBColors.textPrimary)

                    Text(peptide.elevatorPitch)
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: PBSpacing.md) {
                        StatBadge(icon: "chart.bar.fill", value: "\(peptide.evidenceScore)", label: "Evidence")
                        StatBadge(icon: "person.3.fill", value: "#\(peptide.popularityRank)", label: "Popularity")
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(PBColors.headerGradient)

                // Sections
                VStack(spacing: PBSpacing.md) {
                    DetailSection(title: "What It Does", icon: "bolt.fill") {
                        Text(peptide.overview)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textPrimary)
                    }

                    DetailSection(title: "Dosage Guide", icon: "syringe.fill") {
                        VStack(alignment: .leading, spacing: PBSpacing.sm) {
                            DosageRow(label: "Typical Dose", value: peptide.dosage.typicalDose)
                            DosageRow(label: "Frequency", value: peptide.dosage.frequency)
                            DosageRow(label: "Cycle Length", value: peptide.dosage.cycleLength)
                        }
                    }

                    DetailSection(title: "Side Effects & Risks", icon: "exclamationmark.triangle.fill") {
                        Text(peptide.sideEffects)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textPrimary)
                    }

                    DetailSection(title: "History & Origin", icon: "clock.fill") {
                        Text(peptide.history)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textPrimary)
                    }
                }
                .padding(.horizontal)
            }
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle(peptide.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: PBSpacing.md) {
                    Button { } label: {
                        Image(systemName: "bookmark")
                    }
                    Button { } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                .foregroundStyle(PBColors.electricBlue)
            }
        }
    }
}

// MARK: - Detail Section

struct DetailSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack(spacing: PBSpacing.sm) {
                Image(systemName: icon)
                    .foregroundStyle(PBColors.electricBlue)
                Text(title)
                    .font(PBFont.labelLarge)
                    .foregroundStyle(PBColors.textPrimary)
                Spacer()
                Button { } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.caption)
                        .foregroundStyle(PBColors.textMuted)
                }
            }
            content
        }
        .pbCard()
    }
}

// MARK: - Supporting Views

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(value)
                    .font(PBFont.statSmall)
            }
            .foregroundStyle(PBColors.electricBlue)
            Text(label)
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textSecondary)
        }
        .padding(.horizontal, PBSpacing.md)
        .padding(.vertical, PBSpacing.sm)
        .background(PBColors.cardDark.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
    }
}

struct DosageRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
            Spacer()
            Text(value)
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textPrimary)
        }
    }
}
