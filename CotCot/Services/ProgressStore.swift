import Foundation

@MainActor
final class ProgressStore: ObservableObject {
    @Published private(set) var progress: PlayerProgress = .initial

    private let storageKey = "cotcot.player.progress"

    func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data)
        else { return }
        progress = decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    func selectChicken(_ chicken: Chicken) {
        progress.selectedChickenID = chicken.id
        save()
    }

    func upgradeChicken(_ chickenID: String, cost: Int) -> Bool {
        guard progress.coins >= cost,
              let index = progress.ownedChickens.firstIndex(where: { $0.chickenID == chickenID }),
              progress.ownedChickens[index].isUnlocked
        else { return false }

        progress.coins -= cost
        progress.ownedChickens[index].upgradeLevel += 1
        save()
        return true
    }

    func unlockChicken(_ chickenID: String, cost: Int) -> Bool {
        guard progress.coins >= cost else { return false }
        if let index = progress.ownedChickens.firstIndex(where: { $0.chickenID == chickenID }) {
            guard !progress.ownedChickens[index].isUnlocked else { return false }
            progress.coins -= cost
            progress.ownedChickens[index].isUnlocked = true
        } else {
            progress.coins -= cost
            progress.ownedChickens.append(
                ChickenOwnership(chickenID: chickenID, upgradeLevel: 0, isUnlocked: true)
            )
        }
        save()
        return true
    }

    func applyRaceResult(_ result: RaceResult) {
        progress.coins += result.coinsEarned
        progress.feathers += result.feathersEarned
        progress.totalRaces += 1
        if result.isWin { progress.totalWins += 1 }

        let previousBest = progress.bestTimes[result.circuitID]
        if previousBest == nil || result.finishTime < (previousBest ?? .infinity) {
            progress.bestTimes[result.circuitID] = result.finishTime
        }

        if let circuitID = result.unlockedCircuitID {
            progress.unlockedCircuitIDs.insert(circuitID)
        }
        if let trophy = result.earnedTrophyID {
            progress.earnedTrophyIDs.insert(trophy)
            unlockWorldsFromTrophies()
        }
        save()
    }

    func unlockCircuitFromCompetition(_ circuitID: String, trophyID: String) {
        progress.unlockedCircuitIDs.insert(circuitID)
        progress.earnedTrophyIDs.insert(trophyID)
        unlockWorldsFromTrophies()
        save()
    }

    private func unlockWorldsFromTrophies() {
        let trophyCount = progress.earnedTrophyIDs.count
        if trophyCount >= 1 { progress.unlockedWorldIDs.insert("farm") }
        if trophyCount >= 2 { progress.unlockedWorldIDs.insert("forest") }
        if trophyCount >= 4 { progress.unlockedWorldIDs.insert("mountain") }
        if trophyCount >= 6 { progress.unlockedWorldIDs.insert("desert") }
    }

    func upgradeCost(for chickenID: String) -> Int {
        let level = progress.ownership(for: chickenID)?.upgradeLevel ?? 0
        return 150 + level * 100
    }

    func unlockCost(for chicken: Chicken) -> Int {
        switch chicken.rarity {
        case .common: 0
        case .rare: 800
        case .epic: 1500
        case .legendary: 3000
        }
    }

    func recordWormUsed() {
        progress.wormsUsed += 1
        save()
    }
}
