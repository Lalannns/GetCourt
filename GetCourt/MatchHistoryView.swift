//
//  MatchHistoryView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 05.11.2026.
//

import SwiftUI

public struct MatchHistoryView: View {
    @Bindable var store: AppStorageStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFilter: MatchFilter = .all
    @State private var showRecordScoreSheet: Bool = false
    @State private var matches: [MatchRecord] = MatchRecord.sampleRecords
    @State private var statusBanner: String?

    private struct MatchRecord: Identifiable {
        let id = UUID()
        let isWin: Bool
        let categoryLabel: String
        let duration: String
        let courtName: String
        let dateText: String
        let primarySide: String
        let primaryBadge: String?
        let primarySets: [String]
        let opponentSide: String
        let opponentBadge: String?
        let opponentSets: [String]
        let summaryNote: String

        static let sampleRecords: [MatchRecord] = [
            MatchRecord(
                isWin: true,
                categoryLabel: "1v1",
                duration: "1h 45m",
                courtName: "Almaty Tennis Club (#3)",
                dateText: "Yesterday · 19:30",
                primarySide: "Aliya Nurlan",
                primaryBadge: "4.5",
                primarySets: ["6", "7"],
                opponentSide: "Daniyar Kasymov",
                opponentBadge: "4.5",
                opponentSets: ["4", "5"],
                summaryNote: "8 aces · 68% first serve"
            ),
            MatchRecord(
                isWin: true,
                categoryLabel: "Tournament",
                duration: "2h 10m",
                courtName: "Gorky Tennis Park",
                dateText: "Oct 20 · 11:00",
                primarySide: "Aliya N.",
                primaryBadge: "4.5",
                primarySets: ["4", "6", "10"],
                opponentSide: "Madina I.",
                opponentBadge: "4.0",
                opponentSets: ["6", "3", "8"],
                summaryNote: "Quarterfinal · +45 pts"
            ),
            MatchRecord(
                isWin: false,
                categoryLabel: "1v1",
                duration: "1h 35m",
                courtName: "National Tennis Center",
                dateText: "Oct 16 · 18:00",
                primarySide: "Aliya N.",
                primaryBadge: "4.5",
                primarySets: ["6", "4"],
                opponentSide: "Arman Serikov",
                opponentBadge: "4.8",
                opponentSets: ["7", "6"],
                summaryNote: "Set 1 tiebreak · 5-7"
            ),
            MatchRecord(
                isWin: true,
                categoryLabel: "Doubles",
                duration: "1h 20m",
                courtName: "Daulet Tennis Center",
                dateText: "Oct 12 · 10:00",
                primarySide: "Aliya N. & Yerlan S.",
                primaryBadge: nil,
                primarySets: ["6", "6"],
                opponentSide: "Timur K. & Sanzhar B.",
                opponentBadge: nil,
                opponentSets: ["2", "4"],
                summaryNote: "2v2 match"
            )
        ]
    }

    enum MatchFilter: CaseIterable, Identifiable {
        case all, wins, losses
        var id: Self { self }

        func title(using localization: LocalizationService) -> String {
            switch self {
            case .all: return localization.localized("filter_all_matches")
            case .wins: return localization.localized("filter_wins")
            case .losses: return localization.localized("filter_losses")
            }
        }
    }

    private var filteredMatches: [MatchRecord] {
        matches.filter { record in
            switch selectedFilter {
            case .all: return true
            case .wins: return record.isWin
            case .losses: return !record.isWin
            }
        }
    }

    public var body: some View {
        let isDark = store.isDarkMode

        ZStack(alignment: .bottom) {
            AppTheme.bg(for: isDark).ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    topHeaderSection(isDark: isDark)

                    if let statusBanner {
                        Text(statusBanner)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.neonAccent)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
                    }

                    winRateAndRatingSection(isDark: isDark)
                    surfaceBreakdownSection(isDark: isDark)
                    matchHistorySection(isDark: isDark)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 100)
            }

            PrimaryButton(
                title: store.localization.localized("record_match_btn"),
                icon: "plus.circle.fill"
            ) {
                Haptics.play(.medium)
                showRecordScoreSheet = true
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showRecordScoreSheet) {
            RecordMatchSheet(isDark: isDark) { newMatch in
                matches.insert(newMatch, at: 0)
                statusBanner = store.localization.localized("match_recorded")
            }
        }
    }

    @ViewBuilder
    private func topHeaderSection(isDark: Bool) -> some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                    .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                    .background(AppTheme.card(for: isDark), in: Circle())
                    .overlay(Circle().stroke(AppTheme.border(for: isDark), lineWidth: 1))
            }
            .accessibilityLabel(store.localization.localized("back"))

            Spacer()

            Text(store.localization.localized("match_history_title"))
                .font(.headline.weight(.black))
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            Spacer()

            Menu {
                Button {
                    Haptics.selection()
                    statusBanner = store.localization.localized("export_ready")
                } label: {
                    Label(store.localization.localized("export_pdf"), systemImage: "square.and.arrow.up")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                    .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
            }
            .accessibilityLabel(store.localization.localized("more_actions"))
        }
    }

    @ViewBuilder
    private func winRateAndRatingSection(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: store.localization.localized("win_rate"), isDark: isDark)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("74%")
                        .font(.title.weight(.black))
                        .foregroundColor(AppTheme.neonAccent)
                    Text("28W – 10L · 38 \(store.localization.localized("games_played"))")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    StatusBadge(text: "NTRP 4.5 (+0.25)", icon: "arrow.up.right", tone: .success, isDark: isDark)
                    Text(store.localization.localized("ntrp_delta"))
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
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

    @ViewBuilder
    private func surfaceBreakdownSection(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: store.localization.localized("surface_breakdown"), isDark: isDark)

            HStack(spacing: 8) {
                surfaceBox(name: "Hard", winPct: "78%", record: "18W–5L", isDark: isDark)
                surfaceBox(name: "Clay", winPct: "66%", record: "8W–4L", isDark: isDark)
                surfaceBox(name: "Grass/Ind", winPct: "67%", record: "2W–1L", isDark: isDark)
            }
        }
    }

    private func surfaceBox(name: String, winPct: String, record: String, isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(name)
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                Spacer()
                Text(winPct)
                    .font(.caption.weight(.black))
                    .foregroundColor(AppTheme.neonAccent)
            }
            Text(record)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary(for: isDark))
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func matchHistorySection(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: store.localization.localized("match_history_title"), isDark: isDark)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MatchFilter.allCases) { filter in
                        let isSelected = selectedFilter == filter
                        Button {
                            Haptics.selection()
                            selectedFilter = filter
                        } label: {
                            Text(filter.title(using: store.localization))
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
                    }
                }
            }

            if filteredMatches.isEmpty {
                EmptyStateView(
                    icon: "tennis.racket",
                    title: store.localization.localized("no_matches_found"),
                    message: store.localization.localized("record_first_match_hint"),
                    isDark: isDark
                )
            } else {
                ForEach(filteredMatches) { record in
                    matchCard(record: record, isDark: isDark)
                }
            }
        }
    }

    private func matchCard(record: MatchRecord, isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                StatusBadge(
                    text: record.isWin ? store.localization.localized("win_badge") : store.localization.localized("loss_badge"),
                    icon: record.isWin ? "trophy.fill" : "xmark.circle.fill",
                    tone: record.isWin ? .accent : .error,
                    isDark: isDark
                )

                Text("\(record.categoryLabel) · \(record.duration)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))

                Spacer()

                Text(record.dateText)
                    .font(.caption2)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }

            Text(record.courtName)
                .font(.caption.weight(.bold))
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            scoreLine(
                name: record.primarySide,
                badge: record.primaryBadge,
                sets: record.primarySets,
                highlighted: record.isWin,
                isDark: isDark
            )

            scoreLine(
                name: record.opponentSide,
                badge: record.opponentBadge,
                sets: record.opponentSets,
                highlighted: !record.isWin,
                isDark: isDark
            )

            HStack {
                Text(record.summaryNote)
                    .font(.caption2)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))

                Spacer()

                Button {
                    Haptics.selection()
                    statusBanner = "\(store.localization.localized("rematch_btn")): \(record.opponentSide)"
                } label: {
                    Text(store.localization.localized("rematch_btn"))
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.neonAccent)
                        .padding(.horizontal, 12)
                        .frame(minHeight: AppTheme.minTouchTarget)
                }
            }
        }
        .padding(14)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }

    private func scoreLine(name: String, badge: String?, sets: [String], highlighted: Bool, isDark: Bool) -> some View {
        HStack(spacing: 8) {
            Text(name)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            if let badge {
                Text(badge)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 4))
            }

            Spacer()

            HStack(spacing: 6) {
                ForEach(Array(sets.enumerated()), id: \.offset) { _, score in
                    Text(score)
                        .font(.subheadline.weight(.black))
                        .frame(width: 28, height: 28)
                        .foregroundColor(highlighted ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                        .background(highlighted ? AppTheme.neonAccent : AppTheme.darkCard(for: isDark), in: Circle())
                }
            }
        }
    }

    private struct RecordMatchSheet: View {
        let isDark: Bool
        let onSave: (MatchRecord) -> Void
        @Environment(\.dismiss) private var dismiss

        @State private var opponentName = ""
        @State private var courtName = "Almaty Tennis Club"
        @State private var scoreSummary = "6-4, 6-3"
        @State private var didWin = true

        var body: some View {
            NavigationStack {
                Form {
                    TextField("Opponent", text: $opponentName)
                    TextField("Court", text: $courtName)
                    TextField("Score (e.g. 6-4, 6-3)", text: $scoreSummary)
                    Toggle("Won match", isOn: $didWin)
                }
                .navigationTitle("Record Match")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            let sets = scoreSummary
                                .split(separator: ",")
                                .map { $0.trimmingCharacters(in: .whitespaces) }
                            let record = MatchRecord(
                                isWin: didWin,
                                categoryLabel: "1v1",
                                duration: "1h 15m",
                                courtName: courtName.isEmpty ? "Club Court" : courtName,
                                dateText: "Today",
                                primarySide: "You",
                                primaryBadge: nil,
                                primarySets: sets.isEmpty ? ["6"] : sets,
                                opponentSide: opponentName.isEmpty ? "Opponent" : opponentName,
                                opponentBadge: nil,
                                opponentSets: didWin ? ["4"] : ["6"],
                                summaryNote: "Logged locally"
                            )
                            onSave(record)
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
