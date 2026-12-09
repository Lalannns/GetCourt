//
//  ProfileHubView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

public struct ProfileHubView: View {
    @Bindable var store: AppStorageStore
    @State private var hapticsEnabled: Bool = true
    @State private var radarActive: Bool = true

    public var body: some View {
        let isDark = store.isDarkMode

        NavigationStack {
            ZStack {
                AppTheme.bg(for: isDark).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        topHeaderSection(isDark: isDark)
                        playerIdentitySection(isDark: isDark)
                        matchPerformanceLinkSection(isDark: isDark)
                        settingsSection(isDark: isDark)
                        logOutSection(isDark: isDark)
                    }
                    .padding(20)
                    .padding(.bottom, 90)
                }
            }
        }
    }

    @ViewBuilder
    private func topHeaderSection(isDark: Bool) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("GET COURT")
                    .font(.caption2.weight(.bold))
                    .tracking(2)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))

                Text(store.localization.localized("profile_title"))
                    .font(.title2.weight(.black))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
            }

            Spacer()

            StatusBadge(
                text: "NTRP 4.5",
                icon: "tennis.racket",
                tone: .accent,
                isDark: isDark
            )
        }
    }

    @ViewBuilder
    private func playerIdentitySection(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: store.localization.localized("player_profile"), isDark: isDark)

            VStack(spacing: 14) {
                HStack(spacing: 14) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 56))
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("Allan Djokovic")
                                .font(.headline.weight(.black))
                                .foregroundColor(AppTheme.textPrimary(for: isDark))

                            StatusBadge(text: "NTRP 4.5", icon: "checkmark", tone: .accent, isDark: isDark)
                        }

                        Text("Right-handed · Hard & Clay")
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textSecondary(for: isDark))
                    }

                    Spacer()
                }

                Toggle(isOn: $radarActive) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.localization.localized("sparring_active"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.textPrimary(for: isDark))
                        Text(store.localization.localized("seeking_partner"))
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary(for: isDark))
                    }
                }
                .tint(AppTheme.neonAccent)
                .frame(minHeight: AppTheme.minTouchTarget)
                .onChange(of: radarActive) { _, _ in
                    if hapticsEnabled { Haptics.selection() }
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
    private func matchPerformanceLinkSection(isDark: Bool) -> some View {
        NavigationLink(destination: MatchHistoryView(store: store)) {
            HStack(spacing: 12) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.headline)
                    .foregroundColor(AppTheme.neonAccent)
                    .frame(width: 36, height: 36)
                    .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {
                    Text(store.localization.localized("match_history"))
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                    Text(store.localization.localized("match_history_sub"))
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
            .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.border(for: isDark), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func settingsSection(isDark: Bool) -> some View {
        VStack(spacing: 8) {
            languageRow(isDark: isDark)

            toggleRow(
                icon: "iphone.gen3",
                title: store.localization.localized("ios_haptics"),
                subtitle: store.localization.localized("ios_haptics_sub"),
                isOn: $hapticsEnabled,
                isDark: isDark
            )

            toggleRow(
                icon: "moon.fill",
                title: store.localization.localized("dark_mode"),
                subtitle: store.localization.localized("dark_mode_sub"),
                isOn: Binding(
                    get: { store.isDarkMode },
                    set: { newValue in
                        if hapticsEnabled { Haptics.selection() }
                        store.isDarkMode = newValue
                    }
                ),
                isDark: isDark
            )
        }
    }

    @ViewBuilder
    private func languageRow(isDark: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "globe")
                .font(.headline)
                .foregroundColor(AppTheme.neonAccent)
                .frame(width: 36, height: 36)
                .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 10))

            Text(store.localization.localized("select_language"))
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppTheme.textPrimary(for: isDark))
                .lineLimit(1)

            Spacer()

            Menu {
                ForEach(AppLanguage.allCases) { lang in
                    Button {
                        if hapticsEnabled { Haptics.selection() }
                        store.localization.currentLanguage = lang
                    } label: {
                        HStack {
                            Text(lang.rawValue)
                            if store.localization.currentLanguage == lang {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(store.localization.currentLanguage.rawValue)
                        .font(.subheadline.weight(.semibold))
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                }
                .foregroundColor(AppTheme.textPrimary(for: isDark))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .frame(minHeight: AppTheme.minTouchTarget)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func logOutSection(isDark: Bool) -> some View {
        VStack(spacing: 12) {
            Button {
                if hapticsEnabled { Haptics.notification(.warning) }
                store.logout()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.subheadline.weight(.bold))
                    Text(store.localization.localized("logout"))
                        .font(.subheadline.weight(.bold))
                }
                .foregroundColor(AppTheme.statusError)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius)
                        .stroke(AppTheme.statusError.opacity(0.35), lineWidth: 1)
                )
            }

            Text(store.localization.localized("version_info"))
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary(for: isDark))
                .frame(maxWidth: .infinity)
        }
        .padding(.top, 4)
    }

    private func toggleRow(icon: String, title: String, subtitle: String, isOn: Binding<Bool>, isDark: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundColor(AppTheme.neonAccent)
                .frame(width: 36, height: 36)
                .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }

            Spacer()

            Toggle(title, isOn: isOn)
                .tint(AppTheme.neonAccent)
                .labelsHidden()
        }
        .padding(12)
        .frame(minHeight: AppTheme.minTouchTarget)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }
}


