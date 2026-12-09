//
//  VenueAssistantSheet.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 07.12.2026.
//

import SwiftUI

struct VenueAssistantSheet: View {
    let courtId: String
    let courtName: String
    var store: AppStorageStore? = nil

    @State private var question = ""
    @State private var submittedQuestion: String?
    @State private var response: AskResponse?
    @State private var isLoading = false
    @State private var showCitations = false
    @State private var errorMessage: String?

    @FocusState private var isInputFocused: Bool

    private let minimumCitationScore: Double = 0.45

    private var isDark: Bool {
        store?.isDarkMode ?? true
    }

    private func localized(_ key: String, fallback: String) -> String {
        guard let store else { return fallback }
        let value = store.localization.localized(key)
        let humanizedKey = key.replacingOccurrences(of: "_", with: " ").capitalized
        return (value.isEmpty || value == key || value == humanizedKey) ? fallback : value
    }

    private var quickQuestions: [(key: String, fallback: String)] {
        [
            ("faq_cancellation", "Cancellation policy?"),
            ("faq_indoor_shoes", "Indoor shoe rules?"),
            ("faq_split_pay_deadline", "Split-pay deadline?")
        ]
    }

    private var relevantCitations: [Citation] {
        (response?.citations ?? [])
            .filter { $0.score >= minimumCitationScore }
            .sorted { $0.score > $1.score }
    }

    private var canSubmit: Bool {
        !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(courtName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.textSecondary(for: isDark))

                Text(localized("rules_and_venue_faq", fallback: "Rules & Venue FAQ"))
                    .font(.title3.bold())
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickQuestions, id: \.key) { item in
                        let label = localized(item.key, fallback: item.fallback)
                        Button {
                            Task { await submitQuestion(label) }
                        } label: {
                            Text(label)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                                .foregroundColor(AppTheme.textPrimary(for: isDark))
                                .padding(.horizontal, 14)
                                .frame(minHeight: 40)
                                .background(AppTheme.card(for: isDark), in: Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(isLoading)
                    }
                }
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if isLoading {
                        HStack(spacing: 10) {
                            ProgressView()
                                .tint(AppTheme.neonAccent)
                            Text(localized("checking_venue_rules", fallback: "Checking venue rules..."))
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(for: isDark))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
                    } else if let response {
                        VStack(alignment: .leading, spacing: 10) {
                            if let submittedQuestion {
                                Text(submittedQuestion)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(AppTheme.textSecondary(for: isDark))
                            }

                            Text(response.answer)
                                .font(.body)
                                .foregroundColor(AppTheme.textPrimary(for: isDark))
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled)

                            if let topCitation = relevantCitations.first {
                                Button {
                                    withAnimation(.snappy) { showCitations.toggle() }
                                } label: {
                                    Label(
                                        "\(topCitation.docTitle) · \(formattedScore(topCitation.score))",
                                        systemImage: showCitations ? "chevron.up" : "doc.text.magnifyingglass"
                                    )
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(AppTheme.neonAccent)
                                    .padding(.horizontal, 12)
                                    .frame(minHeight: 36)
                                    .background(AppTheme.neonAccent.opacity(0.14), in: Capsule())
                                }
                                .buttonStyle(.plain)

                                if showCitations {
                                    Text(topCitation.excerpt)
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                                        .padding(12)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 10))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                        )
                    } else if let errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)

                            if let submittedQuestion {
                                Button(localized("retry", fallback: "Retry")) {
                                    Task { await submitQuestion(submittedQuestion) }
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.neonAccent)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }

            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    TextField(
                        localized("ask_venue_placeholder", fallback: "Ask about rules, parking, rain..."),
                        text: $question
                    )
                    .focused($isInputFocused)
                    .foregroundColor(AppTheme.textPrimary(for: isDark))
                    .submitLabel(.send)
                    .onSubmit {
                        Task { await submitQuestion(question) }
                    }

                    if !question.isEmpty {
                        Button {
                            question = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(AppTheme.textSecondary(for: isDark))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                )

                Button {
                    Task { await submitQuestion(question) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(canSubmit ? AppTheme.neonAccent : AppTheme.textSecondary(for: isDark))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .disabled(!canSubmit)
                .accessibilityLabel(localized("send_question", fallback: "Send question"))
            }
        }
        .padding()
        .background(AppTheme.bg(for: isDark))
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func formattedScore(_ rawScore: Double) -> String {
        let clamped = min(max(rawScore, 0), 1)
        return "\(Int((clamped * 100).rounded()))%"
    }

    @MainActor
    private func submitQuestion(_ rawText: String) async {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isLoading else { return }

        question = ""
        isInputFocused = false
        submittedQuestion = trimmed
        isLoading = true
        errorMessage = nil
        showCitations = false
        defer { isLoading = false }

        do {
            let lang = store?.localization.currentLanguageCode
                ?? Locale.current.language.languageCode?.identifier
                ?? "en"
            response = try await APIClient.shared.askCourtAssistant(
                courtId: courtId,
                question: trimmed,
                language: lang
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
