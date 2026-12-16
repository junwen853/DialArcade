import CoreGraphics
import Foundation
import ImageIO
import XCTest
@testable import DialArcadeWatch

final class NativeCoreTests: XCTestCase {
    private var engine: OpaquePointer!

    override func setUpWithError() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "GameCore", withExtension: "js"))
        let source = try String(contentsOf: url, encoding: .utf8)
        engine = source.withCString { DialCreate($0) }
        XCTAssertNotNil(engine)
        if let message = DialError(engine) { XCTFail(String(cString: message)) }
    }

    override func tearDown() {
        DialDestroy(engine)
        engine = nil
    }

    private func perform(_ type: String, _ values: [String: Any] = [:]) throws -> [String: Any] {
        var request = values
        request["type"] = type
        let data = try JSONSerialization.data(withJSONObject: request)
        let json = String(decoding: data, as: UTF8.self)
        let response = json.withCString { DialPerform(engine, $0) }
        guard let response else {
            let message = DialError(engine).map { String(cString: $0) } ?? "empty response"
            throw NSError(domain: "NativeCoreTests", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
        }
        return try XCTUnwrap(JSONSerialization.jsonObject(with: Data(String(cString: response).utf8)) as? [String: Any])
    }

    private func state(_ response: [String: Any]) throws -> GameState {
        GameState(try XCTUnwrap(response["state"] as? [String: Any]))
    }

    private func advance(_ seconds: Double) throws -> GameState {
        var result = GameState()
        for _ in 0..<Int(ceil(seconds / 0.05)) { result = try state(perform("tick", ["dt": 0.05])) }
        return result
    }

    func testTenNativeRoutesAndQuartzRendering() throws {
        for index in 0..<10 {
            let renderer = CanvasRenderer()
            let response = try perform("open", ["index": index])
            let snapshot = try state(response)
            XCTAssertEqual(snapshot.index, index)
            XCTAssertEqual(snapshot.screen, 2)
            let commands = try XCTUnwrap(response["front"] as? [[Any]])
            let image = try renderer.render(base: response["base"] as? [[Any]], front: commands, crop: snapshot.crop)
            XCTAssertEqual(image.width, Int(snapshot.crop[2] * 2))
            XCTAssertEqual(image.height, Int(snapshot.crop[3] * 2))
            let pixels = try XCTUnwrap(image.dataProvider?.data) as Data
            XCTAssertGreaterThan(pixels.filter { $0 > 40 }.count, 200)
            let png = NSMutableData()
            let destination = try XCTUnwrap(CGImageDestinationCreateWithData(png, "public.png" as CFString, 1, nil))
            CGImageDestinationAddImage(destination, image, nil)
            XCTAssertTrue(CGImageDestinationFinalize(destination))
            let attachment = XCTAttachment(data: png as Data, uniformTypeIdentifier: "public.png")
            attachment.name = "game-\(index)-native-render"
            attachment.lifetime = .keepAlways
            add(attachment)
            XCTAssertEqual(try state(perform("pause")).screen, 3)
            XCTAssertEqual(try state(perform("resume")).screen, 2)
            XCTAssertEqual(try state(perform("background")).screen, 3)
            XCTAssertEqual(try state(perform("leave")).screen, 0)
        }
    }

    func testBoardPrecisionReleaseCommitUndoAndCrown() throws {
        _ = try perform("open", ["index": 7])
        _ = try perform("down", ["x": 180, "y": 180])
        let drag = try state(perform("move", ["x": 224, "y": 180]))
        XCTAssertEqual(drag.selected, 61)
        XCTAssertEqual(drag.coordinate, "G6")
        let release = try state(perform("up", ["x": 224, "y": 180]))
        XCTAssertEqual(release.selected, drag.selected)
        XCTAssertTrue(release.valid)
        XCTAssertFalse(release.canUndo)
        XCTAssertTrue(try state(perform("commit")).canUndo)
        let afterAI = try advance(0.7)
        XCTAssertFalse(afterAI.thinking)
        XCTAssertTrue(afterAI.canUndo)
        XCTAssertFalse(try state(perform("undo")).canUndo)
        XCTAssertTrue(try state(perform("crown", ["delta": 8])).valid)
        _ = try perform("open", ["index": 8])
        let reversi = try state(perform("crown", ["delta": 8]))
        XCTAssertTrue(reversi.valid)
        XCTAssertEqual(reversi.coordinate, "D3")
    }

    func testNativeShotShooterAndLifecycle() throws {
        _ = try perform("open", ["index": 0])
        XCTAssertTrue(try state(perform("shoot", ["power": 0.4])).moving)
        _ = try perform("open", ["index": 6])
        _ = try perform("lookBegin")
        XCTAssertEqual(try state(perform("lookEnd", ["dx": 0, "dy": 0])).ammo, 11)
        XCTAssertGreaterThan(try state(perform("reload")).reload, 0)
        XCTAssertEqual(try advance(1.1).ammo, 12)
        XCTAssertTrue(try state(perform("walk")).autoWalk)
        _ = try advance(0.2)
        let pause = try state(perform("background"))
        XCTAssertEqual(pause.screen, 3)
        XCTAssertFalse(pause.autoWalk)
        let frozen = pause.remaining
        XCTAssertEqual(try advance(0.5).remaining, frozen)
        XCTAssertEqual(try state(perform("resume")).screen, 2)
        _ = try perform("walkBegin")
        _ = try perform("walkMove", ["dx": 35, "dy": 15])
        _ = try advance(0.15)
        _ = try perform("walkEnd", ["dx": 35, "dy": 15])
        XCTAssertFalse(try state(perform("cancel")).autoWalk)
    }

    func testSettingsPersistenceAndMalformedRequestRecovery() throws {
        let settings = try perform("settings", ["haptics": false, "sound": false, "level": 2])
        let saved = try XCTUnwrap(settings["save"] as? [String: Any])
        XCTAssertEqual(saved["haptics"] as? Bool, false)
        XCTAssertEqual(saved["hapticLevel"] as? Int, 2)
        let restored = try state(perform("restore", ["data": ["selected": 8, "best": [-7, 100], "haptics": true]]))
        XCTAssertEqual(restored.index, 8)
        XCTAssertTrue(restored.haptics)
        XCTAssertThrowsError(try perform("open", ["index": 99]))
        XCTAssertEqual(try state(perform("open", ["index": 2])).index, 2)
    }
}
