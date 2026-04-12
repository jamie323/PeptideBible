import SwiftUI
import SwiftData

struct BookmarksView: View {
    @Query(sort: \PeptideBookmark.createdAt, order: .reverse) private var bookmarks: [PeptideBookmark]
    @State private var selectedFilter = "all"

    private var filteredBookmarks: [PeptideBookmark] {
        if selectedFilter == "all" { return bookmarks }
        return bookmarks.filter { $0.listType == selectedFilter }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.md) {
                // Filter chips
                HStack(spacing: PBSpacing.sm) {
                    FilterChip(label: "All", isSelected: selectedFilter == "all") { selectedFilter = "all" }
                    FilterChip(label: "Wishlist", isSelected: selectedFilter == "wishlist") { selectedFilter = "wishlist" }
                    FilterChip(label: "Active", isSelected: selectedFilter == "active") { selectedFilter = "active" }
                    FilterChip(label: "Archive", isSelected: selectedFilter == "archive") { selectedFilter = "archive" }
                }
                .padding(.horizontal)

                if filteredBookmarks.isEmpty {
                    VStack(spacing: PBSpacing.md) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 40))
                            .foregroundStyle(PBColors.textMuted)
                        Text("No bookmarks yet")
                            .font(PBFont.labelMedium)
                            .foregroundStyle(PBColors.textSecondary)
                        Text("Bookmark peptides from the Bible to save them here")
                            .font(PBFont.bodySmall)
                            .foregroundStyle(PBColors.textMuted)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, PBSpacing.xxl)
                } else {
                    ForEach(filteredBookmarks) { bookmark in
                        BookmarkRow(bookmark: bookmark)
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Bookmarks")
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(PBFont.labelSmall)
                .padding(.horizontal, PBSpacing.md)
                .padding(.vertical, PBSpacing.sm)
                .background(isSelected ? PBColors.electricBlue : PBColors.cardDark)
                .foregroundStyle(isSelected ? .white : PBColors.textSecondary)
                .clipShape(Capsule())
        }
    }
}

struct BookmarkRow: View {
    let bookmark: PeptideBookmark

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: "bookmark.fill")
                .foregroundStyle(bookmark.listType == "wishlist" ? .orange : PBColors.electricBlue)

            VStack(alignment: .leading, spacing: 2) {
                Text(bookmark.peptideName)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
                if let notes = bookmark.notes {
                    Text(notes)
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(bookmark.listType.capitalized)
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textMuted)
        }
        .pbCard()
    }
}
