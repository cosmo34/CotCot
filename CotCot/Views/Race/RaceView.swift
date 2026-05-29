import SwiftUI
import SpriteKit

struct RaceView: View {
    @ObservedObject var viewModel: RaceViewModel
    @State private var scene: RaceScene?

    var body: some View {
        ZStack {
            if let scene {
                SpriteView(scene: scene)
                    .ignoresSafeArea()
            } else {
                Color(red: 0.53, green: 0.81, blue: 0.92).ignoresSafeArea()
                ProgressView("Chargement de la piste…")
            }

            // HUD en overlay — ne bloque PAS les touches au centre de l'écran
            VStack {
                raceHUD
                Spacer()
                    .allowsHitTesting(false)
                bottomBar
            }
            .padding()

            if viewModel.countdown > 0 {
                Text("\(viewModel.countdown)")
                    .font(.system(size: 120, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(radius: 8)
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            viewModel.prepareForNewRace()
            setupRace()
        }
        .onDisappear {
            viewModel.cancelCountdown()
        }
    }

    private var raceHUD: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if let circuit = viewModel.circuit {
                    Text(circuit.name).font(.headline)
                }
                Text("Tour \(viewModel.lap)/\(viewModel.totalLaps)")
                    .font(.caption.bold())
            }
            Spacer()
            Button("Quitter", action: viewModel.quitRace)
                .buttonStyle(.borderedProminent)
                .tint(.red)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private var bottomBar: some View {
        HStack(alignment: .bottom, spacing: 16) {
            OnScreenSteerPad(
                onDirection: { dx, dy in viewModel.setSteerDirection(dx: dx, dy: dy) },
                onRelease: { viewModel.setSteerDirection(dx: 0, dy: 0) }
            )

            Spacer()
                .allowsHitTesting(false)

            powerUpControls
        }
    }

    private var powerUpControls: some View {
        VStack(spacing: 8) {
            if let powerUp = viewModel.heldPowerUp {
                Button {
                    viewModel.usePowerUp()
                } label: {
                    VStack(spacing: 4) {
                        Text(powerUp.emoji).font(.largeTitle)
                        Text("Utiliser")
                            .font(.caption.bold())
                    }
                    .padding(12)
                    .background(.orange, in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
            if let active = viewModel.activePowerUp, !active.isExpired {
                Text("\(active.kind.emoji) actif")
                    .font(.caption.bold())
                    .padding(8)
                    .background(.yellow.opacity(0.9), in: Capsule())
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
        raceScene.scaleMode = .aspectFill
        raceScene.onLapChanged = { viewModel.lap = $0 }
        raceScene.onPowerUpCollected = { viewModel.collectPowerUp($0) }
        raceScene.onRaceFinished = { viewModel.finishRaceFromScene(playerTime: $0) }
        viewModel.bindScene(raceScene)
        scene = raceScene

        viewModel.startCountdown {
            raceScene.startRace()
        }
    }
}

struct RaceResultsView: View {
    let result: RaceResult
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(result.isWin ? "Victoire ! 🏆" : "Course terminée")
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
}
