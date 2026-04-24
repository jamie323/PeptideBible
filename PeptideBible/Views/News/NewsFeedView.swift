import SwiftUI

// MARK: - NewsFeedView (redesign v1)
// Implements `design-handoff/.../Phase 2 - News.html` / `News.jsx`.
// Pre-redesign layout preserved in `NewsFeedView.swift.bak`.
//
// Header eyebrow, category chips with counts, hero article, a tight
// list of latest stories, and a reading list stub. Opens the existing
// NewsArticleDetailView for article bodies.

struct NewsFeedView: View {
    @State private var vm = NewsFeedViewModel()
    @State private var showPaywall = false
    @State private var selectedCategory: ArticleCategory? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                categoryChips
                if let hero = heroArticle { heroCard(hero) }
                latestList
                readingListStub
                Color.clear.frame(height: 100)
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .background(PB.Surface.bg1)
        .scrollIndicators(.hidden)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    // MARK: - Derived

    private var visibleArticles: [Article] {
        guard let selectedCategory else { return vm.articles }
        return vm.articles.filter { $0.category == selectedCategory }
    }

    private var heroArticle: Article? { visibleArticles.first }
    private var latestArticles: [Article] { Array(visibleArticles.dropFirst()) }

    private func count(for category: ArticleCategory?) -> Int {
        guard let category else { return vm.articles.count }
        return vm.articles.filter { $0.category == category }.count
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("— NEWS & RESEARCH").pbMicro()
                Text("This week in peptides")
                    .font(PBType.sans(22, weight: .semibold))
                    .tracking(-0.4)
                    .foregroundColor(PB.Text.primary)
                Text("\(Date.now.formatted(.dateTime.month(.abbreviated).day()).uppercased()) · \(vm.articles.count) STORIES")
                    .font(PBType.mono(10))
                    .tracking(1.0)
                    .foregroundColor(PB.Text.tertiary)
            }
            Spacer()
            Button {} label: {
                Image(systemName: "bookmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .frame(width: 34, height: 34)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.sm)
                            .fill(PB.Surface.bg3)
                            .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 14)
    }

    // MARK: - Category chips

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                chip(nil, label: "All")
                ForEach([
                    ArticleCategory.research,
                    .news,
                    .rankingChange,
                    .regulation,
                    .secretLab
                ], id: \.self) { cat in
                    chip(cat, label: cat.rawValue)
                }
            }
            .padding(.vertical, 14)
        }
    }

    private func chip(_ category: ArticleCategory?, label: String) -> some View {
        let isOn = selectedCategory == category
        let c = count(for: category)
        return Button { selectedCategory = category } label: {
            HStack(spacing: 6) {
                Text(label).font(PBType.sans(12, weight: .medium))
                Text("\(c)")
                    .font(PBType.mono(9, weight: .semibold))
                    .tracking(0.8)
                    .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.quaternary)
                    .padding(.horizontal, 5).padding(.vertical, 1)
                    .background(
                        Capsule()
                            .fill(isOn ? PB.Accent.a500.opacity(0.15) : PB.Surface.bg4)
                    )
            }
            .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(isOn ? PB.Accent.bg : PB.Surface.bg3)
                    .overlay(
                        Capsule().stroke(
                            isOn ? PB.Accent.a500.opacity(0.45) : PB.Hairline.regular,
                            lineWidth: 1
                        )
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Hero article

    private func heroCard(_ article: Article) -> some View {
        NavigationLink {
            NewsArticleDetailView(article: article) { showPaywall = true }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(article.category.rawValue.uppercased())
                        .font(PBType.mono(9, weight: .semibold))
                        .tracking(1.2)
                        .foregroundColor(PB.Accent.a300)
                        .padding(.horizontal, 7).padding(.vertical, 3)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.xs)
                                .fill(PB.Accent.bg)
                                .overlay(
                                    RoundedRectangle(cornerRadius: PB.Radius.xs)
                                        .stroke(PB.Accent.a500.opacity(0.3), lineWidth: 1)
                                )
                        )
                    Spacer()
                    Text(relativeTime(article.publishedAt)).pbMicro()
                }
                Text(article.title)
                    .font(PBType.sans(17, weight: .semibold))
                    .tracking(-0.2)
                    .foregroundColor(PB.Text.primary)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(2)
                Text(vm.teaser(for: article))
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(3)
                    .lineSpacing(2)
                    .multilineTextAlignment(.leading)
                Rectangle().fill(PB.Hairline.regular).frame(height: 1)
                    .overlay(
                        Rectangle()
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                            .foregroundColor(PB.Hairline.regular)
                    )
                HStack {
                    Spacer()
                    Text("SOURCE →").pbMicro(color: PB.Text.secondary).tracking(1.2)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(
                        LinearGradient(
                            colors: [PB.Accent.a500.opacity(0.08), PB.Surface.bg3],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .stroke(PB.Accent.a500.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Latest list

    private var latestList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("— LATEST · \(latestArticles.count)").pbMicro().padding(.top, 20)
            VStack(spacing: 0) {
                ForEach(Array(latestArticles.enumerated()), id: \.element.id) { idx, article in
                    NavigationLink {
                        NewsArticleDetailView(article: article) { showPaywall = true }
                    } label: {
                        latestRow(article: article, isLast: idx == latestArticles.count - 1)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func latestRow(article: Article, isLast: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(article.category.rawValue.uppercased())
                    .font(PBType.mono(9, weight: .semibold))
                    .tracking(1.2)
                    .foregroundColor(PB.Text.tertiary)
                Circle()
                    .fill(impactColor(for: article))
                    .frame(width: 4, height: 4)
                Text(impactLabel(for: article))
                    .font(PBType.mono(9, weight: .semibold))
                    .tracking(0.8)
                    .foregroundColor(impactColor(for: article))
            }
            Text(article.title)
                .font(PBType.sans(14, weight: .medium))
                .tracking(-0.1)
                .foregroundColor(PB.Text.primary)
                .lineSpacing(2)
                .multilineTextAlignment(.leading)
            HStack(spacing: 8) {
                Text("The Peptide Bible").pbMicro(color: PB.Text.secondary)
                Text("·").foregroundColor(PB.Text.quaternary)
                Text(relativeTime(article.publishedAt)).pbMicro()
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    private func impactColor(for article: Article) -> Color {
        switch article.credibilityScore ?? 50 {
        case 75...: return PB.Semantic.ok
        case 50...: return PB.Accent.a300
        default:    return PB.Text.tertiary
        }
    }

    private func impactLabel(for article: Article) -> String {
        switch article.credibilityScore ?? 50 {
        case 75...: return "HIGH"
        case 50...: return "MOD"
        default:    return "LOW"
        }
    }

    private func relativeTime(_ date: Date) -> String {
        let interval = Date.now.timeIntervalSince(date)
        if interval < 3600 { return "\(Int(interval / 60))m ago" }
        if interval < 86400 { return "\(Int(interval / 3600))h ago" }
        return "\(Int(interval / 86400))d ago"
    }

    // MARK: - Reading list (stub)

    private var readingListStub: some View {
        // TODO: persist user reading progress per article.
        VStack(alignment: .leading, spacing: 8) {
            Text("— YOUR READING LIST").pbMicro().padding(.top, 22)
            HStack {
                Text("No saved articles yet")
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                Spacer()
                Text("TAP ⎘ ON ANY STORY").pbMicro().tracking(1.0)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(PB.Surface.bg3)
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
            )
        }
    }
}
