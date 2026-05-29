import GameKit
import Foundation
import CoreGraphics

@MainActor
final class MultiplayerSession: NSObject, ObservableObject {
    @Published private(set) var remotePlayers: [String: RemotePlayerState] = [:]
    @Published private(set) var isHost = false
    @Published private(set) var isConnected = false
    @Published private(set) var isSimulatorMode = false
    @Published var lastReceivedPowerUp: PowerUpPayload?

    struct PowerUpPayload: Equatable {
        let playerID: String
        let kind: PowerUpKind
    }

    private(set) var match: GKMatch?
    var localPlayerID: String {
        if isSimulatorMode { "sim-local-player" }
        else { GKLocalPlayer.local.gamePlayerID }
    }
    var localDisplayName: String {
        if isSimulatorMode { "Joueur Simulateur" }
        else { GKLocalPlayer.local.displayName }
    }
    var onRaceStart: ((TimeInterval) -> Void)?
    var onRemoteFinish: ((RaceNetworkMessage.FinishPayload) -> Void)?

    private var lastSendTime: TimeInterval = 0
    private let sendInterval: TimeInterval = 0.1

    func attach(match: GKMatch) {
        self.match = match
        isSimulatorMode = false
        match.delegate = self
        isConnected = true
        let allIDs = ([localPlayerID] + match.players.map(\.gamePlayerID)).sorted()
        isHost = allIDs.first == localPlayerID
    }

    /// Multijoueur local pour le simulateur — adversaires IA, sans Game Center.
    func activateSimulatorMode() {
        match = nil
        isSimulatorMode = true
        isConnected = true
        isHost = true
        remotePlayers = [
            "sim-bot-1": RemotePlayerState(
                id: "sim-bot-1", displayName: "Poule Bot 1", emoji: "🐣",
                position: .zero, rotation: 0, lap: 1, scale: 1
            ),
            "sim-bot-2": RemotePlayerState(
                id: "sim-bot-2", displayName: "Poule Bot 2", emoji: "🐥",
                position: .zero, rotation: 0, lap: 1, scale: 1
            ),
            "sim-bot-3": RemotePlayerState(
                id: "sim-bot-3", displayName: "Poule Bot 3", emoji: "🐓",
                position: .zero, rotation: 0, lap: 1, scale: 1
            )
        ]
    }

    func disconnect() {
        match?.disconnect()
        match = nil
        isConnected = false
        isSimulatorMode = false
        remotePlayers.removeAll()
    }

    func broadcastRaceStart() {
        guard isHost, !isSimulatorMode else { return }
        let msg = RaceNetworkMessage.raceStart(hostTime: Date().timeIntervalSince1970)
        send(msg, mode: .reliable)
    }

    func sendPlayerState(x: CGFloat, y: CGFloat, rotation: CGFloat, lap: Int, scale: CGFloat, emoji: String) {
        guard !isSimulatorMode else { return }
        let now = CACurrentMediaTime()
        guard now - lastSendTime >= sendInterval else { return }
        lastSendTime = now
        let payload = RaceNetworkMessage.PlayerStatePayload(
            playerID: localPlayerID,
            displayName: localDisplayName,
            emoji: emoji,
            x: Float(x), y: Float(y),
            rotation: Float(rotation),
            lap: lap,
            scale: Float(scale)
        )
        send(.playerState(payload), mode: .unreliable)
    }

    func broadcastPowerUp(_ kind: PowerUpKind) {
        guard !isSimulatorMode else { return }
        let payload = RaceNetworkMessage.PowerUpPayload(playerID: localPlayerID, kind: kind)
        send(.powerUpUsed(payload), mode: .reliable)
    }

    func broadcastFinish(time: TimeInterval, position: Int) {
        guard !isSimulatorMode else { return }
        let payload = RaceNetworkMessage.FinishPayload(
            playerID: localPlayerID,
            finishTime: time,
            position: position
        )
        send(.raceFinished(payload), mode: .reliable)
    }

    func broadcastItemBoxCollected(boxID: Int) {
        guard !isSimulatorMode else { return }
        send(.itemBoxCollected(boxID: boxID, playerID: localPlayerID), mode: .reliable)
    }

    private func send(_ message: RaceNetworkMessage, mode: GKMatch.SendDataMode) {
        guard let data = RaceNetworkMessage.encode(message), let match else { return }
        do {
            try match.sendData(toAllPlayers: data, with: mode)
        } catch {
            // Ignorer les erreurs réseau transitoires
        }
    }

    private func handle(_ message: RaceNetworkMessage) {
        switch message {
        case .raceStart(let hostTime):
            onRaceStart?(hostTime)
        case .playerState(let payload):
            guard payload.playerID != localPlayerID else { return }
            remotePlayers[payload.playerID] = RemotePlayerState(
                id: payload.playerID,
                displayName: payload.displayName,
                emoji: payload.emoji,
                position: CGPoint(x: CGFloat(payload.x), y: CGFloat(payload.y)),
                rotation: CGFloat(payload.rotation),
                lap: payload.lap,
                scale: CGFloat(payload.scale)
            )
        case .powerUpUsed(let payload):
            guard payload.playerID != localPlayerID else { return }
            lastReceivedPowerUp = PowerUpPayload(playerID: payload.playerID, kind: payload.kind)
        case .raceFinished(let payload):
            guard payload.playerID != localPlayerID else { return }
            onRemoteFinish?(payload)
        case .itemBoxCollected:
            break
        }
    }
}

extension MultiplayerSession: GKMatchDelegate {
    nonisolated func match(_ match: GKMatch, didReceive data: Data, fromRemotePlayer player: GKPlayer) {
        guard let message = RaceNetworkMessage.decode(from: data) else { return }
        Task { @MainActor in
            self.handle(message)
        }
    }

    nonisolated func match(_ match: GKMatch, player: GKPlayer, didChange state: GKPlayerConnectionState) {
        Task { @MainActor in
            if state == .disconnected {
                remotePlayers.removeValue(forKey: player.gamePlayerID)
            }
        }
    }

    nonisolated func match(_ match: GKMatch, didFailWithError error: Error?) {
        Task { @MainActor in
            self.isConnected = false
        }
    }
}
