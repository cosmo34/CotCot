import Combine
import Foundation

/// Conteneur principal des dépendances et de la navigation globale.
@MainActor
final class GameModel: ObservableObject {
    @Published var route: AppRoute = .mainMenu
    @Published var selectedWorld: World?
    @Published var selectedCircuit: Circuit?
    @Published var selectedChicken: Chicken?
    @Published var activeGameMode: GameMode = .solo

    let progressStore = ProgressStore()
    let gameCenterManager = GameCenterManager()
    let chickenCatalog = ChickenCatalog()
    let circuitCatalog = CircuitCatalog()
    let raceEngine = RaceEngine()
    let audioManager = AudioManager.shared

    lazy var mainMenuVM = MainMenuViewModel(gameModel: self)
    lazy var garageVM = GarageViewModel(gameModel: self)
    lazy var worldSelectVM = WorldSelectViewModel(gameModel: self)
    lazy var raceVM = RaceViewModel(gameModel: self)
    lazy var competitionVM = CompetitionViewModel(gameModel: self)
    lazy var multiplayerVM = MultiplayerViewModel(gameModel: self)

    func bootstrap() {
        progressStore.load()
        gameCenterManager.authenticate()
        selectedChicken = progressStore.progress.selectedChickenID
            .flatMap { chickenCatalog.chicken(id: $0) }
            ?? chickenCatalog.starterChicken
    }

    func navigate(to route: AppRoute) {
        self.route = route
    }

    func startRace(world: World, circuit: Circuit, mode: GameMode) {
        selectedWorld = world
        selectedCircuit = circuit
        activeGameMode = mode
        selectedChicken = selectedChicken ?? chickenCatalog.starterChicken
        audioManager.playWorldMusic(for: world.id)
        route = .race
    }

    func finishRace(result: RaceResult) {
        progressStore.applyRaceResult(result)
        gameCenterManager.submitScore(result.totalScore, for: result.circuitID)
        GameCenterAchievements.report(progress: progressStore.progress, result: result)
        if result.isWin {
            audioManager.playVictory()
        }
        audioManager.stopMusic()
        route = .raceResults(result)
    }

    func quitRace() {
        audioManager.stopMusic()
        gameCenterManager.disconnectMultiplayer()
        route = .mainMenu
    }
}

enum AppRoute: Equatable {
    case mainMenu
    case garage
    case worldSelect(GameMode)
    case circuitSelect(World, GameMode)
    case race
    case raceResults(RaceResult)
    case competition
    case multiplayerLobby
}
