import Foundation

@MainActor
final class GarageViewModel: ObservableObject {
    @Published var selectedChickenID: String?
    @Published var message: String?

    private unowned let gameModel: GameModel

    init(gameModel: GameModel) {
        self.gameModel = gameModel
        selectedChickenID = gameModel.progressStore.progress.selectedChickenID
    }

    var chickens: [Chicken] { gameModel.chickenCatalog.allChickens }
    var progress: PlayerProgress { gameModel.progressStore.progress }

    func ownership(for chicken: Chicken) -> ChickenOwnership? {
        progress.ownership(for: chicken.id)
    }

    func isUnlocked(_ chicken: Chicken) -> Bool {
        ownership(for: chicken)?.isUnlocked ?? false
    }

    func select(_ chicken: Chicken) {
        guard isUnlocked(chicken) else {
            message = "Débloque cette poule d'abord."
            return
        }
        selectedChickenID = chicken.id
        gameModel.selectedChicken = chicken
        gameModel.progressStore.selectChicken(chicken)
        message = "\(chicken.name) est prête à courir !"
    }

    func upgrade(_ chicken: Chicken) {
        let cost = gameModel.progressStore.upgradeCost(for: chicken.id)
        guard gameModel.progressStore.upgradeChicken(chicken.id, cost: cost) else {
            message = "Pas assez de pièces (coût : \(cost))."
            return
        }
        message = "\(chicken.name) améliorée !"
    }

    func unlock(_ chicken: Chicken) {
        let cost = gameModel.progressStore.unlockCost(for: chicken)
        guard gameModel.progressStore.unlockChicken(chicken.id, cost: cost) else {
            message = "Pas assez de pièces (coût : \(cost))."
            return
        }
        message = "\(chicken.name) rejoint ta collection !"
    }

    func back() {
        gameModel.route = .mainMenu
    }
}
