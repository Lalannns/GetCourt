//
//  TournamentsView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 07.11.2026.
//

//
//  TournamentsView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 07.11.2026.
//

import SwiftUI

public struct TournamentsView: View {
    let store: AppStorageStore
    @State private var selectedCategory: TournamentCategory = .global

    private var filteredItems: [TournamentItem] {
        TournamentItem.sampleItems.filter { item in
            switch selectedCategory {
            case .global, .kazakhstan:
                return item.category == selectedCategory
            case .news:
                return item.isNewsHighlight
            }
        }
    }

    public var body: some View {
        let isDark = store.isDarkMode

        NavigationStack {
            ZStack {
                AppTheme.bg(for: isDark).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        headerSection(isDark: isDark)
                        categoryFilterPicker(isDark: isDark)

                        if filteredItems.isEmpty {
                            emptyStateCard(isDark: isDark)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(filteredItems) { item in
                                    tournamentCard(item: item, isDark: isDark)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 90)
                }
            }
        }
    }

    @ViewBuilder
    private func headerSection(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("GET COURT NEWS")
                .font(.caption2.weight(.bold))
                .tracking(2)
                .foregroundColor(AppTheme.neonAccent)

            Text(store.localization.localized("tournaments_title"))
                .font(.title2.weight(.black))
                .foregroundColor(AppTheme.textPrimary(for: isDark))
        }
    }

    @ViewBuilder
    private func categoryFilterPicker(isDark: Bool) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TournamentCategory.allCases) { cat in
                    let isSelected = selectedCategory == cat
                    Button {
                        Haptics.selection()
                        withAnimation(.snappy(duration: 0.25)) {
                            selectedCategory = cat
                        }
                    } label: {
                        Text(store.localization.localized(cat.rawValue))
                            .font(.footnote.weight(.bold))
                            .foregroundColor(isSelected ? Color(hex: "0A0A0C") : AppTheme.textPrimary(for: isDark))
                            .padding(.horizontal, 16)
                            .frame(minHeight: 44)
                            .background(isSelected ? AppTheme.neonAccent : AppTheme.card(for: isDark))
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? Color.clear : AppTheme.border(for: isDark), lineWidth: 1)
                            )
                    }
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    @ViewBuilder
    private func tournamentCard(item: TournamentItem, isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: item.imageName)
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.neonAccent)

                    Text(item.categoryBadge)
                        .font(.caption2.weight(.black))
                        .foregroundColor(AppTheme.neonAccent)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 6))

                Spacer()

                Text(item.surface)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline.weight(.black))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))

                Text(item.newsSnippet)
                    .font(.subheadline)
                    .lineSpacing(2)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }

            VStack(spacing: 6) {
                detailRow(icon: "calendar", title: item.dates, isDark: isDark)
                detailRow(icon: "mappin.and.ellipse", title: item.location, isDark: isDark)

                if let prize = item.prizeMoney {
                    detailRow(
                        icon: "banknote",
                        title: "\(store.localization.localized("prize_pool")): \(prize)",
                        isDark: isDark
                    )
                }
            }
            .padding(.top, 2)
        }
        .padding(16)
        .background(AppTheme.card(for: isDark))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }

    private func detailRow(icon: String, title: String, isDark: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(AppTheme.neonAccent)
                .frame(width: 16)

            Text(title)
                .font(.caption.weight(.medium))
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            Spacer()
        }
    }

    @ViewBuilder
    private func emptyStateCard(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(store.localization.localized("no_tournaments_found"))
                .font(.headline.weight(.bold))
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            Button {
                selectedCategory = .global
            } label: {
                Text(store.localization.localized("reset_filters"))
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(Color(hex: "0A0A0C"))
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .background(AppTheme.neonAccent, in: Capsule())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
    }
}
