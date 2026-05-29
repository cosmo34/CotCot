import Foundation

@MainActor
final class WorldSelectViewModel: ObservableObject {
    private unowned let gameModel: GameModel

    init(gameModel: GameModel) {
        self.gameModel = gameModel
    }

    var worlds: [World] { gameModel.circuitCatalog.worlds }
    var progress: PlayerProgress { gameModel.progressStore.progress }

    func isUnlocked(_ world: World) -> Bool {
        if world.unlockRequirement == nil { return true }
        return progress.isWorldUnlocked(world.id)
    }

    func select(_ world: World, mode: GameMode) {
        gameModel.route = .circuitSelect(world, mode)
    }

    func back() {
        gameModel.route = .mainMenu
    }
}
