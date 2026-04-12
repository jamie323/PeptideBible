import SwiftUI
import SwiftData

struct JourneyHomeView: View {
    @Query(sort: \ActivePeptide.startDate) private var activePeptides: [ActivePeptide]
    @State private var selectedDate = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    // Date header
                    HStack {
                        Button { moveDate(by: -1) } label: {
                            Image(systemName: "chevron.left")
                                .foregroundStyle(PBColors.electricBlue)
                        }

                        Spacer()

                        VStack(spacing: 2) {
                            Text(isToday ? "Today" : selectedDate.formatted(.dateTime.weekday(.wide)))
                                .font(PBFont.labelLarge)
                                .foregroundStyle(PBColors.textPrimary)
                            Text(selectedDate.formatted(.dateTime.month().day().year()))
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textSecondary)
                        }

                        Spacer()

                        Button { moveDate(by: 1) } label: {
                            Image(systemName: "chevron.right")
                                .foregroundStyle(isToday ? PBColors.textMuted : PBColors.electricBlue)
                        }
                        .disabled(isToday)
                    }
                    .padding(.horizontal)

                    // Streak banner
                    HStack(spacing: PBSpacing.md) {
                        Image(systemName: "flame.fill")
                            .font(.title2)
                            .foregroundStyle(.orange)
                        VStack(alignment: .leading) {
                            Text("0 Day Streak")
                                .font(PBFont.labelMedium)
                                .foregroundStyle(PBColors.textPrimary)
                            Text("Log your first dose to start")
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textSecondary)
                        }
                        Spacer()
                    }
                    .pbCard()
                    .padding(.horizontal)

                    // Active Stack
                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        HStack {
                            Text("Today's Doses")
                                .font(PBFont.sectionTitle)
                                .foregroundStyle(PBColors.textPrimary)
                            Spacer()
                            NavigationLink {
                                MyStackView()
                            } label: {
                                Text("Manage Stack")
                                    .font(PBFont.labelSmall)
                                    .foregroundStyle(PBColors.electricBlue)
                            }
                        }

                        if activePeptides.isEmpty {
                            EmptyStackCard()
                        } else {
                            ForEach(activePeptides) { peptide in
                                DoseCard(peptide: peptide)
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Quick Links
                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        Text("Journey")
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.textPrimary)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PBSpacing.md) {
                            JourneyLink(icon: "calendar", title: "Diary", color: PBColors.electricBlue) {
                                DoseLogView()
                            }
                            JourneyLink(icon: "figure.arms.open", title: "Injection Sites", color: PBColors.neonCyan) {
                                InjectionSiteMapView()
                            }
                            JourneyLink(icon: "chart.xyaxis.line", title: "Metrics", color: PBColors.bioGreen) {
                                MetricsView()
                            }
                            JourneyLink(icon: "bookmark.fill", title: "Bookmarks", color: .orange) {
                                BookmarksView()
                            }
                            JourneyLink(icon: "photo.stack", title: "Progress Photos", color: .purple) {
                                ProgressPhotosView()
                            }
                            JourneyLink(icon: "doc.text", title: "Protocols", color: PBColors.moltenGold) {
                                ProtocolsView()
                            }
                        }
                    }
                    .padding(.horizontal)

                    Spacer(minLength: PBSpacing.xxl)
                }
                .padding(.top)
            }
            .background(PBColors.deepSpaceNavy)
            .navigationTitle("My Journey")
        }
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    private func moveDate(by days: Int) {
        if let newDate = Calendar.current.date(byAdding: .day, value: days, to: selectedDate) {
            withAnimation { selectedDate = newDate }
        }
    }
}

// MARK: - Empty State

struct EmptyStackCard: View {
    var body: some View {
        VStack(spacing: PBSpacing.md) {
            Image(systemName: "plus.circle.dashed")
                .font(.system(size: 40))
                .foregroundStyle(PBColors.electricBlue.opacity(0.5))

            Text("No active peptides")
                .font(PBFont.labelMedium)
                .foregroundStyle(PBColors.textSecondary)

            Text("Browse the Bible and add peptides to your stack")
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PBSpacing.xl)
        .pbCard()
    }
}

// MARK: - Dose Card

struct DoseCard: View {
    let peptide: ActivePeptide

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(peptide.peptideName)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
                Text("\(String(format: "%.0f", peptide.dosage)) \(peptide.doseUnit) \(peptide.route)")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }

            Spacer()

            Button {
                // Mark as taken
            } label: {
                Text("Take")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(.white)
                    .padding(.horizontal, PBSpacing.md)
                    .padding(.vertical, PBSpacing.sm)
                    .background(PBColors.bioGreen)
                    .clipShape(Capsule())
            }
        }
        .pbCard()
    }
}

// MARK: - Journey Link

struct JourneyLink<Destination: View>: View {
    let icon: String
    let title: String
    let color: Color
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        NavigationLink {
            destination()
        } label: {
            VStack(spacing: PBSpacing.sm) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Text(title)
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PBSpacing.lg)
            .background(PBColors.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
        }
    }
}

#Preview {
    JourneyHomeView()
        .modelContainer(for: [ActivePeptide.self])
        .preferredColorScheme(.dark)
}
