//
//  KineticButton.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import SwiftUI

/// A high-impact, kinetic call-to-action button with spring scaling and haptics.
public struct KineticButton: View {
    let title: String
    let icon: String?
    let isPrimary: Bool
    var isDark: Bool = true
    let action: () -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPressed: Bool = false
    
    public init(
        title: String,
        icon: String? = nil,
        isPrimary: Bool = true,
        isDark: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isPrimary = isPrimary
        self.isDark = isDark
        self.action = action
    }
    
    public var body: some View {
        Button {
            Haptics.play(.medium)
            action()
        } label: {
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                        .font(.subheadline.weight(.bold))
                }
                
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .tracking(0.3)
            }
            .foregroundColor(isPrimary ? AppTheme.graphiteBlack : AppTheme.textPrimary(for: isDark))
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous)
                    .fill(isPrimary ? AppTheme.neonAccent : AppTheme.card(for: isDark))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous)
                    .stroke(isPrimary ? Color.clear : AppTheme.border(for: isDark), lineWidth: 1)
            )
            .shadow(
                color: isPrimary ? AppTheme.neonAccent.opacity(0.22) : Color.black.opacity(0.18),
                radius: isPressed ? 4 : 10,
                x: 0,
                y: isPressed ? 2 : 5
            )
        }
        .buttonStyle(KineticButtonStyle(isPressed: $isPressed, reduceMotion: reduceMotion))
    }
}

// MARK: - Button Style for Press Physics
private struct KineticButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    let reduceMotion: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect((configuration.isPressed && !reduceMotion) ? 0.97 : 1.0)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}
