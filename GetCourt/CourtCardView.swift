//
//  CourtCardView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

public struct CourtCardView: View {
    @Bindable var store: AppStorageStore
    let court: Court
    let onBook: () -> Void
    
    public var body: some View {
        let isDark = store.isDarkMode

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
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
                    
                    Text(court.location)
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(AppTheme.neonAccent)
                    Text(String(format: "%.1f", court.rating))
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 8))
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(court.surface)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                    
                    Text(store.localization.formatHourlyRate(court.pricePerHour))
                        .font(.subheadline.weight(.black))
                        .foregroundColor(AppTheme.neonAccent)
                }
                
                Spacer()
                
                Button {
                    Haptics.play(.light)
                    onBook()
                } label: {
                    Text(store.localization.localized("book_court_btn"))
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
            RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius, style: .continuous)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }
}
