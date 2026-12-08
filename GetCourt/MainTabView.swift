//
//  MainTabView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

public enum TabItem: CaseIterable, Identifiable {
    case home, courts, radar, profile
    public var id: Self { self }
    
    func title(using localization: LocalizationService) -> String {
        switch self {
        case .home: return localization.localized("home")
        case .courts: return localization.localized("courts")
        case .radar: return localization.localized("radar")
        case .profile: return localization.localized("profile")
        }
    }
    
    var iconName: String {
        switch self {
        case .home: return "tennis.racket"
        case .courts: return "sportscourt.fill"
        case .radar: return "antenna.radiowaves.left.and.right"
        case .profile: return "person.crop.circle.fill"
        }
    }
}

public struct MainTabView: View {
    @Bindable var store: AppStorageStore
    @State private var selectedTab: TabItem = .home
    
    public init(store: AppStorageStore) {
        self.store = store
        UITabBar.appearance().isHidden = true
    }
    
    public var body: some View {
        ZStack(alignment: .bottom) {
            currentTabView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            customTabBar
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
    
    @ViewBuilder
    private var currentTabView: some View {
        switch selectedTab {
        case .home:
            HomeDashboardView(store: store, selectedTab: $selectedTab)
        case .courts:
            CourtCatalogView(store: store)
        case .radar:
            MatchRadarView(store: store)
        case .profile:
            ProfileHubView(store: store)
        }
    }
    
    private var customTabBar: some View {
        let isDark = store.isDarkMode
        return HStack {
            ForEach(TabItem.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Spacer()
                Button {
                    Haptics.selection()
                    withAnimation(.snappy(duration: 0.25)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 18, weight: .semibold))
                        Text(tab.title(using: store.localization))
                            .font(.caption2.weight(.bold))
                    }
                    .foregroundColor(
                        isSelected
                            ? (isDark ? AppTheme.neonAccent : AppTheme.textPrimary(for: false))
                            : AppTheme.textSecondary(for: isDark)
                    )
                    .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                }
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 22)
        .background(
            AppTheme.card(for: isDark)
                .overlay(
                    Rectangle()
                        .fill(AppTheme.border(for: isDark))
                        .frame(height: 1),
                    alignment: .top
                )
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
