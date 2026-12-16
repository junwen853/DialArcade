import Combine
import CoreGraphics
import Foundation

struct GameState: Equatable {
    var index = 0
    var screen = 0
    var title = "寸游"
    var status = ""
    var tip = ""
    var live = false
    var result = ""
    var summary = ""
    var newRecord = false
    var selected = -1
    var valid = false
    var coordinate = ""
    var canUndo = false
    var thinking = false
    var moving = false
    var ammo = 0
    var health = 100
    var autoWalk = false
    var canUse = false
    var useRatio = 0.0
    var reload = 0.0
    var remaining = 0
    var wins = 0
    var losses = 0
    var haptics = true
    var sound = true
    var level = 1
    var record = ""
    var crop = [28.0, 97.0, 304.0, 166.0]

    init() {}

    init(_ data: [String: Any]) {
        index = data["index"] as? Int ?? 0
        screen = data["screen"] as? Int ?? 0
        title = data["title"] as? String ?? "寸游"
        status = data["status"] as? String ?? ""
        tip = data["tip"] as? String ?? ""
        live = data["live"] as? Bool ?? false
        result = data["result"] as? String ?? ""
        summary = data["summary"] as? String ?? ""
        newRecord = data["newRecord"] as? Bool ?? false
        selected = data["selected"] as? Int ?? -1
        valid = data["valid"] as? Bool ?? false
        coordinate = data["coordinate"] as? String ?? ""
        canUndo = data["canUndo"] as? Bool ?? false
        thinking = data["thinking"] as? Bool ?? false
        moving = data["moving"] as? Bool ?? false
        ammo = data["ammo"] as? Int ?? 0
        health = data["health"] as? Int ?? 0
        autoWalk = data["autoWalk"] as? Bool ?? false
        canUse = data["canUse"] as? Bool ?? false
        useRatio = data["useRatio"] as? Double ?? 0
        reload = data["reload"] as? Double ?? 0
        remaining = data["remaining"] as? Int ?? 0
        wins = data["wins"] as? Int ?? 0
        losses = data["losses"] as? Int ?? 0
        haptics = data["haptics"] as? Bool ?? true
        sound = data["sound"] as? Bool ?? true
        level = data["level"] as? Int ?? 1
        record = data["record"] as? String ?? ""
        if let values = data["crop"] as? [Double], values.count == 4 { crop = values }
    }
}

private struct EngineFrame {
    let state: GameState
    let image: CGImage?
    let pulse: [String: Any]
    let cue: Int
    let saved: Data?
}

private enum EngineError: LocalizedError {
    case failure(String)
    var errorDescription: String? {
        switch self { case .failure(let message): return message }
    }
}

/// QuickJS and Quartz stay on one serial queue. Input is ordered, and only one
/// timer tick can be pending, so a busy renderer never builds a frame backlog.
private final class GameWorker {
    private let queue = DispatchQueue(label: "com.dialarcade.watch.engine", qos: .userInteractive)
    private var engine: OpaquePointer?
    private let renderer = CanvasRenderer()

    func perform(_ request: [String: Any], completion: @escaping (Result<EngineFrame, Error>) -> Void) {
        queue.async { [self] in
            let result = Result { try dispatch(request) }
            DispatchQueue.main.async { completion(result) }
        }
    }

    private func dispatch(_ request: [String: Any]) throws -> EngineFrame {
        if engine == nil {
            guard let url = Bundle.main.url(forResource: "GameCore", withExtension: "js") else {
                throw EngineError.failure("游戏核心资源缺失")
            }
            let source = try String(contentsOf: url, encoding: .utf8)
            engine = source.withCString { DialCreate($0) }
            guard engine != nil else { throw EngineError.failure("游戏引擎初始化失败") }
            if let error = DialError(engine) { throw EngineError.failure(String(cString: error)) }
        }
        let payload = try JSONSerialization.data(withJSONObject: request)
        guard let json = String(data: payload, encoding: .utf8),
              let response = json.withCString({ DialPerform(engine, $0) }) else {
            let message = DialError(engine).map { String(cString: $0) } ?? "游戏引擎返回空响应"
            throw EngineError.failure(message)
        }
        let copied = Data(String(cString: response).utf8)
        guard let envelope = try JSONSerialization.jsonObject(with: copied) as? [String: Any],
              let rawState = envelope["state"] as? [String: Any] else {
            throw EngineError.failure("游戏状态解析失败")
        }
        let state = GameState(rawState)
        var image: CGImage?
        if let front = envelope["front"] as? [[Any]] {
            image = try renderer.render(base: envelope["base"] as? [[Any]], front: front, crop: state.crop)
        }
        let saved = try envelope["save"].map { try JSONSerialization.data(withJSONObject: $0) }
        return EngineFrame(state: state, image: image, pulse: envelope["pulse"] as? [String: Any] ?? [:],
                           cue: envelope["cue"] as? Int ?? 0, saved: saved)
    }

    deinit { DialDestroy(engine) }
}

@MainActor
final class GameModel: ObservableObject {
    @Published private(set) var state = GameState()
    @Published private(set) var image: CGImage?
    @Published private(set) var error: String?
    @Published private(set) var ready = false
    private let worker = GameWorker()
    private let feedback = WatchFeedback()
    private let defaults: UserDefaults
    private var timer: Timer?
    private var lastTick = ProcessInfo.processInfo.systemUptime
    private var tickPending = false
    private var active = true
    private let recordsKey = "dialarcade.records.v1"

    var card: GameCard { GameCard.all[state.index] }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        var request: [String: Any] = ["type": "restore"]
        if let saved = defaults.data(forKey: recordsKey),
           let value = try? JSONSerialization.jsonObject(with: saved) {
            request["data"] = value
        }
        send(request) { [weak self] in self?.ready = true }
    }

    func send(_ type: String, _ values: [String: Any] = [:]) {
        var request = values
        request["type"] = type
        send(request)
    }

    private func send(_ request: [String: Any], completion: (() -> Void)? = nil) {
        worker.perform(request) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let frame):
                if state != frame.state { state = frame.state }
                if let rendered = frame.image { image = rendered }
                if let saved = frame.saved { defaults.set(saved, forKey: recordsKey) }
                if active { feedback.emit(frame.pulse, cue: frame.cue, state: frame.state) }
                synchronizeTimer()
            case .failure(let failure):
                error = failure.localizedDescription
                stopTimer()
                feedback.stop()
            }
            completion?()
        }
    }

    func open(_ index: Int) {
        image = nil
        send("open", ["index": index])
    }

    func changeActivity(_ isActive: Bool) {
        active = isActive
        if isActive {
            synchronizeTimer()
        } else {
            stopTimer()
            feedback.stop()
            send("background")
        }
    }

    private func synchronizeTimer() {
        guard active && error == nil && state.live else { stopTimer(); return }
        guard timer == nil else { return }
        lastTick = ProcessInfo.processInfo.systemUptime
        let next = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        next.tolerance = 0.003
        timer = next
        RunLoop.main.add(next, forMode: .common)
    }

    private func tick() {
        guard !tickPending, active, state.live else { return }
        let now = ProcessInfo.processInfo.systemUptime
        let elapsed = min(0.1, max(0, now - lastTick))
        lastTick = now
        tickPending = true
        send(["type": "tick", "dt": elapsed]) { [weak self] in self?.tickPending = false }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
