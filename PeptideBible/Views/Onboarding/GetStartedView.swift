import SwiftUI

struct GetStartedView: View {
    let onComplete: () -> Void
    @State private var showContent = false
    @State private var confettiShown = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: PBSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(PBColors.bioGreen.opacity(0.15))
                        .frame(width: 100, height: 100)

                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(PBColors.bioGreen)
                        .scaleEffect(showContent ? 1 : 0.3)
                        .opacity(showContent ? 1 : 0)
                }

                VStack(spacing: PBSpacing.sm) {
                    Text("You’re ready")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PBSpacing.xl)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("Start with three unlocked profiles.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PBSpacing.xl)
                }

                VStack(spacing: PBSpacing.sm) {
                    FreePeptideRow(name: "BPC-157", category: "Recovery & Healing", icon: "bandage.fill")
                    FreePeptideRow(name: "GHK-Cu", category: "Anti-Aging & Skin", icon: "sparkles")
                    FreePeptideRow(name: "Semaglutide", category: "Weight Loss", icon: "flame.fill")
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)

                NextStepRow(icon: "book.pages.fill", text: "Open the three included profiles.")
                    .padding(PBSpacing.md)
                    .background(PBColors.cardDarkElevated)
                    .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 20)
            }
            .padding(.horizontal, PBSpacing.xl)
            .padding(.top, PBSpacing.xxl)
            .padding(.bottom, 140)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                onComplete()
            } label: {
                Text("Open the App")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PBPrimaryButtonStyle())
            .padding(.horizontal, PBSpacing.xl)
            .padding(.top, PBSpacing.sm)
            .padding(.bottom, PBSpacing.md)
            .background(PBColors.deepSpaceNavy.opacity(0.96))
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                showContent = true
            }
        }
    }
}

struct NextStepRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: PBSpacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(PBColors.electricBlue)
                .frame(width: 24)

            Text(text)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
    }
}

struct FreePeptideRow: View {
    let name: String
    let category: String
    let icon: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(PBColors.electricBlue)
                .frame(width: 30)

            VStack(alignment: .leading) {
                Text(name)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
                Text(category)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Image(systemName: "lock.open.fill")
                .foregroundStyle(PBColors.bioGreen)
        }
        .pbCard()
    }
}
