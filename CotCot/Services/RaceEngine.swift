import Foundation

/// Simule une course (IA adversaires, récompenses, déblocages).
struct RaceEngine {
    private let botNames = ["Cluck Norris", "Eggbert", "Hen Solo", "Lady Cluck", "Colonel Sanders"]

    func simulateRace(
        circuit: Circuit,
        chicken: Chicken,
        upgradeLevel: Int,
        mode: GameMode,
        progress: PlayerProgress
    ) -> RaceResult {
        let stats = chicken.stats(at: upgradeLevel)
        let playerTime = baseTime(for: circuit) / Double(stats.raceSpeedMultiplier)
        let botCount = mode == .multiplayer ? 3 : 4

        var participants: [RaceParticipantResult] = []
        var times: [(id: String, name: String, emoji: String, time: TimeInterval, isPlayer: Bool)] = []

        times.append((chicken.id, chicken.name, chicken.emoji, playerTime, true))

        for index in 0..<botCount {
            let variance = Double.random(in: -0.15...0.25)
            let botTime = playerTime * (1 + variance)
            let botEmoji = ["🐣", "🐥", "🐓", "🪺", "🍳"][index % 5]
            times.append(("bot-\(index)", botNames[index % botNames.count], botEmoji, botTime, false))
        }

        times.sort { $0.time < $1.time }

        for (position, entry) in times.enumerated() {
            participants.append(RaceParticipantResult(
                id: entry.id,
                name: entry.name,
                emoji: entry.emoji,
                position: position + 1,
                finishTime: entry.time,
                isPlayer: entry.isPlayer
            ))
        }

        let playerPosition = participants.first(where: \.isPlayer)?.position ?? 4
        let playerTimeFinal = participants.first(where: \.isPlayer)?.finishTime ?? playerTime
        let isWin = playerPosition == 1

        var unlockedCircuitID: String?
        var earnedTrophyID: String?

        if mode == .competition, isWin, let trophy = circuit.competitionTrophyID {
            earnedTrophyID = trophy
            unlockedCircuitID = nextCircuitID(after: circuit.id, catalog: CircuitCatalog())
        }

        let coins = isWin ? 120 + circuit.difficulty.lapCount * 30 : 40
        let feathers = mode == .competition && isWin ? 2 : (isWin ? 1 : 0)

        return RaceResult(
            circuitID: circuit.id,
            worldID: circuit.worldID,
            mode: mode,
            position: playerPosition,
            finishTime: playerTimeFinal,
            participants: participants,
            coinsEarned: coins,
            feathersEarned: feathers,
            unlockedCircuitID: unlockedCircuitID,
            earnedTrophyID: earnedTrophyID
        )
    }

    private func baseTime(for circuit: Circuit) -> TimeInterval {
        Double(circuit.lengthMeters) / 12.0 + Double(circuit.difficulty.lapCount) * 8
    }

    private func nextCircuitID(after circuitID: String, catalog: CircuitCatalog) -> String? {
        guard let circuit = catalog.circuit(id: circuitID),
              let world = catalog.world(id: circuit.worldID),
              let index = world.circuitIDs.firstIndex(of: circuitID),
              index + 1 < world.circuitIDs.count
        else { return nil }
        return world.circuitIDs[index + 1]
    }
}
