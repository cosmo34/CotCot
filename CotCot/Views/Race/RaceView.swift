import SwiftUI
import SpriteKit

struct RaceView: View {
    @ObservedObject var viewModel: RaceViewModel
    @State private var scene: RaceScene?

    var body: some View {
        ZStack {
            if let scene {
                Group {
                    if SimulatorSupport.isRunningOnSimulator {
                        KeyboardSpriteView(scene: scene)
                    } else {
                        SpriteView(scene: scene)
                    }
                }
                .ignoresSafeArea()
            } else {
                Color.green.opacity(0.3).ignoresSafeArea()
            }

            VStack {
                raceHUD
                Spacer()
                powerUpControls
            }
            .padding()

            if viewModel.countdown > 0 {
                Text("\(viewModel.countdown)")
                    .font(.system(size: 120, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(radius: 8)
            }
        }
        .onAppear(perform: setupRace)
    }

    private var raceHUD: some View {
        HStack {
            VStack(alignment: .leading) {
                if let circuit = viewModel.circuit {
                    Text(circuit.name).font(.headline)
                }
                Text("Tour \(viewModel.lap)/\(viewModel.totalLaps)")
                    .font(.caption.bold())
                if viewModel.isMultiplayer || SimulatorSupport.isRunningOnSimulator {
                    Text(viewModel.isMultiplayer ? "\(viewModel.remotePlayerCount + 1) joueurs" : "Simulateur · IA")
                        .font(.caption2)
                        .foregroundStyle(.blue)
                }
            }
            Spacer()
            if SimulatorSupport.isRunningOnSimulator {
                Text("⌨️ ZQSD / clic")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Button("Quitter", action: viewModel.quitRace)
                .buttonStyle(.bordered)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var powerUpControls: some View {
        HStack {
            if let powerUp = viewModel.heldPowerUp {
                Button {
                    viewModel.usePowerUp()
                } label: {
                    Label(powerUp.title, systemImage: "sparkles")
                        .padding()
                        .background(.orange, in: Capsule())
                }
                Text(powerUp.emoji).font(.largeTitle)
            }
            if let active = viewModel.activePowerUp, !active.isExpired {
                Text("\(active.kind.emoji) actif")
                    .padding(8)
                    .background(.yellow.opacity(0.8), in: Capsule())
            }
        }
    }

    private func setupRace() {
        guard let circuit = viewModel.circuit,
              let chicken = viewModel.chicken,
              let world = viewModel.world
        else { return }

        let stats = chicken.stats(at: viewModel.upgradeLevel)
        let session = viewModel.multiplayerSession.isConnected ? viewModel.multiplayerSession : nil

        let raceScene = RaceScene(
            circuit: circuit,
            world: world,
            chicken: chicken,
            stats: stats,
            totalLaps: viewModel.totalLaps,
            multiplayerSession: session
        )
        raceScene.scaleMode = .resizeFill
        raceScene.onLapChanged = { viewModel.lap = $0 }
        raceScene.onPowerUpCollected = { viewModel.collectPowerUp($0) }
        raceScene.onRaceFinished = { viewModel.finishRaceFromScene(playerTime: $0) }
        viewModel.bindScene(raceScene)
        scene = raceScene

        if SimulatorSupport.isRunningOnSimulator {
            viewModel.startCountdown { raceScene.startRace() }
            return
        }

        if viewModel.isMultiplayer, session?.isHost == false {
            session?.onRaceStart = { _ in
                viewModel.startCountdown { raceScene.startRace() }
            }
        } else {
            viewModel.startCountdown {
                raceScene.startRace()
            }
        }
    }
}

struct RaceResultsView: View {
    let result: RaceResult
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text(result.isWin ? "Victoire !" : "Course terminée")
                .font(CotCotTheme.titleFont)
            Text("Position \(result.position) · \(result.finishTime.raceFormatted)")
                .font(.title3)

            BlockCard {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(result.participants) { p in
                        HStack {
                            Text("#\(p.position)")
                            Text(p.emoji)
                            Text(p.name)
                            Spacer()
                            Text(p.finishTime.raceFormatted)
                                .font(.caption.monospacedDigit())
                        }
                        .font(p.isPlayer ? .headline : .subheadline)
                    }
                }
            }

            HStack {
                CurrencyBadge(icon: "🪙", value: result.coinsEarned, color: .yellow)
                CurrencyBadge(icon: "🪶", value: result.feathersEarned, color: .purple)
            }

            if let circuitID = result.unlockedCircuitID {
                Label("Circuit débloqué : \(circuitID)", systemImage: "lock.open.fill")
                    .foregroundStyle(.green)
            }
            if result.earnedTrophyID != nil {
                Label("Nouveau trophée !", systemImage: "trophy.fill")
                    .foregroundStyle(.orange)
            }

            CotCotButton(title: "Continuer", icon: "house.fill", color: .orange, action: onContinue)
        }
        .padding(32)
    }
}
