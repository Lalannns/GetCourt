//
//  CourtCatalogView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

public struct CourtCatalogView: View {
    @Bindable var store: AppStorageStore
    @State private var selectedDateIndex: Int = 0
    @State private var selectedSurface: String = "all"
    @State private var searchText: String = ""
    @State private var selectedCourtForDetail: Court? = nil
    @State private var showFavoritesSheet: Bool = false

    private let surfaceKeys = [
        ("all", "filter_all"),
        ("clay", "filter_clay"),
        ("hard", "filter_hard"),
        ("indoor", "filter_indoor")
    ]

    private var selectedDate: Date {
        Calendar.current.date(byAdding: .day, value: selectedDateIndex, to: Date()) ?? Date()
    }

    private var filteredCourts: [Court] {
        Court.sampleCourts.filter { court in
            let matchesSurface = selectedSurface == "all" ||
                court.surface.localizedCaseInsensitiveContains(selectedSurface)
            let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = trimmedSearch.isEmpty ||
                court.name.localizedCaseInsensitiveContains(trimmedSearch) ||
                court.location.localizedCaseInsensitiveContains(trimmedSearch) ||
                court.surface.localizedCaseInsensitiveContains(trimmedSearch)
            return matchesSurface && matchesSearch
        }
    }

    public var body: some View {
        let isDark = store.isDarkMode

        NavigationStack {
            ZStack {
                AppTheme.bg(for: isDark).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        headerBar(isDark: isDark)
                        searchField(isDark: isDark)
                        datePickerStrip(isDark: isDark)
                        surfaceFilterScroll(isDark: isDark)

                        if filteredCourts.isEmpty {
                            EmptyStateView(
                                icon: "sportscourt",
                                title: store.localization.localized("no_courts_found"),
                                message: store.localization.localized("adjust_court_filters"),
                                actionTitle: store.localization.localized("reset_filters"),
                                isDark: isDark
                            ) {
                                searchText = ""
                                selectedSurface = "all"
                            }
                        } else {
                            ForEach(filteredCourts) { court in
                                catalogCourtCard(court: court, isDark: isDark)
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 100)
                }
            }
            .sheet(item: $selectedCourtForDetail) { court in
                CourtDetailView(store: store, court: court, initialDate: selectedDate)
            }
            .sheet(isPresented: $showFavoritesSheet) {
                NavigationStack {
                    FavoriteCourtsView(store: store)
                }
            }
        }
    }

    @ViewBuilder
    private func headerBar(isDark: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.localization.localized("court_catalog"))
                    .font(.caption2.weight(.bold))
                    .tracking(2)
                    .foregroundColor(AppTheme.neonAccent)

                Text(store.localization.localized("courts"))
                    .font(.title2.weight(.black))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
            }

            Spacer()

            Button {
                Haptics.selection()
                showFavoritesSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: store.favoriteCourtIds.isEmpty ? "heart" : "heart.fill")
                        .foregroundColor(store.favoriteCourtIds.isEmpty ? AppTheme.textPrimary(for: isDark) : AppTheme.statusError)
                    Text("\(store.favoriteCourtIds.count)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                }
                .padding(.horizontal, 12)
                .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                .background(AppTheme.card(for: isDark), in: Capsule())
                .overlay(Capsule().stroke(AppTheme.border(for: isDark), lineWidth: 1))
            }
            .accessibilityLabel(store.localization.localized("favorite_courts_title"))
        }
    }

    @ViewBuilder
    private func searchField(isDark: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppTheme.textSecondary(for: isDark))
                .font(.subheadline)

            TextField(store.localization.localized("search_court_placeholder"), text: $searchText)
                .font(.subheadline)
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                        .frame(minWidth: 32, minHeight: 32)
                }
            }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: AppTheme.minTouchTarget)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func datePickerStrip(isDark: Bool) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(0..<10, id: \.self) { index in
                    let targetDate = Calendar.current.date(byAdding: .day, value: index, to: Date()) ?? Date()
                    let isSelected = selectedDateIndex == index
                    Button {
                        Haptics.selection()
                        selectedDateIndex = index
                    } label: {
                        VStack(spacing: 2) {
                            Text(formattedDay(for: targetDate, index: index))
                                .font(.caption2.weight(.bold))
                                .foregroundColor(isSelected ? AppTheme.graphiteBlack : AppTheme.textSecondary(for: isDark))
                            Text(formattedDayNumber(for: targetDate))
                                .font(.headline.weight(.black))
                                .foregroundColor(isSelected ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                            Text(formattedMonth(for: targetDate))
                                .font(.caption2.weight(.medium))
                                .foregroundColor(isSelected ? AppTheme.graphiteBlack.opacity(0.8) : AppTheme.textSecondary(for: isDark))
                        }
                        .frame(width: 64, height: 68)
                        .background(isSelected ? AppTheme.neonAccent : AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isSelected ? Color.clear : AppTheme.border(for: isDark), lineWidth: 1)
                        )
                    }
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    private func formattedDay(for date: Date, index: Int) -> String {
        if index == 0 {
            switch store.localization.currentLanguage {
            case .russian: return "СЕГОДНЯ"
            case .kazakh: return "БҮГІН"
            case .english: return "TODAY"
            }
        }
        let formatter = DateFormatter()
        formatter.locale = store.localization.currentLanguage.locale
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).uppercased()
    }

    private func formattedDayNumber(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private func formattedMonth(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = store.localization.currentLanguage.locale
        formatter.dateFormat = "MMM"
        return formatter.string(from: date)
    }

    @ViewBuilder
    private func surfaceFilterScroll(isDark: Bool) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(surfaceKeys, id: \.0) { key, titleKey in
                    let isSelected = selectedSurface == key
                    Button {
                        Haptics.selection()
                        selectedSurface = key
                    } label: {
                        Text(store.localization.localized(titleKey))
                            .font(.caption.weight(.bold))
                            .foregroundColor(isSelected ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                            .padding(.horizontal, 14)
                            .frame(minHeight: AppTheme.minTouchTarget)
                            .background(isSelected ? AppTheme.neonAccent : AppTheme.card(for: isDark), in: Capsule())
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
    private func catalogCourtCard(court: Court, isDark: Bool) -> some View {
        let isFav = store.isFavorite(courtId: court.id)

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppTheme.darkCard(for: isDark))
                        .frame(width: 56, height: 56)

                    Image(systemName: court.imageName)
                        .font(.title2)
                        .foregroundColor(AppTheme.neonAccent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(court.name)
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))

                    Text("\(court.location) · \(court.distance)")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))

                    HStack(spacing: 8) {
                        StatusBadge(text: court.surface, icon: "sportscourt", tone: .neutral, isDark: isDark)
                        StatusBadge(
                            text: court.isAvailable
                                ? store.localization.localized("available_today")
                                : store.localization.localized("limited_slots"),
                            icon: court.isAvailable ? "checkmark.circle.fill" : "clock.badge.exclamationmark",
                            tone: court.isAvailable ? .success : .warning,
                            isDark: isDark
                        )
                    }
                }

                Spacer()

                Button {
                    Haptics.play(.medium)
                    store.toggleFavorite(for: court.id)
                } label: {
                    Image(systemName: isFav ? "heart.fill" : "heart")
                        .font(.headline)
                        .foregroundColor(isFav ? AppTheme.statusError : AppTheme.textSecondary(for: isDark))
                        .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                }
                .accessibilityLabel(isFav ? "Remove from favorites" : "Add to favorites")
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Label(String(format: "%.1f", court.rating), systemImage: "star.fill")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.neonAccent)

                    Text(store.localization.formatHourlyRate(court.pricePerHour))
                        .font(.subheadline.weight(.black))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                }

                Spacer()

                Button {
                    Haptics.selection()
                    selectedCourtForDetail = court
                } label: {
                    Text(store.localization.localized("select_time_slot"))
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.graphiteBlack)
                        .padding(.horizontal, 16)
                        .frame(minHeight: AppTheme.minTouchTarget)
                        .background(AppTheme.neonAccent, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(16)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }
}
