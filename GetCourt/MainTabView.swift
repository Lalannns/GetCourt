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
        case .home: return "house.fill"
        case .courts: return "sportscourt.fill"
        case .radar: return "antenna.radiowaves.left.and.right"
        case .profile: return "person.crop.circle.fill"
        }
    }
}

public struct MainTabView: View {
    @Bindable var store: AppStorageStore
    @State private var selectedTab: TabItem = .home
    @State private var scrubbedTab: TabItem?
    @State private var isHoldingBar = false
    @State private var dragOffsetX: CGFloat = 0

    @Namespace private var tabGlassNamespace

    public init(store: AppStorageStore) {
        self.store = store
        UITabBar.appearance().isHidden = true
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            currentTabView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.snappy(duration: 0.28, extraBounce: 0.08), value: selectedTab)

            liquidGlassTabBar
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

    private var highlightedTab: TabItem {
        scrubbedTab ?? selectedTab
    }

    private var liquidGlassTabBar: some View {
        let isDark = store.isDarkMode
        let tabs = TabItem.allCases

        return GeometryReader { proxy in
            let horizontalInset: CGFloat = 16
            let innerPadding: CGFloat = 6
            let barWidth = max(proxy.size.width - horizontalInset * 2, 1)
            let slotWidth = max((barWidth - innerPadding * 2) / CGFloat(tabs.count), 1)
            let activeIndex = tabs.firstIndex(of: highlightedTab) ?? 0
            let baseCenterX = innerPadding + slotWidth * (CGFloat(activeIndex) + 0.5)
            let liveCenterX = min(
                max(baseCenterX + (isHoldingBar ? dragOffsetX : 0), innerPadding + slotWidth * 0.5),
                barWidth - innerPadding - slotWidth * 0.5
            )

            ZStack(alignment: .leading) {
                // Sliding liquid glass indicator pill that expands when holding/scrubbing
                Capsule()
                    .fill(AppTheme.neonAccent.opacity(isHoldingBar ? (isDark ? 0.28 : 0.24) : (isDark ? 0.16 : 0.14)))
                    .frame(
                        width: max(slotWidth - (isHoldingBar ? 2 : 8), 44),
                        height: isHoldingBar ? 54 : 46
                    )
                    .overlay {
                        Capsule()
                            .stroke(
                                AppTheme.neonAccent.opacity(isHoldingBar ? 0.65 : 0.25),
                                lineWidth: isHoldingBar ? 1.25 : 0.75
                            )
                    }
                    .shadow(
                        color: AppTheme.neonAccent.opacity(isHoldingBar ? 0.28 : 0.08),
                        radius: isHoldingBar ? 12 : 4,
                        y: isHoldingBar ? 3 : 1
                    )
                    .position(x: liveCenterX, y: 31)
                    .scaleEffect(
                        x: isHoldingBar ? 1.08 : 1.0,
                        y: isHoldingBar ? 1.06 : 1.0
                    )
                    .animation(.interactiveSpring(response: 0.26, dampingFraction: 0.72), value: isHoldingBar)
                    .animation(.interactiveSpring(response: 0.24, dampingFraction: 0.78), value: highlightedTab)

                HStack(spacing: 0) {
                    ForEach(tabs) { tab in
                        let isHighlighted = highlightedTab == tab
                        let isCurrent = selectedTab == tab

                        Button {
                            commitSelection(tab)
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: tab.iconName)
                                    .font(.system(size: isHighlighted && isHoldingBar ? 20 : 18, weight: .semibold))
                                    .scaleEffect(isHighlighted && isHoldingBar ? 1.12 : 1.0)

                                Text(tab.title(using: store.localization))
                                    .font(.caption2.weight(.bold))
                                    .lineLimit(1)
                            }
                            .foregroundColor(
                                isHighlighted
                                    ? (isDark ? AppTheme.neonAccent : AppTheme.textPrimary(for: false))
                                    : AppTheme.textSecondary(for: isDark)
                            )
                            .frame(width: slotWidth, height: 50)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isCurrent ? .isSelected : [])
                    }
                }
                .padding(.horizontal, innerPadding)
            }
            .frame(width: barWidth, height: 62)
            .scaleEffect(isHoldingBar ? 1.02 : 1.0)
            .animation(.interactiveSpring(response: 0.28, dampingFraction: 0.74), value: isHoldingBar)
            .background {
                glassCapsuleBackground(isDark: isDark)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let startIndex = tabs.firstIndex(of: selectedTab) ?? 0
                        let startCenterX = innerPadding + slotWidth * (CGFloat(startIndex) + 0.5)
                        let pointerX = startCenterX + value.translation.width

                        // Enter hold/scrub mode on long travel or sustained press
                        if !isHoldingBar && (abs(value.translation.width) > 6 || abs(value.translation.height) > 6 || value.time.timeIntervalSinceNow < -0.18) {
                            isHoldingBar = true
                            Haptics.selection()
                        }

                        if isHoldingBar {
                            dragOffsetX = value.translation.width
                            let rawIndex = Int(floor((pointerX - innerPadding) / slotWidth))
                            let clampedIndex = min(max(rawIndex, 0), tabs.count - 1)
                            let candidate = tabs[clampedIndex]

                            if scrubbedTab != candidate {
                                scrubbedTab = candidate
                                Haptics.selection()
                            }
                        }
                    }
                    .onEnded { value in
                        defer {
                            withAnimation(.snappy(duration: 0.25)) {
                                isHoldingBar = false
                                dragOffsetX = 0
                                scrubbedTab = nil
                            }
                        }

                        if isHoldingBar, let target = scrubbedTab {
                            commitSelection(target)
                        } else {
                            let tapIndex = min(
                                max(Int(floor((value.location.x - innerPadding) / slotWidth)), 0),
                                tabs.count - 1
                            )
                            commitSelection(tabs[tapIndex])
                        }
                    }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.horizontal, horizontalInset)
            .padding(.bottom, 10)
        }
        .frame(height: 82)
    }

    @ViewBuilder
    private func glassCapsuleBackground(isDark: Bool) -> some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 8) {
                Capsule()
                    .fill(.clear)
                    .glassEffect(
                        .regular.tint(AppTheme.card(for: isDark).opacity(0.35)).interactive(),
                        in: .capsule
                    )
                    .glassEffectID("main-tab-bar", in: tabGlassNamespace)
            }
        } else {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                )
        }
    }

    private func commitSelection(_ tab: TabItem) {
        if selectedTab != tab {
            Haptics.selection()
            withAnimation(.snappy(duration: 0.25)) {
                selectedTab = tab
            }
        }
    }
}
