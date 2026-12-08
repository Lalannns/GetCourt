//
//  Player.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import Foundation

public struct Player: Identifiable, Hashable {
    public let id: UUID
    public let name: String
    public let ntrpLevel: String
    public let distance: String
    public let preferredSurface: String
    public let avatarIcon: String
    public let matchesPlayed: Int
    public let winRate: Int
    public let availabilityLabel: String
    public let isAvailableNow: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        ntrpLevel: String,
        distance: String,
        preferredSurface: String,
        avatarIcon: String,
        matchesPlayed: Int,
        winRate: Int,
        availabilityLabel: String = "Today · Evening",
        isAvailableNow: Bool = true
    ) {
        self.id = id
        self.name = name
        self.ntrpLevel = ntrpLevel
        self.distance = distance
        self.preferredSurface = preferredSurface
        self.avatarIcon = avatarIcon
        self.matchesPlayed = matchesPlayed
        self.winRate = winRate
        self.availabilityLabel = availabilityLabel
        self.isAvailableNow = isAvailableNow
    }

    public static let samplePlayers: [Player] = [
        .init(
            name: "Marcus Vance",
            ntrpLevel: "4.5 (Advanced)",
            distance: "1.2 km away",
            preferredSurface: "Hard Court",
            avatarIcon: "person.crop.circle.fill",
            matchesPlayed: 48,
            winRate: 68,
            availabilityLabel: "Today · 18:00–21:00",
            isAvailableNow: true
        ),
        .init(
            name: "Elena Rostova",
            ntrpLevel: "4.0 (Intermediate)",
            distance: "2.8 km away",
            preferredSurface: "Clay",
            avatarIcon: "person.crop.circle.fill",
            matchesPlayed: 32,
            winRate: 62,
            availabilityLabel: "Today · 17:00–19:30",
            isAvailableNow: true
        ),
        .init(
            name: "David Chen",
            ntrpLevel: "5.0 (Semi-Pro)",
            distance: "3.5 km away",
            preferredSurface: "Indoor Hard",
            avatarIcon: "person.crop.circle.fill",
            matchesPlayed: 94,
            winRate: 75,
            availabilityLabel: "Tomorrow · Morning",
            isAvailableNow: false
        ),
        .init(
            name: "Sarah Jenkins",
            ntrpLevel: "3.5 (Intermediate)",
            distance: "5.0 km away",
            preferredSurface: "Grass",
            avatarIcon: "person.crop.circle.fill",
            matchesPlayed: 21,
            winRate: 54,
            availabilityLabel: "Tomorrow · Evening",
            isAvailableNow: false
        )
    ]
}
