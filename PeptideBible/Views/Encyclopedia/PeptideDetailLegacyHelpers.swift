import SwiftUI

// MARK: - PeptideDetail helper views (extracted from the pre-redesign view)
//
// LockedPeptideView, AddToStackSheet, and AddedToStackToast live here so they
// continue to compile independently of the redesigned PeptideDetailView.
// They still use the legacy PB* theme tokens; migration to the new PB.*
// namespace is tracked separately.

// MARK: - Locked peptide (paywall preview)

struct LockedPeptideView: View {
    let peptide: Peptide
    let onUnlock: () -> Void
    @State private var shimmer = false

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                ZStack {
                    PBColors.bibleGradient
                        .opacity(0.95)

                    VStack(spacing: PBSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.15))
                                .frame(width: 110, height: 110)
                            Image(systemName: "lock.fill")
                                .font(.system(size: 48, weight: .heavy))
                                .foregroundStyle(PBColors.moltenGold)
                                .shadow(color: PBColors.moltenGold.opacity(0.7), radius: 16)
                        }

                        HStack(spacing: PBSpacing.xs) {
                            Image(systemName: peptide.category.icon)
                                .font(.system(size: 14, weight: .bold))
                            Text(peptide.category.rawValue)
                                .font(PBFont.labelSmall)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, PBSpacing.md)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Capsule())

                        Text(peptide.name)
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text(peptide.elevatorPitch)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(Color.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.vertical, PBSpacing.xl)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xxl))
                .padding(.horizontal)
                .pbShadow(.goldGlow)

                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    HStack(spacing: PBSpacing.sm) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(PBColors.moltenGold)
                        Text("Inside Bible Pass")
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.moltenGold)
                    }

                    LockedFeatureRow(icon: "text.book.closed.fill", text: "Full \(peptide.name) profile & mechanism")
                    LockedFeatureRow(icon: "syringe.fill", text: "Source-backed dosing notes when available")
                    LockedFeatureRow(icon: "chart.bar.fill", text: "Evidence band, stage, and research context")
                    LockedFeatureRow(icon: "exclamationmark.triangle.fill", text: "Source-backed safety framing when available")
                    LockedFeatureRow(icon: "rectangle.stack.fill", text: "Recommended stacks & synergies")
                }
                .padding(PBSpacing.lg)
                .background(PBColors.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.xl)
                        .stroke(PBColors.moltenGold.opacity(0.4), lineWidth: 1.5)
                )
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PBSpacing.sm) {
                    Text("Premium depth stays source-backed")
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)

                    Text("Bible Pass unlocks deeper research summaries, source links, and watchlist context. Unsupported details are intentionally withheld rather than blurred in as fake certainty.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                }
                .padding(PBSpacing.md)
                .background(PBColors.cardDarkElevated)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                .padding(.horizontal)

                VStack(spacing: PBSpacing.sm) {
                    Button(action: onUnlock) {
                        HStack {
                            Image(systemName: "lock.open.fill")
                            Text("Unlock with Bible Pass")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBGoldButtonStyle())

                    Text("From $3.33/mo — cancel anytime")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textMuted)
                }
                .padding(.horizontal)

                Spacer(minLength: PBSpacing.xxl)
            }
            .padding(.top, PBSpacing.sm)
        }
        .onAppear { shimmer = true }
    }
}

struct LockedFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            ZStack {
                Circle()
                    .fill(PBColors.moltenGold.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(PBColors.moltenGold)
            }
            Text(text)
                .font(PBFont.bodyMedium)
                .foregroundStyle(PBColors.textPrimary)
            Spacer()
        }
    }
}

// MARK: - Add to Stack Sheet

struct AddToStackSheet: View {
    let peptide: Peptide
    let onSave: (ActivePeptide) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var dosage: String = ""
    @State private var frequency: String = "daily"
    @State private var route: String = "SubQ"
    @State private var reminderTime = Date()

    private var referenceDose: String {
        peptide.dosage?.typicalDose ?? ""
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.md) {
                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text(peptide.name)
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.textPrimary)

                        Text("Set dose and timing.")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Dose")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        TextField(referenceDose.isEmpty ? "Enter dose" : referenceDose, text: $dosage)
                            .font(PBFont.rounded(22, weight: .heavy))
                            .foregroundStyle(PBColors.textPrimary)
                            .padding(.horizontal, PBSpacing.md)
                            .padding(.vertical, PBSpacing.md)
                            .background(PBColors.cardDarkElevated)
                            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Frequency")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PBSpacing.sm) {
                            ForEach(StackEntryCatalog.frequencies, id: \.key) { option in
                                StackChoiceButton(
                                    title: option.label,
                                    isSelected: frequency == option.key
                                ) {
                                    frequency = option.key
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Route")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        LazyVGrid(columns: [.init(.flexible()), .init(.flexible()), .init(.flexible())], spacing: PBSpacing.sm) {
                            ForEach(StackEntryCatalog.routes, id: \.self) { option in
                                StackChoiceButton(
                                    title: option,
                                    isSelected: route == option
                                ) {
                                    route = option
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Reminder")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        DatePicker(
                            "Time",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .tint(PBColors.journeyEmerald)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    Button {
                        let active = ActivePeptide(
                            peptideID: peptide.id.uuidString,
                            peptideName: peptide.name,
                            dosage: dosage,
                            frequency: frequency,
                            route: route,
                            startDate: .now,
                            reminderHour: Calendar.current.component(.hour, from: reminderTime),
                            reminderMinute: Calendar.current.component(.minute, from: reminderTime)
                        )
                        onSave(active)
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add to Stack")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
                }
                .padding(.horizontal)
                .padding(.top)
            }
            .background(PBColors.deepSpaceNavy)
            .navigationTitle("Add to Stack")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if dosage.isEmpty {
                    dosage = referenceDose
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(PBColors.textSecondary)
                }
            }
        }
    }
}

private struct StackChoiceButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(PBFont.labelMedium)
                .foregroundStyle(isSelected ? PBColors.deepSpaceNavy : PBColors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, PBSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: PBRadius.lg)
                        .fill(isSelected ? PBColors.journeyEmerald : PBColors.cardDarkElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.lg)
                        .stroke(isSelected ? PBColors.journeyEmerald : PBColors.textMuted.opacity(0.2), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toast

struct AddedToStackToast: View {
    var body: some View {
        HStack(spacing: PBSpacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(PBColors.journeyEmerald)
            Text("Added to your stack")
                .font(PBFont.labelMedium)
                .foregroundStyle(PBColors.textPrimary)
        }
        .padding(.horizontal, PBSpacing.md)
        .padding(.vertical, PBSpacing.sm + 2)
        .background(PBColors.cardDark)
        .clipShape(Capsule())
        .overlay(
            Capsule().stroke(PBColors.journeyEmerald.opacity(0.5), lineWidth: 1.5)
        )
        .pbShadow(.emeraldGlow)
    }
}
