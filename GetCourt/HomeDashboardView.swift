//
//  HomeDashboardView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

public struct HomeDashboardView: View {
    @Bindable var store: AppStorageStore
    @Binding var selectedTab: TabItem
    @State private var selectedCourtForBooking: Court? = nil
    @State private var showQRModal: Bool = false
    @State private var navigateToTournaments: Bool = false
    
    public var body: some View {
        let isDark = store.isDarkMode

        NavigationStack {
            ZStack {
                AppTheme.bg(for: isDark).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        headerSection(isDark: isDark)
                        upcomingMatchCard(isDark: isDark)
                        primaryActionsSection(isDark: isDark)
                        nearbyCourtsSection(isDark: isDark)
                        compactEventsLink(isDark: isDark)
                    }
                    .padding(20)
                    .padding(.bottom, 90)
                }
            }
            .navigationDestination(isPresented: $navigateToTournaments) {
                TournamentsView(store: store)
            }
            .sheet(item: $selectedCourtForBooking) { court in
                CourtDetailView(store: store, court: court)
            }
            .sheet(isPresented: $showQRModal) {
                QrPassModalView(store: store)
            }
        }
    }
    
    @ViewBuilder
    private func headerSection(isDark: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("GET COURT")
                    .font(.caption2.weight(.bold))
                    .tracking(2)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))

                HStack(spacing: 8) {
                    Text(store.localization.localized("hello_user"))
                        .font(.title2.weight(.black))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))

                    StatusBadge(text: "NTRP 4.5", icon: "tennis.racket", tone: .accent, isDark: isDark)
                }
            }
            
            Spacer()
            
            Button {
                Haptics.selection()
                selectedTab = .profile
            } label: {
                Image(systemName: "person.crop.circle.fill")
                    .font(.title2)
                    .foregroundColor(AppTheme.neonAccent)
                    .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                    .background(AppTheme.card(for: isDark), in: Circle())
                    .overlay(Circle().stroke(AppTheme.border(for: isDark), lineWidth: 1))
            }
            .accessibilityLabel(store.localization.localized("profile"))
        }
    }
    
    @ViewBuilder
    private func upcomingMatchCard(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                StatusBadge(
                    text: store.localization.localized("active_game"),
                    icon: "calendar.badge.clock",
                    tone: .accent,
                    isDark: isDark
                )

                Spacer()

                Text(store.localization.localized("time_left"))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Almaty Tennis Club · Court #3")
                    .font(.headline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))

                Text("Hard Acrylic · 18:00 – 19:30")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }
            
            PrimaryButton(
                title: store.localization.localized("qr_pass"),
                icon: "qrcode"
            ) {
                Haptics.play(.medium)
                showQRModal = true
            }
        }
        .padding(16)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }
    
    @ViewBuilder
    private func primaryActionsSection(isDark: Bool) -> some View {
        VStack(spacing: 10) {
            PrimaryButton(
                title: store.localization.localized("book_court_btn"),
                icon: "sportscourt.fill"
            ) {
                Haptics.selection()
                selectedTab = .courts
            }

            SecondaryButton(
                title: store.localization.localized("find_opponent"),
                icon: "person.2.fill",
                isDark: isDark
            ) {
                Haptics.selection()
                selectedTab = .radar
            }
        }
    }
    
    @ViewBuilder
    private func nearbyCourtsSection(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: store.localization.localized("nearby_courts"),
                actionTitle: store.localization.localized("more"),
                isDark: isDark
            ) {
                selectedTab = .courts
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Court.sampleCourts) { court in
                        Button {
                            selectedCourtForBooking = court
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    StatusBadge(
                                        text: court.surface,
                                        icon: "sportscourt",
                                        tone: .neutral,
                                        isDark: isDark
                                    )
                                    Spacer()
                                    Label(String(format: "%.1f", court.rating), systemImage: "star.fill")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(AppTheme.neonAccent)
                                }

                                Text(court.name)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                                    .lineLimit(1)

                                Text(court.location)
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textSecondary(for: isDark))
                                    .lineLimit(1)

                                HStack {
                                    Text(store.localization.formatHourlyRate(6500))
                                        .font(.subheadline.weight(.black))
                                        .foregroundColor(AppTheme.neonAccent)
                                    Spacer()
                                    Text(store.localization.localized("view_details"))
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                                }
                                .padding(.top, 2)
                            }
                            .frame(width: 240, alignment: .leading)
                            .padding(14)
                            .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                                    .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func compactEventsLink(isDark: Bool) -> some View {
        Button {
            Haptics.selection()
            navigateToTournaments = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "trophy.fill")
                    .font(.headline)
                    .foregroundColor(AppTheme.neonAccent)
                    .frame(width: 36, height: 36)
                    .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {
                    Text(store.localization.localized("tournaments"))
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                    Text(store.localization.localized("tournament_name"))
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }
            .padding(14)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                    .stroke(AppTheme.border(for: isDark), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - QR Pass Sheet Component (Outside HomeDashboardView)
struct QrPassModalView: View {
    @Bindable var store: AppStorageStore
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        let isDark = store.isDarkMode

        VStack(spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("QR PASS")
                        .font(.caption2.weight(.bold))
                        .tracking(1.5)
                        .foregroundColor(AppTheme.neonAccent)
                    Text("Almaty Tennis Club")
                        .font(.title3.weight(.black))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                }
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                        .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                }
            }
            
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.darkCard(for: isDark))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                    )
                
                Image("club_qr_pass")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 190, height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(20)
            }
            .frame(height: 230)
            
            VStack(spacing: 4) {
                Text("Court #3 · Hard Acrylic")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                Text(store.localization.localized("qr_turnstile_hint"))
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }
            
            PrimaryButton(title: store.localization.localized("close_pass")) {
                Haptics.play(.medium)
                dismiss()
            }
        }
        .padding(20)
        .background(AppTheme.card(for: isDark))
        .presentationDetents([.fraction(0.62)])
        .presentationDragIndicator(.visible)
    }
}
