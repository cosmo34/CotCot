import Foundation

@MainActor
final class CompetitionViewModel: ObservableObject {
    private unowned let gameModel: GameModel

    init(gameModel: GameModel) {
        self.gameModel = gameModel
    }

    var circuits: [Circuit] {
        gameModel.circuitCatalog.circuits.filter { $0.competitionTrophyID != nil }
    }

    var progress: PlayerProgress { gameModel.progressStore.progress }

    func hasTrophy(for circuit: Circuit) -> Bool {
        guard let id = circuit.competitionTrophyID else { return false }
        return progress.earnedTrophyIDs.contains(id)
    }

    func canRace(_ circuit: Circuit) -> Bool {
        progress.isCircuitUnlocked(circuit.id)
    }

    func startCompetition(on circuit: Circuit) {
        guard let world = gameModel.circuitCatalog.world(id: circuit.worldID) else { return }
        gameModel.startRace(world: world, circuit: circuit, mode: .competition)
    }

    func back() {
        gameModel.route = .mainMenu
    }
}
