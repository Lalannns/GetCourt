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

    @State private var question = ""
    @State private var response: AskResponse?
    @State private var isLoading = false
    @State private var showCitations = false
    @State private var errorMessage: String?

    private let quickQuestions = [
        "Cancellation policy?",
        "Indoor shoe rules?",
        "Split-pay deadline?"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(courtName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            Text("Rules & Venue FAQ")
                .font(.title3.bold())

            // Zero-prompt quick chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickQuestions, id: \.self) { chip in
                        Button(chip) {
                            question = chip
                            Task { await submitQuestion() }
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.thinMaterial, in: Capsule())
                    }
                }
            }

            // Grounded Answer Card
            if isLoading {
                ProgressView("Checking venue rules...")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            } else if let response {
                VStack(alignment: .leading, spacing: 10) {
                    Text(response.answer)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)

                    if let topCitation = response.citations.first {
                        Button {
                            withAnimation(.snappy) { showCitations.toggle() }
                        } label: {
                            Label(
                                "\(topCitation.docTitle) · \(Int(topCitation.score * 100))% match",
                                systemImage: showCitations ? "chevron.up" : "doc.text.magnifyingglass"
                            )
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.accentColor.opacity(0.12), in: Capsule())
                        }

                        if showCitations {
                            Text(topCitation.excerpt)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            } else if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Spacer(minLength: 4)

            // Single minimal input bar
            HStack(spacing: 8) {
                TextField("Ask about rules, parking, rain...", text: $question)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.send)
                    .onSubmit { Task { await submitQuestion() } }

                Button {
                    Task { await submitQuestion() }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                }
                .disabled(question.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
            }
        }
        .padding()
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func submitQuestion() async {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        showCitations = false
        defer { isLoading = false }

        do {
            response = try await APIClient.shared.askCourtAssistant(
                courtId: courtId,
                question: trimmed,
                language: Locale.current.language.languageCode?.identifier ?? "en"
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
