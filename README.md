# GET COURT

A full-stack tennis court booking, player matchmaking, and venue rules assistant platform consisting of a native **SwiftUI iOS client** and a **Node.js + TypeScript + PostgreSQL (`pgvector`) RAG backend**.

---

## Architecture Overview

```text
GetCourt/
├── GetCourt/                     # Native SwiftUI iOS application
│   ├── GetCourtApp.swift         # App entry point & root state routing
│   ├── AppStorageStore.swift     # @Observable state & UserDefaults persistence
│   ├── APIClient.swift           # Typed async/await REST client (with mock fallback)
│   ├── LocalizationService.swift # Trilingual localization (EN / RU / KK) & formatters
│   ├── HomeDashboardView.swift   # Primary actions, upcoming match & QR pass
│   ├── CourtCatalogView.swift    # Searchable & filterable court discovery
│   ├── CourtDetailView.swift     # 4-stage court reservation, extras & split-pay flow
│   ├── VenueAssistantSheet.swift # Grounded venue rules & FAQ sheet with citations
│   ├── MatchRadarView.swift      # Player discovery by surface, NTRP & availability
│   ├── ProfileHubView.swift      # Player identity & app preferences
│   ├── MatchHistoryView.swift    # Win rate, NTRP delta, surface stats & match log
│   └── TournamentsView.swift     # Global & regional tournament schedule
├── GetCourtTests/                # Swift Testing unit test suite
├── GetCourtUITests/              # XCUITest UI test suite
└── getcourt-backend/
    ├── db/init.sql               # PostgreSQL 17 + pgvector schema
    └── api/                      # Node.js + TypeScript Express RAG service
```

---

## Core Features

### iOS Client (`GetCourt/`)
* **Focused Home Dashboard**: Prioritizes court booking and player discovery alongside upcoming match details and instant QR turnstile pass access.
* **Consolidated 4-Stage Court Booking**: Combines date & time-slot selection, optional racket/ball rental, **Pay in Full** vs. **Split Payment** (2–4 players with transparent share calculation), and booking confirmation in a single flow.
* **Venue Rules & FAQ Assistant**: Embedded inside `CourtDetailView`, allowing players to query venue-specific policies (footwear, cancellations, split-pay cutoffs) with verifiable source excerpts.
* **Player Matchmaking (Radar)**: Filter nearby players by court surface, availability window, and NTRP skill level.
* **Match History & Analytics**: Tracks win percentage, NTRP progression, surface performance breakdown, and match score logs.
* **Trilingual Localization**: Full support for **English (`en`)**, **Russian (`ru`)**, and **Kazakh (`kk`)** with locale-aware currency (`₸`) and date/time formatting.

### Backend Service (`getcourt-backend/api`)
* **Single-Store Relational + Vector Retrieval**: Uses PostgreSQL 17 with `pgvector` (`vector(1536)`) to store court metadata and chunked venue rule embeddings without a separate vector database.
* **Document Ingestion (`POST /api/docs/ingest`)**: Validates court existence, splits policy text into overlapping chunks (~500 chars, 80-char overlap), generates OpenAI embeddings (`text-embedding-3-small`), and stores vectors transactionally.
* **Grounded Q&A (`POST /api/assistant/ask`)**: Retrieves top matching chunks via cosine distance (`<=>`) and generates concise answers strictly grounded in venue rules with citation scores.

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **iOS App** | Swift, SwiftUI (`@Observable`), `URLSession` (`async/await`), XCTest & Swift Testing |
| **Backend API** | Node.js, TypeScript, Express, `pg`, OpenAI SDK |
| **Database** | PostgreSQL 17 + `pgvector` (Docker) |

---

## Getting Started

### 1. Start the Backend & Database

```bash
# Start PostgreSQL 17 + pgvector container
docker compose up -d

# Configure and run the TypeScript API
cd getcourt-backend/api
cp .env.example .env
# Set OPENAI_API_KEY in .env
npm install
npm run dev
```

Verify the server is healthy:
```bash
curl http://localhost:3000/health
```

### 2. Ingest Sample Venue Rules

```bash
curl -X POST http://localhost:3000/api/docs/ingest \
  -H "Content-Type: application/json" \
  -d '{
    "courtId": "grand-central-arena",
    "docTitle": "Venue House Rules",
    "text": "Non-marking indoor court shoes are mandatory on all indoor courts. Free cancellation is available up to 12 hours before slot start time. Split-payment shares must be completed at least 2 hours prior to kickoff."
  }'
```

### 3. Run the iOS Application

1. Open `GetCourt.xcodeproj` in Xcode (iOS 17.0+).
2. By default, `APIClient.swift` runs with `useMock = true` so the app works offline out of the box.
3. To connect to your local backend, set `APIClient.shared.useMock = false` and build/run on an iOS Simulator (`⌘R`).

---

## API Contract (`POST /api/assistant/ask`)

**Request**
```json
{
  "courtId": "grand-central-arena",
  "question": "What is the cancellation policy?",
  "language": "en"
}
```

**Response (`200 OK`)**
```json
{
  "answer": "Free cancellation is available up to 12 hours before your scheduled slot start time.",
  "citations": [
    {
      "docTitle": "Venue House Rules",
      "chunkIndex": 0,
      "excerpt": "Non-marking indoor court shoes are mandatory on all indoor courts. Free cancellation is available up to 12 hours before slot start time…",
      "score": 0.8921
    }
  ]
}
```

---

## Current Limitations & Roadmap

* **Live Booking & Payment Persistence**: Court availability slots, split-payment links, and Radar match challenges currently run on local/mock state in the iOS client and require backend reservation + payment webhook endpoints for multi-user production sync.
* **Authentication**: `AuthView` currently manages local session state via `AppStorageStore`; token-based auth (JWT / Sign in with Apple) is planned for production deployment.

---

## License

See [LICENSE](LICENSE) for details.
```
