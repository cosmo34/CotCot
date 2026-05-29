import SwiftUI

struct RaceView: View {
    @ObservedObject var viewModel: RaceViewModel
    @State private var controller: KartRaceController?

    var body: some View {
        ZStack {
            if let controller {
                KartRaceSceneView(controller: controller)
                    .ignoresSafeArea()
            } else {
                Color.black.opacity(0.85).ignoresSafeArea()
                ProgressView("Préparation de la grille…")
                    .tint(.orange)
            }

            VStack {
                raceHUD
                Spacer().allowsHitTesting(false)
                bottomBar
            }
            .padding()

            if viewModel.countdown > 0 {
                VStack(spacing: 8) {
                    Text("\(viewModel.countdown)")
                        .font(.system(size: 140, weight: .heavy, design: .rounded))
                        .foregroundStyle(.yellow)
                        .shadow(color: .orange, radius: 12)
                    Text("Départ imminent")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                .allowsHitTesting(false)
            }
        }
        .onAppear {
            viewModel.prepareForNewRace()
            setupRace()
        }
        .onDisappear { viewModel.cancelCountdown() }
    }

    private var raceHUD: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let circuit = viewModel.circuit {
                    Text(circuit.name).font(.headline)
                }
                HStack(spacing: 12) {
                    Label("Tour \(viewModel.lap)/\(viewModel.totalLaps)", systemImage: "flag.fill")
                    Label("\(viewModel.position)/4", systemImage: "list.number")
                }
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
        HStack(alignment: .bottom) {
            KartSteerControls { viewModel.setSteerInput($0) }
            Spacer().allowsHitTesting(false)
            powerUpControls
        }
    }

    private var powerUpControls: some View {
        VStack(spacing: 8) {
            if let powerUp = viewModel.heldPowerUp {
                Button { viewModel.usePowerUp() } label: {
                    VStack {
                        Text(powerUp.emoji).font(.largeTitle)
                        Text("Utiliser").font(.caption.bold())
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

        let kart = KartRaceController(
            circuit: circuit,
            world: world,
            chicken: chicken,
            stats: chicken.stats(at: viewModel.upgradeLevel),
            totalLaps: viewModel.totalLaps
        )
        kart.onLapChanged = { viewModel.lap = $0 }
        kart.onPositionChanged = { viewModel.position = $0 }
        kart.onPowerUpCollected = { viewModel.collectPowerUp($0) }
        kart.onRaceFinished = { viewModel.finishRaceFromScene(playerTime: $0) }
        viewModel.bindController(kart)
        controller = kart

        viewModel.startCountdown {
            kart.startRace()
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
