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
    var initialDate: Date = Date()
    @Environment(\.dismiss) private var dismiss

    @State private var selectedDate: Date
    @State private var selectedSlots: Set<String> = ["18:00 - 19:00"]
    @State private var includeEquipmentRental: Bool = false
    @State private var isHostMode: Bool = true
    @State private var participantsCount: Int = 2

    @State private var isSubmitting: Bool = false
    @State private var isBookingConfirmed: Bool = false
    @State private var bookingReference: String = ""
    @State private var validationError: String? = nil

    @State private var showVenueAssistant: Bool = false
    @State private var showQRModal: Bool = false

    private struct TimeSlotOption: Identifiable {
        let id: String
        let isAvailable: Bool
    }

    private let slotOptions: [TimeSlotOption] = [
        .init(id: "08:00 - 09:00", isAvailable: true),
        .init(id: "09:00 - 10:00", isAvailable: false),
        .init(id: "10:00 - 11:00", isAvailable: true),
        .init(id: "14:00 - 15:00", isAvailable: true),
        .init(id: "15:00 - 16:00", isAvailable: false),
        .init(id: "16:00 - 17:00", isAvailable: true),
        .init(id: "18:00 - 19:00", isAvailable: true),
        .init(id: "19:00 - 20:00", isAvailable: true),
        .init(id: "20:00 - 21:00", isAvailable: true)
    ]

    private let equipmentPrice: Int = 10

    public init(store: AppStorageStore, court: Court, initialDate: Date = Date()) {
        self.store = store
        self.court = court
        self.initialDate = initialDate
        _selectedDate = State(initialValue: initialDate)
    }

    private var orderedSelectedSlots: [String] {
        slotOptions.map(\.id).filter { selectedSlots.contains($0) }
    }

    private var courtSubtotal: Int {
        orderedSelectedSlots.count * court.pricePerHour
    }

    private var extrasSubtotal: Int {
        includeEquipmentRental ? equipmentPrice : 0
    }

    private var totalPrice: Int {
        courtSubtotal + extrasSubtotal
    }

    private var userSharePrice: Int {
        if isHostMode {
            return totalPrice
        } else {
            let count = max(participantsCount, 2)
            return Int(ceil(Double(totalPrice) / Double(count)))
        }
    }

    public var body: some View {
        let isDark = store.isDarkMode

        ZStack {
            AppTheme.bg(for: isDark).ignoresSafeArea()

            if isBookingConfirmed {
                confirmationView(isDark: isDark)
            } else {
                bookingFlowView(isDark: isDark)
            }
        }
        .sheet(isPresented: $showVenueAssistant) {
            VenueAssistantSheet(
                courtId: court.id,
                courtName: court.name,
                store: store
            )
        }
        .sheet(isPresented: $showQRModal) {
            QrPassModalView(store: store)
        }
    }

    // MARK: - Stages 1 to 3
    private func bookingFlowView(isDark: Bool) -> some View {
        let isFavorite = store.isFavorite(courtId: court.id)

        return VStack(spacing: 0) {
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

                Text(store.localization.localized("court_rental"))
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))

                Spacer()

                Button {
                    Haptics.selection()
                    store.toggleFavorite(for: court.id)
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(isFavorite ? AppTheme.statusError : AppTheme.textSecondary(for: isDark))
                        .frame(minWidth: AppTheme.minTouchTarget, minHeight: AppTheme.minTouchTarget)
                        .background(AppTheme.card(for: isDark), in: Circle())
                        .overlay(Circle().stroke(AppTheme.border(for: isDark), lineWidth: 1))
                }
                .accessibilityLabel(isFavorite ? "Remove favorite" : "Save favorite")
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    venueHeaderCard(isDark: isDark)
                    stageOneDateAndSlots(isDark: isDark)
                    stageTwoOptionalExtras(isDark: isDark)
                    stageThreePaymentOptions(isDark: isDark)

                    if let validationError {
                        ErrorStateView(message: validationError, isDark: isDark)
                    }
                }
                .padding(20)
                .padding(.bottom, 110)
            }

            bottomCheckoutBar(isDark: isDark)
        }
    }

    @ViewBuilder
    private func venueHeaderCard(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                StatusBadge(text: court.surface, icon: "sportscourt", tone: .accent, isDark: isDark)
                Spacer()
                Label(String(format: "%.1f", court.rating), systemImage: "star.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppTheme.neonAccent)
            }

            Text(court.name)
                .font(.title2.weight(.black))
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            HStack(spacing: 6) {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(AppTheme.neonAccent)
                Text("\(court.location) · \(court.distance)")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }

            Button {
                Haptics.selection()
                showVenueAssistant = true
            } label: {
                Label(store.localization.localized("rules_and_venue_faq"), systemImage: "doc.text.magnifyingglass")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppTheme.neonAccent)
                    .padding(.horizontal, 12)
                    .frame(minHeight: AppTheme.minTouchTarget)
                    .background(AppTheme.darkCard(for: isDark), in: Capsule())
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
    private func stageOneDateAndSlots(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: store.localization.localized("available_slots"),
                subtitle: store.localization.localized("select_multiple"),
                isDark: isDark
            )

            DatePicker(
                store.localization.localized("select_date"),
                selection: $selectedDate,
                in: Date()...,
                displayedComponents: [.date]
            )
            .datePickerStyle(.compact)
            .tint(AppTheme.neonAccent)
            .padding(14)
            .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.border(for: isDark), lineWidth: 1)
            )
            .onChange(of: selectedDate) { _, _ in
                validationError = nil
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(slotOptions) { slot in
                    let isSelected = selectedSlots.contains(slot.id)
                    Button {
                        guard slot.isAvailable else { return }
                        Haptics.selection()
                        validationError = nil
                        if isSelected {
                            if selectedSlots.count > 1 {
                                selectedSlots.remove(slot.id)
                            }
                        } else {
                            selectedSlots.insert(slot.id)
                        }
                    } label: {
                        VStack(spacing: 3) {
                            Text(slot.id)
                                .font(.caption2.weight(.bold))
                                .strikethrough(!slot.isAvailable)
                            Text(
                                slot.isAvailable
                                    ? store.localization.formatPrice(court.pricePerHour)
                                    : store.localization.localized("unavailable_slot")
                            )
                            .font(.caption2.weight(.medium))
                        }
                        .foregroundColor(
                            !slot.isAvailable
                                ? AppTheme.textSecondary(for: isDark).opacity(0.6)
                                : (isSelected ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                        )
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(
                            !slot.isAvailable
                                ? AppTheme.darkCard(for: isDark)
                                : (isSelected ? AppTheme.neonAccent : AppTheme.card(for: isDark)),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(isSelected ? Color.clear : AppTheme.border(for: isDark), lineWidth: 1)
                        )
                    }
                    .disabled(!slot.isAvailable)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    @ViewBuilder
    private func stageTwoOptionalExtras(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: store.localization.localized("optional_extras"), isDark: isDark)

            Toggle(isOn: $includeEquipmentRental) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.localization.localized("gear_rental_title"))
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                    Text("\(store.localization.localized("gear_rental_desc")) (+\(store.localization.formatPrice(equipmentPrice)))")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                }
            }
            .tint(AppTheme.neonAccent)
            .padding(14)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.border(for: isDark), lineWidth: 1)
            )
            .onChange(of: includeEquipmentRental) { _, _ in
                Haptics.selection()
            }
        }
    }

    @ViewBuilder
    private func stageThreePaymentOptions(isDark: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: store.localization.localized("payment_mode"), isDark: isDark)

            HStack(spacing: 10) {
                paymentModeOption(
                    title: store.localization.localized("host_pays_all"),
                    icon: "creditcard.fill",
                    isSelected: isHostMode,
                    isDark: isDark
                ) {
                    isHostMode = true
                }

                paymentModeOption(
                    title: store.localization.localized("split_payment"),
                    icon: "person.2.fill",
                    isSelected: !isHostMode,
                    isDark: isDark
                ) {
                    isHostMode = false
                }
            }

            if !isHostMode {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(store.localization.localized("participants_count"))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.textPrimary(for: isDark))
                        Spacer()
                        Text("\(participantsCount)")
                            .font(.subheadline.weight(.black))
                            .foregroundColor(AppTheme.neonAccent)
                    }

                    HStack(spacing: 8) {
                        ForEach([2, 3, 4], id: \.self) { count in
                            let selected = participantsCount == count
                            Button {
                                Haptics.selection()
                                participantsCount = count
                            } label: {
                                Text("\(count)")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundColor(selected ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                                    .frame(maxWidth: .infinity, minHeight: AppTheme.minTouchTarget)
                                    .background(selected ? AppTheme.neonAccent : AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }

                    Text(store.localization.localized("split_summary"))
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                }
                .padding(14)
                .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                )
            } else {
                Text(store.localization.localized("host_summary"))
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
            }

            // Itemized breakdown
            VStack(spacing: 6) {
                breakdownRow(
                    label: "\(store.localization.localized("court_rental")) (\(orderedSelectedSlots.count)×)",
                    value: store.localization.formatPrice(courtSubtotal),
                    isDark: isDark
                )
                if includeEquipmentRental {
                    breakdownRow(
                        label: store.localization.localized("gear_rental_title"),
                        value: store.localization.formatPrice(extrasSubtotal),
                        isDark: isDark
                    )
                }
                breakdownRow(
                    label: store.localization.localized("total_label"),
                    value: store.localization.formatPrice(totalPrice),
                    isDark: isDark,
                    isBold: true
                )
            }
            .padding(14)
            .background(AppTheme.darkCard(for: isDark), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func paymentModeOption(title: String, icon: String, isSelected: Bool, isDark: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.selection()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: icon)
                    .foregroundColor(isSelected ? AppTheme.graphiteBlack : AppTheme.neonAccent)
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundColor(isSelected ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .padding(12)
            .background(isSelected ? AppTheme.neonAccent : AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : AppTheme.border(for: isDark), lineWidth: 1)
            )
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func breakdownRow(label: String, value: String, isDark: Bool, isBold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(isBold ? .subheadline.weight(.bold) : .caption)
                .foregroundColor(isBold ? AppTheme.textPrimary(for: isDark) : AppTheme.textSecondary(for: isDark))
            Spacer()
            Text(value)
                .font(isBold ? .subheadline.weight(.black) : .caption.weight(.bold))
                .foregroundColor(isBold ? AppTheme.neonAccent : AppTheme.textPrimary(for: isDark))
        }
    }

    private func bottomCheckoutBar(isDark: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(
                    isHostMode
                        ? store.localization.localized("total_amount")
                        : store.localization.localized("your_share")
                )
                .font(.caption2.weight(.bold))
                .foregroundColor(AppTheme.textSecondary(for: isDark))

                Text(store.localization.formatPrice(userSharePrice))
                    .font(.title2.weight(.black))
                    .foregroundColor(AppTheme.neonAccent)
            }

            Spacer()

            PrimaryButton(
                title: isHostMode
                    ? store.localization.localized("confirm_booking")
                    : store.localization.localized("create_and_share"),
                icon: "checkmark.seal.fill",
                isDisabled: orderedSelectedSlots.isEmpty || isSubmitting
            ) {
                submitBooking()
            }
            .frame(maxWidth: 210)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            AppTheme.card(for: isDark)
                .overlay(Rectangle().fill(AppTheme.border(for: isDark)).frame(height: 1), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func submitBooking() {
        guard !isSubmitting else { return }
        guard !orderedSelectedSlots.isEmpty else {
            validationError = store.localization.localized("select_time_slot")
            return
        }

        isSubmitting = true
        validationError = nil
        bookingReference = "GC-\(Int.random(in: 100000...999999))"
        Haptics.notification(.success)

        withAnimation(.snappy) {
            isSubmitting = false
            isBookingConfirmed = true
        }
    }

    // MARK: - Stage 4: Confirmation
    private func confirmationView(isDark: Bool) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                Image(systemName: isHostMode ? "checkmark.circle.fill" : "person.3.fill")
                    .font(.system(size: 64, weight: .bold))
                    .foregroundColor(AppTheme.neonAccent)
                    .padding(.top, 24)

                VStack(spacing: 6) {
                    Text(
                        isHostMode
                            ? store.localization.localized("court_reserved")
                            : store.localization.localized("split_created")
                    )
                    .font(.title2.weight(.black))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                    .multilineTextAlignment(.center)

                    Text(
                        isHostMode
                            ? store.localization.localized("reservation_confirmed")
                            : store.localization.localized("split_success_desc")
                    )
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary(for: isDark))
                    .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 10) {
                    breakdownRow(label: "Reference", value: bookingReference, isDark: isDark)
                    breakdownRow(label: store.localization.localized("court_rental"), value: court.name, isDark: isDark)
                    breakdownRow(
                        label: store.localization.localized("select_date"),
                        value: "\(store.localization.formatDate(selectedDate)) · \(orderedSelectedSlots.joined(separator: ", "))",
                        isDark: isDark
                    )
                    breakdownRow(
                        label: store.localization.localized("role_label"),
                        value: isHostMode
                            ? store.localization.localized("host_full_role")
                            : "\(store.localization.localized("host_split_role")) (\(participantsCount))",
                        isDark: isDark
                    )
                    breakdownRow(
                        label: isHostMode ? store.localization.localized("total_paid") : store.localization.localized("your_share"),
                        value: store.localization.formatPrice(userSharePrice),
                        isDark: isDark,
                        isBold: true
                    )
                    Text(store.localization.localized("cancellation_policy_note"))
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                        .padding(.top, 4)
                }
                .padding(16)
                .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                        .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                )

                SecondaryButton(
                    title: store.localization.localized("qr_pass"),
                    icon: "qrcode",
                    isDark: isDark
                ) {
                    showQRModal = true
                }

                PrimaryButton(title: store.localization.localized("done"), icon: "arrow.right") {
                    dismiss()
                }
            }
            .padding(24)
        }
    }
}
