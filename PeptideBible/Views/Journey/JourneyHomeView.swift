import SwiftUI
import SwiftData

struct JourneyHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<ActivePeptide> { $0.isActive == true }, sort: \ActivePeptide.startDate)
    private var activePeptides: [ActivePeptide]
    @State private var vm = JourneyViewModel()
    @State private var showPaywall = false
    @State private var showMyStack = false
    @State private var selectedTool: JourneyToolDestination?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    HStack {
                        Button {
                            withAnimation { vm.moveDay(by: -1) }
                        } label: {
                            Image(systemName: "chevron.left.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(PBColors.journeyEmerald)
                        }

                        Spacer()

                        VStack(spacing: 2) {
                            Text(isToday ? "Today" : vm.selectedDate.formatted(.dateTime.weekday(.wide)))
                                .font(PBFont.sectionTitle)
                                .foregroundStyle(PBColors.textPrimary)
                            Text(vm.selectedDate.formatted(.dateTime.month().day().year()))
                                .font(PBFont.bodyMedium)
                                .foregroundStyle(PBColors.textSecondary)
                        }

                        Spacer()

                        Button {
                            withAnimation { vm.moveDay(by: 1) }
                        } label: {
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(isToday ? PBColors.textMuted : PBColors.journeyEmerald)
                        }
                        .disabled(isToday)
                    }
                    .padding(.horizontal)

                    journeyOverviewCard

                    streakBanner

                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Today's Plan")
                                    .font(PBFont.sectionTitle)
                                    .foregroundStyle(PBColors.textPrimary)
                                Text(activePeptides.isEmpty ? "Build your stack to start logging." : "Log what matters today.")
                                    .font(PBFont.bodySmall)
                                    .foregroundStyle(PBColors.textSecondary)
                            }
                            Spacer()
                            if activePeptides.isEmpty {
                                Button {
                                    showMyStack = true
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "plus.circle.fill")
                                        Text("Add peptide")
                                    }
                                    .font(PBFont.labelSmall)
                                    .foregroundStyle(PBColors.journeyEmerald)
                                }
                            } else {
                                Button {
                                    showMyStack = true
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("Manage")
                                        Image(systemName: "chevron.right")
                                    }
                                    .font(PBFont.labelSmall)
                                    .foregroundStyle(PBColors.journeyEmerald)
                                }
                            }
                        }

                        if activePeptides.isEmpty {
                            EmptyStackCard(actionTitle: JourneyScreenCopy.emptyStateActionTitle, onAction: {
                                showMyStack = true
                            })
                        } else {
                            ForEach(activePeptides) { peptide in
                                DoseCard(peptide: peptide) {
                                    vm.logDose(
                                        peptideID: peptide.peptideID,
                                        peptideName: peptide.peptideName,
                                        dose: peptide.dosage,
                                        route: peptide.route,
                                        site: nil,
                                        notes: nil,
                                        modelContext: modelContext
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    PremiumTeaserBanner(
                        title: "Go Deeper with Bible Pass",
                        subtitle: "Expanded history, deeper tracking views, and extra research context.",
                        cta: "Explore"
                    ) {
                        showPaywall = true
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tracking Tools")
                                .font(PBFont.sectionTitle)
                                .foregroundStyle(PBColors.textPrimary)
                            Text("Diary, rotation, stack, and check-ins.")
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textSecondary)
                        }

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PBSpacing.md) {
                            JourneyToolButton(icon: "calendar", title: "Diary", color: PBColors.journeyEmerald) {
                                selectedTool = .diary
                            }
                            JourneyToolButton(icon: "figure.arms.open", title: "Injection Sites", color: PBColors.electricBlue) {
                                selectedTool = .injectionSites
                            }
                            JourneyToolButton(icon: "syringe.fill", title: "My Stack", color: PBColors.goalOrange) {
                                selectedTool = .myStack
                            }
                            JourneyToolButton(icon: "chart.xyaxis.line", title: "Metrics", color: PBColors.bibleViolet) {
                                selectedTool = .metrics
                            }
                        }
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 120)
                }
                .padding(.top)
            }
            .pbSectionBackground(PBColors.journeyGradient, imageAsset: "HeroJourney")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: $selectedTool) { destination in
                switch destination {
                case .diary:
                    DoseLogView()
                case .injectionSites:
                    InjectionSiteMapView()
                case .myStack:
                    MyStackView()
                case .metrics:
                    MetricsView()
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("My Journey")
                        .font(PBFont.rounded(26, weight: .heavy))
                        .foregroundStyle(PBColors.textPrimary)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .sheet(isPresented: $showMyStack) {
                NavigationStack {
                    MyStackView()
                }
            }
            .onAppear {
                vm.loadTodaysData(modelContext: modelContext)
            }
            .onChange(of: vm.selectedDate) {
                vm.loadTodaysData(modelContext: modelContext)
            }
        }
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(vm.selectedDate)
    }

    private var journeyOverviewCard: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Text(isToday ? "DAILY FOCUS" : "SELECTED DAY")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(PBColors.journeyEmerald)
                Spacer()
                Text(activePeptides.isEmpty ? "No stack yet" : "\(activePeptides.count) active")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textMuted)
            }

            Text(isToday ? "Keep your routine visible." : "Review this day.")
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)

            Text(isToday
                 ? "See what to take and log next."
                 : "Review past logs day by day.")
                .font(PBFont.bodyMedium)
                .foregroundStyle(PBColors.textSecondary)

            HStack(spacing: PBSpacing.sm) {
                JourneySummaryPill(title: "Stack", value: activePeptides.isEmpty ? "Empty" : "\(activePeptides.count) active", tint: PBColors.journeyEmerald)
                JourneySummaryPill(title: "Diary", value: isToday ? "Live" : "Review", tint: PBColors.electricBlue)
                JourneySummaryPill(title: "Metrics", value: isToday ? "Ready" : "Archive", tint: PBColors.bibleViolet)
            }

            if activePeptides.isEmpty {
                Button {
                    showMyStack = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text("Add your first peptide")
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
            }
        }
        .pbCard(accent: PBColors.journeyEmerald)
        .padding(.horizontal)
    }

    // MARK: - Streak Banner

    private var streakBanner: some View {
        ZStack {
            PBColors.journeyGradient
                .opacity(0.9)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xxl))

            HStack(spacing: PBSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 60, height: 60)
                    Image(systemName: "flame.fill")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(vm.streak)")
                        .font(PBFont.rounded(38, weight: .heavy))
                        .foregroundStyle(.white)
                    Text(vm.streak == 1 ? "1-day streak" : "\(vm.streak)-day streak")
                        .font(PBFont.labelMedium)
                        .foregroundStyle(Color.white.opacity(0.9))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(vm.streak == 0 ? "Start today" : "Keep going!")
                        .font(PBFont.labelSmall)
                        .foregroundStyle(.white)
                    Text(vm.streak == 0 ? "Log your first dose" : "Don't break the chain")
                        .font(PBFont.labelMicro)
                        .foregroundStyle(Color.white.opacity(0.8))
                }
            }
            .padding(PBSpacing.md)
        }
        .padding(.horizontal)
        .pbShadow(.emeraldGlow)
    }
}

// MARK: - Empty State

struct EmptyStackCard: View {
    var actionTitle: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: PBSpacing.md) {
            Image(systemName: "square.stack.3d.up.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(PBColors.journeyEmerald)
                .padding(18)
                .background(PBColors.journeyEmerald.opacity(0.14))
                .clipShape(Circle())

            Text(JourneyScreenCopy.emptyStateTitle)
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)

            Text(JourneyScreenCopy.emptyStateDetail)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let onAction {
                Button(action: onAction) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text(actionTitle)
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
                .padding(.top, PBSpacing.xs)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: PBRadius.xl))
        .onTapGesture {
            onAction?()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PBSpacing.xl)
        .pbCard(accent: PBColors.journeyEmerald)
    }
}

// MARK: - Dose Card

struct DoseCard: View {
    let peptide: ActivePeptide
    let onTake: () -> Void

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            ZStack {
                Circle()
                    .fill(PBColors.journeyEmerald.opacity(0.15))
                    .frame(width: 52, height: 52)
                Image(systemName: "syringe.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(PBColors.journeyEmerald)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(peptide.peptideName)
                    .font(PBFont.labelLarge)
                    .foregroundStyle(PBColors.textPrimary)
                Text("\(peptide.dosage) · \(peptide.route) · \(peptide.frequency.replacingOccurrences(of: "_", with: " "))")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
            }

            Spacer()

            Button(action: onTake) {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark")
                    Text("Log dose")
                }
                .font(PBFont.labelMedium)
                .foregroundStyle(.white)
                .padding(.horizontal, PBSpacing.md)
                .padding(.vertical, PBSpacing.sm + 2)
                .background(PBColors.journeyGradient)
                .clipShape(Capsule())
            }
        }
        .pbCard(accent: PBColors.journeyEmerald)
    }
}

private struct JourneySummaryPill: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textMuted)
            Text(value)
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PBSpacing.sm)
        .padding(.vertical, PBSpacing.sm)
        .background(tint.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
    }
}

// MARK: - Journey Link

enum JourneyToolDestination: Hashable, Identifiable {
    case diary
    case injectionSites
    case myStack
    case metrics

    var id: Self { self }
}

struct JourneyToolButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: PBSpacing.sm) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.18))
                        .frame(width: 52, height: 52)
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(color)
                }
                Text(title)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PBSpacing.lg)
            .background(PBColors.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.xl)
                    .stroke(color.opacity(0.25), lineWidth: 1.2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    JourneyHomeView()
        .modelContainer(for: [ActivePeptide.self, DoseLog.self])
        .preferredColorScheme(.dark)
}
