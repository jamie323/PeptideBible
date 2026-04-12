import SwiftUI
import SwiftData

struct ProtocolsView: View {
    @Query(sort: \DoseProtocol.name) private var protocols: [DoseProtocol]

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.md) {
                if protocols.isEmpty {
                    VStack(spacing: PBSpacing.md) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 40))
                            .foregroundStyle(PBColors.moltenGold)

                        Text("No protocols yet")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        Text("Save your favourite dosing protocols as reusable templates. Quick-start a new peptide from a saved protocol.")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                            .multilineTextAlignment(.center)

                        Button {
                            // Create protocol
                        } label: {
                            HStack {
                                Image(systemName: "plus")
                                Text("Create Protocol")
                            }
                        }
                        .buttonStyle(PBPrimaryButtonStyle())
                    }
                    .padding(.top, PBSpacing.xxl)
                    .padding(.horizontal, PBSpacing.xl)
                } else {
                    ForEach(protocols) { proto in
                        ProtocolCard(protocol: proto)
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Protocols")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // Create protocol
                } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(PBColors.electricBlue)
                }
            }
        }
    }
}

struct ProtocolCard: View {
    let `protocol`: DoseProtocol

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Text(`protocol`.name)
                    .font(PBFont.labelLarge)
                    .foregroundStyle(PBColors.textPrimary)
                Spacer()
                if `protocol`.isTemplate {
                    Text("Template")
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.moltenGold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(PBColors.moltenGold.opacity(0.15))
                        .clipShape(Capsule())
                }
            }

            if let weeks = `protocol`.durationWeeks {
                Text("\(weeks) week cycle")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }

            HStack(spacing: PBSpacing.sm) {
                ForEach(`protocol`.peptidesConfig, id: \.peptideID) { entry in
                    Text(entry.peptideName)
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.electricBlue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(PBColors.electricBlue.opacity(0.15))
                        .clipShape(Capsule())
                }
            }

            Button {
                // Start protocol
            } label: {
                Text("Start This Protocol")
                    .font(PBFont.labelSmall)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PBSecondaryButtonStyle())
        }
        .pbCard()
    }
}
