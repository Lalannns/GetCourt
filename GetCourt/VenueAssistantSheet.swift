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
    @State private var response: AskResponse?
    @State private var isLoading = false
    @State private var showCitations = false
    @State private var errorMessage: String?

    private var isDark: Bool {
        store?.isDarkMode ?? true
    }

    private func localized(_ key: String, fallback: String) -> String {
        guard let store else { return fallback }
        let value = store.localization.localized(key)
        return (value.isEmpty || value == key) ? fallback : value
    }

    private var quickQuestions: [(key: String, fallback: String)] {
        [
            ("faq_cancellation", "Cancellation policy?"),
            ("faq_indoor_shoes", "Indoor shoe rules?"),
            ("faq_split_pay_deadline", "Split-pay deadline?")
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(courtName)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary(for: isDark))

            Text(localized("rules_and_venue_faq", fallback: "Rules & Venue FAQ"))
                .font(.title3.bold())
                .foregroundColor(AppTheme.textPrimary(for: isDark))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickQuestions, id: \.key) { item in
                        let label = localized(item.key, fallback: item.fallback)
                        Button {
                            question = label
                            Task { await submitQuestion() }
                        } label: {
                            Text(label)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(AppTheme.textPrimary(for: isDark))
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(AppTheme.card(for: isDark), in: Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(AppTheme.border(for: isDark), lineWidth: 1)
                                )
                        }
                        .disabled(isLoading)
                    }
                }
            }

            if isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(AppTheme.neonAccent)
                    Text(localized("checking_venue_rules", fallback: "Checking venue rules..."))
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary(for: isDark))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)
            } else if let response {
                VStack(alignment: .leading, spacing: 10) {
                    Text(response.answer)
                        .font(.body)
                        .foregroundColor(AppTheme.textPrimary(for: isDark))
                        .fixedSize(horizontal: false, vertical: true)

                    if let topCitation = response.citations.first {
                        Button {
                            withAnimation(.snappy) { showCitations.toggle() }
                        } label: {
                            Label(
                                "\(topCitation.docTitle) · \(Int(topCitation.score * 100))%",
                                systemImage: showCitations ? "chevron.up" : "doc.text.magnifyingglass"
                            )
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.neonAccent)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 44)
                            .background(AppTheme.neonAccent.opacity(0.14), in: Capsule())
                        }

                        if showCitations {
                            Text(topCitation.excerpt)
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary(for: isDark))
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(AppTheme.card(for: isDark), in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            } else if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Spacer(minLength: 4)

            HStack(spacing: 8) {
                TextField(
                    localized("ask_venue_placeholder", fallback: "Ask about rules, parking, rain..."),
                    text: $question
                )
                .textFieldStyle(.roundedBorder)
                .submitLabel(.send)
                .onSubmit { Task { await submitQuestion() } }

                Button {
                    Task { await submitQuestion() }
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

    private var canSubmit: Bool {
        !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }

    private func submitQuestion() async {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isLoading else { return }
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
