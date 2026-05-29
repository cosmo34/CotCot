import AVFoundation
import Foundation

/// Gestion audio procédurale — musique par monde et effets d'objets.
@MainActor
final class AudioManager: ObservableObject {
    static let shared = AudioManager()

    private var engine = AVAudioEngine()
    private var musicPlayer: AVAudioPlayerNode?
    private var effectPlayer: AVAudioPlayerNode?
    private var isEngineRunning = false
    private var currentWorldID: String?

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func startEngineIfNeeded() {
        guard !isEngineRunning else { return }
        musicPlayer = AVAudioPlayerNode()
        effectPlayer = AVAudioPlayerNode()
        guard let musicPlayer, let effectPlayer else { return }
        engine.attach(musicPlayer)
        engine.attach(effectPlayer)
        engine.connect(musicPlayer, to: engine.mainMixerNode, format: nil)
        engine.connect(effectPlayer, to: engine.mainMixerNode, format: nil)
        try? engine.start()
        isEngineRunning = true
    }

    func playWorldMusic(for worldID: String) {
        startEngineIfNeeded()
        guard currentWorldID != worldID else { return }
        currentWorldID = worldID
        musicPlayer?.stop()
        let frequency = WorldAudioTheme.baseFrequency(for: worldID)
        guard let buffer = makeToneBuffer(frequency: frequency, duration: 8, volume: 0.07, wave: .sine) else { return }
        musicPlayer?.scheduleBuffer(buffer, at: nil, options: .loops)
        musicPlayer?.play()
    }

    func stopMusic() {
        musicPlayer?.stop()
        currentWorldID = nil
    }

    func playEffect(_ effect: SoundEffect) {
        startEngineIfNeeded()
        guard let buffer = makeToneBuffer(
            frequency: effect.frequency,
            duration: effect.duration,
            volume: effect.volume,
            wave: effect.waveForm
        ) else { return }
        effectPlayer?.scheduleBuffer(buffer, at: nil, options: [])
        effectPlayer?.play()
    }

    func playPowerUp(_ kind: PowerUpKind) {
        switch kind {
        case .seed: playEffect(.seedBoost)
        case .worm: playEffect(.wormGrow)
        case .egg: playEffect(.eggThrow)
        case .feather: playEffect(.shield)
        case .corn: playEffect(.magnet)
        }
    }

    func playCountdownTick() { playEffect(.countdown) }
    func playRaceStart() { playEffect(.raceStart) }
    func playVictory() { playEffect(.victory) }

    private func makeToneBuffer(
        frequency: Double,
        duration: Double,
        volume: Float,
        wave: ToneWaveForm
    ) -> AVAudioPCMBuffer? {
        let sampleRate = 44100.0
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else { return nil }
        buffer.frameLength = frameCount
        guard let data = buffer.floatChannelData?[0] else { return nil }
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let sample: Double
            switch wave {
            case .sine: sample = sin(2 * .pi * frequency * t)
            case .square: sample = sin(2 * .pi * frequency * t) > 0 ? 1 : -1
            case .triangle: sample = asin(sin(2 * .pi * frequency * t)) * 2 / .pi
            }
            data[i] = Float(sample) * volume
        }
        return buffer
    }
}

enum SoundEffect {
    case countdown, raceStart, seedBoost, wormGrow, eggThrow, shield, magnet, victory

    var frequency: Double {
        switch self {
        case .countdown: 440
        case .raceStart: 660
        case .seedBoost: 880
        case .wormGrow: 220
        case .eggThrow: 520
        case .shield: 740
        case .magnet: 600
        case .victory: 523
        }
    }

    var duration: Double {
        switch self {
        case .countdown: 0.12
        case .raceStart: 0.5
        case .seedBoost: 0.25
        case .wormGrow: 0.4
        case .eggThrow: 0.2
        case .shield: 0.3
        case .magnet: 0.25
        case .victory: 0.8
        }
    }

    var volume: Float {
        switch self {
        case .countdown: 0.25
        case .raceStart: 0.3
        case .victory: 0.35
        default: 0.22
        }
    }

    fileprivate var waveForm: ToneWaveForm {
        switch self {
        case .wormGrow: .triangle
        case .eggThrow: .square
        default: .sine
        }
    }
}

private enum ToneWaveForm { case sine, square, triangle }

private enum WorldAudioTheme {
    static func baseFrequency(for worldID: String) -> Double {
        switch worldID {
        case "forest": 196
        case "mountain": 262
        case "desert": 330
        default: 294
        }
    }
}
