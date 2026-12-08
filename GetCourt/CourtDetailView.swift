//
//  CourtDetailView.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

public struct CourtDetailView: View {
    @Bindable var store: AppStorageStore
    let court: Court
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedDate: Date = Date()
    @State private var selectedSlots: Set<String> = ["18:00 - 19:00"]
    @State private var isBookingConfirmed: Bool = false
    
    // Состояния для хоста и сплит-оплаты
    @State private var isHostMode: Bool = true // true = Хост платит полную сумму, false = Сплит с друзьями
    @State private var participantsCount: Int = 2 // Количество участников для шеринга
    
    // Состояние для RAG-ассистента правил корта
    @State private var showVenueAssistant: Bool = false
    @State private var isBookmarked: Bool = false
    
    private let availableSlots = [
        "08:00 - 09:00", "09:00 - 10:00", "10:00 - 11:00",
        "14:00 - 15:00", "15:00 - 16:00", "16:00 - 17:00",
        "18:00 - 19:00", "19:00 - 20:00", "20:00 - 21:00"
    ]
    
    private var orderedSelectedSlots: [String] {
        availableSlots.filter { selectedSlots.contains($0) }
    }
    
    private var totalPrice: Int {
        selectedSlots.count * court.pricePerHour
    }
    
    private var userSharePrice: Int {
        if isHostMode {
            return totalPrice
        } else {
            let count = max(participantsCount, 1)
            return Int(ceil(Double(totalPrice) / Double(count)))
        }
    }
    
    public var body: some View {
        ZStack {
            AppTheme.graphiteBlack.ignoresSafeArea()
            
            if isBookingConfirmed {
                successStateView
            } else {
                mainBookingView
            }
        }
        .sheet(isPresented: $showVenueAssistant) {
            VenueAssistantSheet(
                courtId: String(describing: court.id),
                courtName: court.name
            )
        }
    }
    
    private var mainBookingView: some View {
        VStack(spacing: 0) {
            // Навигационная шапка
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(12)
                        .background(AppTheme.graphiteCard)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(AppTheme.graphiteBorder, lineWidth: 1))
                }
                
                Spacer()
                
                Text(store.localization.localized("court_rental"))
                    .font(.system(size: 14, weight: .bold))
                    .tracking(2)
                    .foregroundColor(AppTheme.textSecondary)
                
                Spacer()
                
                Button(action: {
                    Haptics.selection()
                    isBookmarked.toggle()
                }) {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isBookmarked ? AppTheme.neonAccent : AppTheme.textSecondary)
                        .padding(12)
                        .background(AppTheme.graphiteCard)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(AppTheme.graphiteBorder, lineWidth: 1))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Баннер корта
                    ZStack(alignment: .bottomLeading) {
                        RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius, style: .continuous)
                            .fill(AppTheme.graphiteCard)
                            .frame(height: 180)
                            .overlay(RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius).stroke(AppTheme.graphiteBorder, lineWidth: 1))
                        
                        VStack {
                            Image(systemName: court.imageName)
                                .font(.system(size: 64))
                                .foregroundColor(AppTheme.neonAccent.opacity(0.8))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        
                        HStack {
                            Text(court.surface)
                                .font(.system(size: 11, weight: .bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(AppTheme.graphiteDark)
                                .foregroundColor(AppTheme.neonAccent)
                                .cornerRadius(8)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(AppTheme.neonAccent)
                                Text(String(format: "%.1f", court.rating))
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(AppTheme.textPrimary)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(AppTheme.graphiteDark)
                            .cornerRadius(8)
                        }
                        .padding(16)
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text(court.name)
                            .font(.system(size: 24, weight: .black))
                            .foregroundColor(AppTheme.textPrimary)
                        
                        HStack(spacing: 6) {
                            Image(systemName: "mappin.and.ellipse")
                                .foregroundColor(AppTheme.neonAccent)
                            Text("\(court.location) • \(court.distance)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        
                        // Минималистичная кнопка вызова RAG-помощника по правилам площадки
                        Button(action: {
                            Haptics.selection()
                            showVenueAssistant = true
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.system(size: 12, weight: .semibold))
                                Text("Rules & FAQ")
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .foregroundColor(AppTheme.neonAccent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(AppTheme.graphiteCard)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(AppTheme.graphiteBorder, lineWidth: 1))
                        }
                        .padding(.top, 2)
                    }
                    
                    Divider().background(AppTheme.graphiteBorder)
                    
                    // Выбор даты
                    VStack(alignment: .leading, spacing: 12) {
                        Text(store.localization.localized("select_date"))
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1.5)
                            .foregroundColor(AppTheme.textSecondary)
                        
                        DatePicker("", selection: $selectedDate, displayedComponents: [.date])
                            .datePickerStyle(.graphical)
                            .tint(AppTheme.neonAccent)
                            .padding(12)
                            .background(AppTheme.graphiteCard)
                            .cornerRadius(AppTheme.standardCornerRadius)
                            .overlay(RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius).stroke(AppTheme.graphiteBorder, lineWidth: 1))
                    }
                    
                    // Выбор тайм-слотов
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(store.localization.localized("available_slots"))
                                .font(.system(size: 11, weight: .bold))
                                .tracking(1.5)
                                .foregroundColor(AppTheme.textSecondary)
                            Spacer()
                            Text(store.localization.localized("select_multiple"))
                                .font(.system(size: 11))
                                .foregroundColor(AppTheme.neonAccent)
                        }
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(availableSlots, id: \.self) { slot in
                                let isSelected = selectedSlots.contains(slot)
                                Button(action: {
                                    Haptics.selection()
                                    if isSelected {
                                        if selectedSlots.count > 1 { selectedSlots.remove(slot) }
                                    } else {
                                        selectedSlots.insert(slot)
                                    }
                                }) {
                                    Text(slot)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(isSelected ? AppTheme.graphiteBlack : AppTheme.textPrimary)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 42)
                                        .background(isSelected ? AppTheme.neonAccent : AppTheme.graphiteCard)
                                        .cornerRadius(10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(isSelected ? Color.clear : AppTheme.graphiteBorder, lineWidth: 1)
                                        )
                                }
                            }
                        }
                    }
                    
                    Divider().background(AppTheme.graphiteBorder)
                    
                    // Блок настройки Хоста и Сплит-оплаты
                    VStack(alignment: .leading, spacing: 14) {
                        Text(store.localization.localized("payment_mode"))
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1.5)
                            .foregroundColor(AppTheme.textSecondary)
                        
                        HStack(spacing: 12) {
                            Button(action: {
                                Haptics.selection()
                                isHostMode = true
                            }) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Image(systemName: "crown.fill")
                                        .foregroundColor(isHostMode ? AppTheme.graphiteBlack : AppTheme.neonAccent)
                                    Text(store.localization.localized("host_pays_all"))
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(isHostMode ? AppTheme.graphiteBlack : AppTheme.textPrimary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(isHostMode ? AppTheme.neonAccent : AppTheme.graphiteCard)
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(isHostMode ? Color.clear : AppTheme.graphiteBorder, lineWidth: 1))
                            }
                            
                            Button(action: {
                                Haptics.selection()
                                isHostMode = false
                            }) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Image(systemName: "person.2.fill")
                                        .foregroundColor(!isHostMode ? AppTheme.graphiteBlack : AppTheme.neonAccent)
                                    Text(store.localization.localized("split_payment"))
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(!isHostMode ? AppTheme.graphiteBlack : AppTheme.textPrimary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(!isHostMode ? AppTheme.neonAccent : AppTheme.graphiteCard)
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(!isHostMode ? Color.clear : AppTheme.graphiteBorder, lineWidth: 1))
                            }
                        }
                        
                        if !isHostMode {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(store.localization.localized("participants_count"))
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Spacer()
                                    Text("\(participantsCount)👤")
                                        .font(.system(size: 14, weight: .black))
                                        .foregroundColor(AppTheme.neonAccent)
                                }
                                
                                HStack(spacing: 8) {
                                    ForEach([2, 3, 4], id: \.self) { count in
                                        Button(action: {
                                            Haptics.selection()
                                            participantsCount = count
                                        }) {
                                            Text("\(count)")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(participantsCount == count ? AppTheme.graphiteBlack : AppTheme.textPrimary)
                                                .frame(maxWidth: .infinity)
                                                .frame(height: 36)
                                                .background(participantsCount == count ? AppTheme.neonAccent : AppTheme.graphiteDark)
                                                .cornerRadius(8)
                                        }
                                    }
                                }
                                
                                Text(store.localization.localized("split_summary"))
                                    .font(.system(size: 11))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .padding(.top, 4)
                            }
                            .padding(14)
                            .background(AppTheme.graphiteCard)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.graphiteBorder, lineWidth: 1))
                        } else {
                            Text(store.localization.localized("host_summary"))
                                .font(.system(size: 11))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 100)
            }
            
            // Нижняя панель с расчетом и подтверждением
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isHostMode ? "\(store.localization.localized("total_amount")) (\(selectedSlots.count) HRS)" : store.localization.localized("your_share"))
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1)
                            .foregroundColor(AppTheme.textSecondary)
                        
                        HStack(spacing: 6) {
                            Text("€\(userSharePrice)")
                                .font(.system(size: 26, weight: .black))
                                .foregroundColor(AppTheme.neonAccent)
                            
                            if !isHostMode {
                                Text("(€\(totalPrice) total)")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    KineticButton(title: isHostMode ? store.localization.localized("confirm_booking") : store.localization.localized("create_and_share"), icon: "checkmark.seal.fill") {
                        Haptics.notification(.success)
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                            isBookingConfirmed = true
                        }
                    }
                    .frame(width: 190)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(
                    AppTheme.graphiteCard
                        .overlay(Rectangle().fill(AppTheme.graphiteBorder).frame(height: 1), alignment: .top)
                        .ignoresSafeArea(edges: .bottom)
                )
            }
        }
    }
    
    private var successStateView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(AppTheme.neonAccent.opacity(0.15))
                    .frame(width: 120, height: 120)
                    .blur(radius: 20)
                
                Image(systemName: isHostMode ? "checkmark.circle.fill" : "person.3.fill")
                    .font(.system(size: 72, weight: .bold))
                    .foregroundColor(AppTheme.neonAccent)
            }
            
            VStack(spacing: 8) {
                Text(isHostMode ? store.localization.localized("court_reserved") : store.localization.localized("split_created"))
                    .font(.system(size: 24, weight: .black))
                    .tracking(1)
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(isHostMode ? store.localization.localized("reservation_confirmed") : store.localization.localized("split_success_desc"))
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(store.localization.localized("role_label"))
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text(isHostMode ? store.localization.localized("host_full_role") : "\(store.localization.localized("host_split_role")) (\(participantsCount))")
                        .bold()
                        .foregroundColor(AppTheme.textPrimary)
                }
                HStack {
                    Text(store.localization.localized("duration"))
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text("\(orderedSelectedSlots.count) hrs")
                        .bold()
                        .foregroundColor(AppTheme.textPrimary)
                }
                HStack {
                    Text(isHostMode ? store.localization.localized("total_paid") : store.localization.localized("your_share"))
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text("€\(userSharePrice)")
                        .bold()
                        .foregroundColor(AppTheme.neonAccent)
                }
            }
            .font(.system(size: 14))
            .padding(16)
            .background(AppTheme.graphiteCard)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.graphiteBorder, lineWidth: 1))
            .padding(.horizontal, 32)
            
            Spacer()
            
            KineticButton(title: store.localization.localized("done"), icon: "arrow.right", isPrimary: true) {
                dismiss()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
        }
    }
}
