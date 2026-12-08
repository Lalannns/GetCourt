//
//  MatchRadarView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

public struct MatchRadarView: View {
    @Bindable var store: AppStorageStore
    @State private var isLoading: Bool = false
    @State private var allPlayers: [Player] = Player.samplePlayers
    @State private var selectedSurface: String = "All"
    @State private var availableOnly: Bool = false
    @State private var challengedPlayerIDs: Set<UUID> = []
    @State private var refreshTask: Task<Void, Never>?

    private let surfaces = ["All", "Hard Court", "Clay", "Indoor Hard", "Grass"]

    private var filteredPlayers: [Player] {
        allPlayers.filter { player in
            let matchesSurface = selectedSurface == "All" ||
                player.preferredSurface.localizedCaseInsensitiveContains(selectedSurface)
            let matchesAvailability = !availableOnly || player.isAvailableNow
            return matchesSurface && matchesAvailability
        }
    }

    public var body: some View {
        let isDark = store.isDarkMode

        ZStack {
            AppTheme.bg(for: isDark).ignoresSafeArea()

            VStack(spacing: 12) {
                headerSection(isDark: isDark)
                filterBar(isDark: isDark)

                if isLoading {
                    LoadingStateView(
                        message: store.localization.localized("finding_players"),
                        isDark: isDark
                    )
                    .padding(.horizontal, 20)
                    Spacer()
                } else if filteredPlayers.isEmpty {
                    EmptyStateView(
                        icon: "person.2.slash",
                        title: store.localization.localized("no_players_found"),
                        message: store.localization.localized("adjust_filters_hint"),
                        actionTitle: store.localization.localized("reset_filters"),
                        isDark: isDark
                    ) {
                        selectedSurface = "All"
                        availableOnly = false
                    }
                    .padding(.horizontal, 20)
                    Spacer()
                } else {
                    playersListView(isDark: isDark)
                }
            }
        }
        .onDisappear {
            refreshTask?.cancel()
        }
    }

    @ViewBuilder
    private func headerSection(isDark: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.localization.localized("player_matchmaker"))
                    .font(.caption2.weight(.bold))
                    .tracking(2)
                    .foregroundColor(AppTheme.neonAccent)

                Text(store.localization.localized("find_opponent_title"))
                    .font(.title2.weight(.black))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
            }

            Spacer()

            Button {
                Haptics.selection()
                triggerRefresh()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                    .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                    .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                    )
            }
            .disabled(isLoading)
            .accessibilityLabel(store.localization.localized("refresh_players"))
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    @ViewBuilder
    private func filterBar(isDark: Bool) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    Haptics.selection()
                    availableOnly.toggle()
                } label: {
                    Label(
                        store.localization.localized("available_today"),
                        systemImage: availableOnly ? "checkmark.circle.fill" : "clock"
                    )
                    .font(.caption.weight(.bold))
                    .foregroundColor(availableOnly ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                    .padding(.horizontal, 12)
                    .frame(minHeight: AppTheme.minTouchTarget)
                    .background(availableOnly ? AppTheme.neonAccent : AppTheme.card(for: isDark), in: Capsule())
                    .overlay(
                        Capsule()
                            .stroke(availableOnly ? Color.clear : AppTheme.border(for: isDark), lineWidth: 1)
                    )
                }

                ForEach(surfaces, id: \.self) { surface in
                    let isSelected = selectedSurface == surface
                    Button {
                        Haptics.selection()
                        selectedSurface = surface
                    } label: {
                        Text(surface == "All" ? store.localization.localized("all_surfaces") : surface)
                            .font(.caption.weight(.bold))
                            .foregroundColor(isSelected ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                            .padding(.horizontal, 12)
                            .frame(minHeight: AppTheme.minTouchTarget)
                            .background(isSelected ? AppTheme.neonAccent : AppTheme.card(for: isDark), in: Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? Color.clear : AppTheme.border(for: isDark), lineWidth: 1)
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private func playersListView(isDark: Bool) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(
                    title: "\(store.localization.localized("nearby_opponents")) (\(filteredPlayers.count))",
                    isDark: isDark
                )

                ForEach(filteredPlayers) { player in
                    let isChallenged = challengedPlayerIDs.contains(player.id)

                    HStack(spacing: 14) {
                        Image(systemName: player.avatarIcon)
                            .font(.system(size: 42))
                            .foregroundColor(AppTheme.textSecondary(for: isDark))
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(player.name)
                                .font(.headline.weight(.bold))
                                .foregroundColor(AppTheme.textPrimary(for: isDark))

                            Text("NTRP \(player.ntrpLevel) · \(player.distance)")
                                .font(.caption.weight(.medium))
                                .foregroundColor(AppTheme.textSecondary(for: isDark))

                            HStack(spacing: 8) {
                                StatusBadge(
                                    text: player.preferredSurface,
                                    icon: "tennis.racket",
                                    tone: .accent,
                                    isDark: isDark
                                )
                                Text(player.availabilityLabel)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundColor(AppTheme.textSecondary(for: isDark))
                            }
                        }

                        Spacer()

                        Button {
                            Haptics.play(.medium)
                            if isChallenged {
                                challengedPlayerIDs.remove(player.id)
                            } else {
                                challengedPlayerIDs.insert(player.id)
                            }
                        } label: {
                            Text(
                                isChallenged
                                    ? store.localization.localized("challenged")
                                    : store.localization.localized("challenge")
                            )
                            .font(.caption.weight(.bold))
                            .foregroundColor(isChallenged ? AppTheme.textPrimary(for: isDark) : AppTheme.graphiteBlack)
                            .padding(.horizontal, 12)
                            .frame(minHeight: AppTheme.minTouchTarget)
                            .background(
                                isChallenged ? AppTheme.darkCard(for: isDark) : AppTheme.neonAccent,
                                in: RoundedRectangle(cornerRadius: 10)
                            )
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
            .padding(.horizontal, 20)
            .padding(.bottom, 90)
        }
    }

    private func triggerRefresh() {
        refreshTask?.cancel()
        isLoading = true
        refreshTask = Task {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            allPlayers = Player.samplePlayers
            isLoading = false
        }
    }
}
