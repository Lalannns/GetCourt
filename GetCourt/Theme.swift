//
//  Theme.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import Foundation
import SwiftUI

/// Central design tokens and color palette for GET COURT.
public struct AppTheme {
    // MARK: - Static Colors (Backward compatibility for AuthView, BookingSheetView, etc.)
    public static let neonAccent = Color(hex: "CCFF00")
    public static let graphiteBlack = Color(hex: "0A0A0C")
    public static let graphiteDark = Color(hex: "141416")
    public static let graphiteCard = Color(hex: "1C1C20")
    public static let graphiteBorder = Color(hex: "2E2E36")
    
    public static let textPrimary = Color.white
    public static let textSecondary = Color(hex: "9E9EA6")

    // MARK: - Semantic Status Colors (Always paired with icons/text, never color-only)
    public static let statusSuccess = Color(hex: "32D74B")
    public static let statusWarning = Color(hex: "FFD60A")
    public static let statusError = Color(hex: "FF453A")
    
    // MARK: - Dynamic Theme Methods
    public static func bg(for isDark: Bool) -> Color { isDark ? Color(hex: "0A0A0C") : Color(hex: "F4F4F6") }
    public static func card(for isDark: Bool) -> Color { isDark ? Color(hex: "1C1C20") : Color(hex: "FFFFFF") }
    public static func darkCard(for isDark: Bool) -> Color { isDark ? Color(hex: "141416") : Color(hex: "EAEAEF") }
    public static func border(for isDark: Bool) -> Color { isDark ? Color(hex: "2E2E36") : Color(hex: "D8D8E0") }
    public static func textPrimary(for isDark: Bool) -> Color { isDark ? Color.white : Color(hex: "111113") }
    public static func textSecondary(for isDark: Bool) -> Color { isDark ? Color(hex: "9E9EA6") : Color(hex: "5E5E66") }
    
    // MARK: - Layout Constants
    public static let standardCornerRadius: CGFloat = 16
    public static let buttonCornerRadius: CGFloat = 14
    public static let standardSpacing: CGFloat = 16
    public static let minTouchTarget: CGFloat = 44
}

// MARK: - Reusable Design System Components

public struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var isDark: Bool = true
    var action: (() -> Void)? = nil

    public init(
        title: String,
        subtitle: String? = nil,
        actionTitle: String? = nil,
        isDark: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.actionTitle = actionTitle
        self.isDark = isDark
        self.action = action
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary(for: isDark))

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                }
            }

            Spacer()

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(isDark ? AppTheme.neonAccent : AppTheme.textPrimary(for: false))
                        .frame(minHeight: AppTheme.minTouchTarget)
                }
            }
        }
    }
}

public struct StatusBadge: View {
    public enum Tone {
        case accent, success, warning, error, neutral
    }

    let text: String
    let icon: String
    let tone: Tone
    var isDark: Bool = true

    public init(text: String, icon: String, tone: Tone, isDark: Bool = true) {
        self.text = text
        self.icon = icon
        self.tone = tone
        self.isDark = isDark
    }

    private var foreground: Color {
        switch tone {
        case .accent: return isDark ? AppTheme.neonAccent : Color(hex: "111113")
        case .success: return AppTheme.statusSuccess
        case .warning: return AppTheme.statusWarning
        case .error: return AppTheme.statusError
        case .neutral: return AppTheme.textSecondary(for: isDark)
        }
    }

    private var background: Color {
        switch tone {
        case .accent: return AppTheme.neonAccent.opacity(isDark ? 0.16 : 0.35)
        case .success: return AppTheme.statusSuccess.opacity(0.16)
        case .warning: return AppTheme.statusWarning.opacity(0.16)
        case .error: return AppTheme.statusError.opacity(0.16)
        case .neutral: return AppTheme.darkCard(for: isDark)
        }
    }

    public var body: some View {
        Label(text, systemImage: icon)
            .font(.caption2.weight(.bold))
            .foregroundColor(foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(background, in: Capsule())
    }
}

public struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isDisabled: Bool = false
    let action: () -> Void

    public init(title: String, icon: String? = nil, isDisabled: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isDisabled = isDisabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.subheadline.weight(.bold))
                }
                Text(title)
                    .font(.subheadline.weight(.bold))
            }
            .foregroundColor(AppTheme.graphiteBlack)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(isDisabled ? AppTheme.neonAccent.opacity(0.35) : AppTheme.neonAccent)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
        }
        .disabled(isDisabled)
    }
}

public struct SecondaryButton: View {
    let title: String
    var icon: String? = nil
    var isDark: Bool = true
    var isDisabled: Bool = false
    let action: () -> Void

    public init(title: String, icon: String? = nil, isDark: Bool = true, isDisabled: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isDark = isDark
        self.isDisabled = isDisabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.subheadline.weight(.semibold))
                }
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundColor(AppTheme.textPrimary(for: isDark))
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(AppTheme.card(for: isDark))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius)
                    .stroke(AppTheme.border(for: isDark), lineWidth: 1)
            )
        }
        .disabled(isDisabled)
    }
}

public struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var isDark: Bool = true
    var action: (() -> Void)? = nil

    public init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        isDark: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.isDark = isDark
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2.weight(.semibold))
                .foregroundColor(AppTheme.neonAccent)

            Text(title)
                .font(.headline.weight(.bold))
                .foregroundColor(AppTheme.textPrimary(for: isDark))
                .multilineTextAlignment(.center)

            Text(message)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary(for: isDark))
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                PrimaryButton(title: actionTitle, action: action)
                    .padding(.top, 4)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
        )
    }
}

public struct LoadingStateView: View {
    let message: String
    var isDark: Bool = true

    public init(message: String, isDark: Bool = true) {
        self.message = message
        self.isDark = isDark
    }

    public var body: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(AppTheme.neonAccent)
            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textSecondary(for: isDark))
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
    }
}

public struct ErrorStateView: View {
    let message: String
    var retryTitle: String? = nil
    var isDark: Bool = true
    var retryAction: (() -> Void)? = nil

    public init(message: String, retryTitle: String? = nil, isDark: Bool = true, retryAction: (() -> Void)? = nil) {
        self.message = message
        self.retryTitle = retryTitle
        self.isDark = isDark
        self.retryAction = retryAction
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.statusError)

            if let retryTitle, let retryAction {
                SecondaryButton(title: retryTitle, icon: "arrow.clockwise", isDark: isDark, action: retryAction)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.standardCornerRadius)
                .stroke(AppTheme.statusError.opacity(0.4), lineWidth: 1)
        )
    }
}

// MARK: - Color Hex Initializer
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        
        let red = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = Double(rgbValue & 0x0000FF) / 255.0
        
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1.0)
    }
}
