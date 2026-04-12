import SwiftUI
import SwiftData

struct MyStackView: View {
    @Query(filter: #Predicate<ActivePeptide> { $0.isActive }, sort: \ActivePeptide.startDate)
    private var activePeptides: [ActivePeptide]

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.md) {
                if activePeptides.isEmpty {
                    EmptyStackCard()
                        .padding(.top, PBSpacing.xl)
                } else {
                    ForEach(activePeptides) { peptide in
                        StackItemCard(peptide: peptide)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("My Stack")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // Add to stack
                } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(PBColors.electricBlue)
                }
            }
        }
    }
}

struct StackItemCard: View {
    let peptide: ActivePeptide

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Text(peptide.peptideName)
                    .font(PBFont.labelLarge)
                    .foregroundStyle(PBColors.textPrimary)
                Spacer()
                Text(peptide.route)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.electricBlue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(PBColors.electricBlue.opacity(0.15))
                    .clipShape(Capsule())
            }

            HStack(spacing: PBSpacing.lg) {
                InfoPill(label: "Dose", value: "\(String(format: "%.0f", peptide.dosage)) \(peptide.doseUnit)")
                InfoPill(label: "Frequency", value: peptide.frequency)
                if let supply = peptide.supplyRemaining {
                    InfoPill(label: "Supply", value: "\(String(format: "%.0f", supply)) \(peptide.supplyUnit ?? "")")
                }
            }

            HStack {
                Text("Started \(peptide.startDate.formatted(.dateTime.month().day()))")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textMuted)
                Spacer()
                Text("Reminder: \(String(format: "%02d:%02d", peptide.reminderHour, peptide.reminderMinute))")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textMuted)
            }
        }
        .pbCard()
    }
}

struct InfoPill: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textMuted)
            Text(value)
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textPrimary)
        }
    }
}
