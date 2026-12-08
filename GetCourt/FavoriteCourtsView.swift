//
//  FavoriteCourtsView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 06.11.2026.
//

import SwiftUI

public struct FavoriteCourtsView: View {
    let store: AppStorageStore
    @State private var selectedCourt: Court?
    
    private var favoriteCourts: [Court] {
        Court.sampleCourts.filter { store.isFavorite(courtId: "\($0.id)") }
    }
    
    public var body: some View {
        let isDark = store.isDarkMode
        
        ZStack {
            AppTheme.bg(for: isDark).ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    if favoriteCourts.isEmpty {
                        EmptyStateView(
                            icon: "heart.slash",
                            title: store.localization.localized("no_favorites"),
                            message: store.localization.localized("add_favorites_hint"),
                            isDark: isDark
                        )
                        .padding(.top, 40)
                    } else {
                        ForEach(favoriteCourts) { court in
                            CourtCardView(store: store, court: court) {
                                selectedCourt = court
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(store.localization.localized("favorite_courts_title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedCourt) { court in
            CourtDetailView(store: store, court: court)
        }
    }
}
