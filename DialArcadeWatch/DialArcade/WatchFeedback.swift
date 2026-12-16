import AVFoundation
import Foundation
import WatchKit

/// watchOS exposes named Taptic Engine patterns. Contact strength determines
/// which pattern is chosen and how often small contacts may be emitted.
@MainActor
final class WatchFeedback {
    private let audio = WatchAudio()
    private var lastHaptic = 0.0
    private var lastPriority = 0
    private var soundEnabled = true
    private let priorities = [0, 1, 2, 3, 4, 5, 7, 8, 4, 5, 4, 4, 4, 7, 9, 10]

    func emit(_ pulse: [String: Any], cue: Int, state: GameState) {
        let now = ProcessInfo.processInfo.systemUptime
        let kind = pulse["kind"] as? Int ?? 0
        let strength = max(0, min(1, pulse["strength"] as? Double ?? 0.7))
        if state.haptics, priorities.indices.contains(kind), kind > 0 {
            let priority = priorities[kind]
            let spacing = state.level == 0 ? 0.22 : state.level == 2 ? 0.11 : 0.16
            if priority > lastPriority || now - lastHaptic >= spacing {
                WKInterfaceDevice.current().play(pattern(kind, strength: strength, level: state.level))
                lastHaptic = now
                lastPriority = priority
            }
        }
        if soundEnabled && !state.sound { audio.stop() }
        soundEnabled = state.sound
        guard state.sound else { return }
        audio.play(cue)
    }

    private func pattern(_ kind: Int, strength: Double, level: Int) -> WKHapticType {
        switch kind {
        case 5: return level == 0 ? .click : .directionUp
        case 6: return .success
        case 7, 14: return .failure
        case 8, 12: return .directionDown
        case 9: return .start
        case 10: return .click
        case 11: return level == 0 ? .click : .directionDown
        case 13: return .success
        case 15: return .notification
        default: return level == 2 && strength >= 0.78 ? .directionUp : .click
        }
    }

    func stop() {
        lastPriority = 0
        lastHaptic = 0
        audio.stop()
    }
}

/// Players and session state are confined to the audio queue. The generation
/// counter is lock-protected so cancellation also invalidates queued sounds.
private final class WatchAudio: @unchecked Sendable {
    private let queue = DispatchQueue(label: "com.dialarcade.watch.audio", qos: .userInitiated)
    private let generationLock = NSLock()
    private var generation = 0
    private var players: [Int: [AVAudioPlayer]] = [:]
    private var lastSound = 0.0
    private var sessionReady = false
    private let sounds = ["", "laser", "rifle", "tap", "hit", "flip", "pocket", "miss", "win"]

    func play(_ cue: Int) {
        guard sounds.indices.contains(cue), cue > 0 else { return }
        let token = generationLock.withLock { generation }
        let deadline = ProcessInfo.processInfo.systemUptime + 0.25
        queue.async { [self] in
            guard isCurrent(token), ProcessInfo.processInfo.systemUptime < deadline else { return }
            let now = ProcessInfo.processInfo.systemUptime
            guard now - lastSound >= 0.065 || cue >= 6 else { return }
            do {
                if !sessionReady {
                    try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
                    try AVAudioSession.sharedInstance().setActive(true)
                    sessionReady = true
                }
                if players[cue] == nil,
                   let url = Bundle.main.url(forResource: sounds[cue], withExtension: "wav", subdirectory: "sfx") {
                    players[cue] = try (0..<2).map { _ in
                        let player = try AVAudioPlayer(contentsOf: url)
                        player.prepareToPlay()
                        return player
                    }
                }
                guard isCurrent(token), ProcessInfo.processInfo.systemUptime < deadline else { return }
                if let pool = players[cue], let player = pool.first(where: { !$0.isPlaying }) ?? pool.first {
                    player.currentTime = 0
                    player.volume = cue == 2 ? 0.30 : cue == 1 ? 0.18 : 0.45
                    player.play()
                    lastSound = ProcessInfo.processInfo.systemUptime
                }
            } catch {
                sessionReady = false
            }
        }
    }

    private func isCurrent(_ token: Int) -> Bool {
        generationLock.withLock { token == generation }
    }

    func stop() {
        generationLock.withLock { generation += 1 }
        queue.async { [self] in
            for pool in players.values { for player in pool { player.stop() } }
            if sessionReady {
                try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
                sessionReady = false
            }
        }
    }
}
