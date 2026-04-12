import SwiftUI
import SwiftData

struct ProgressPhotosView: View {
    @Query(sort: \ProgressPhoto.date, order: .reverse) private var photos: [ProgressPhoto]

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                if photos.isEmpty {
                    VStack(spacing: PBSpacing.md) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(PBColors.textMuted)

                        Text("Track your visual progress")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        Text("Take before & after photos to see the impact of your peptide journey over time")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                            .multilineTextAlignment(.center)

                        Button {
                            // Take photo
                        } label: {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Take First Photo")
                            }
                        }
                        .buttonStyle(PBPrimaryButtonStyle())
                    }
                    .padding(.top, PBSpacing.xxl)
                    .padding(.horizontal, PBSpacing.xl)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PBSpacing.sm) {
                        ForEach(photos) { photo in
                            ProgressPhotoCard(photo: photo)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Progress Photos")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // Add photo
                } label: {
                    Image(systemName: "camera.fill")
                        .foregroundStyle(PBColors.electricBlue)
                }
            }
        }
    }
}

struct ProgressPhotoCard: View {
    let photo: ProgressPhoto

    var body: some View {
        VStack(spacing: PBSpacing.xs) {
            if let data = photo.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
            } else {
                RoundedRectangle(cornerRadius: PBRadius.md)
                    .fill(PBColors.cardDark)
                    .frame(height: 180)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(PBColors.textMuted)
                    }
            }
            Text(photo.date.formatted(.dateTime.month().day()))
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textMuted)
        }
    }
}
