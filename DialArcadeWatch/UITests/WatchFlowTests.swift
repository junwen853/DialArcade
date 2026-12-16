import XCTest

final class WatchFlowTests: XCTestCase {
    @MainActor
    func testLibraryBoardAndControls() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let pause = app.buttons["pause"]
        let library = app.scrollViews.firstMatch
        XCTAssertTrue(library.waitForExistence(timeout: 10))

        func capture(_ name: String) {
            let frame = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            frame.name = name
            frame.lifetime = .keepAlways
            add(frame)
        }
        func select(_ index: Int, scrollingDown: Bool) {
            let tile = app.buttons["game-\(index)"]
            for _ in 0..<18 {
                var forward = scrollingDown
                if tile.exists {
                    let midY = tile.frame.midY
                    if tile.isHittable && midY > 35 && midY < app.frame.height - 8 { break }
                    forward = midY > app.frame.midY
                }
                let bottom = app.coordinate(withNormalizedOffset: CGVector(dx: 0.48, dy: 0.78))
                let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.48, dy: 0.27))
                let start = forward ? bottom : top
                start.press(forDuration: 0.06, thenDragTo: forward ? top : bottom,
                            withVelocity: .slow, thenHoldForDuration: 0.22)
            }
            XCTAssertTrue(tile.isHittable)
            if index == 0 { capture("library") }
            tile.tap()
            XCTAssertTrue(pause.waitForExistence(timeout: 5))
            XCTAssertGreaterThanOrEqual(pause.frame.width, 44)
        }
        func leave() {
            pause.tap()
            XCTAssertTrue(app.buttons["resume"].waitForExistence(timeout: 5))
            let exit = app.buttons["leave"]
            XCTAssertTrue(exit.isHittable)
            exit.tap()
            XCTAssertTrue(library.waitForExistence(timeout: 5))
        }

        select(0, scrollingDown: false)
        XCTAssertTrue(app.buttons["power"].isHittable)
        capture("pool")
        pause.tap()
        XCTAssertTrue(app.buttons["resume"].waitForExistence(timeout: 5))
        capture("pause")
        app.buttons["resume"].tap()
        XCTAssertTrue(pause.waitForExistence(timeout: 5))
        leave()
        select(7, scrollingDown: true)
        let commit = app.buttons["commit"]
        XCTAssertFalse(commit.isEnabled)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.49)).tap()
        XCTAssertTrue(commit.isEnabled)
        XCTAssertGreaterThanOrEqual(commit.frame.height, 44)
        capture("gomoku")
        let zoom = app.buttons["zoom"]
        zoom.tap()
        let zoomChanged = NSPredicate(format: "label == %@", "全盘")
        expectation(for: zoomChanged, evaluatedWith: zoom)
        waitForExpectations(timeout: 3)
        capture("zoom")
        commit.tap()
        XCTAssertTrue(app.buttons["undo"].isEnabled)
        app.buttons["undo"].tap()
        XCTAssertFalse(app.buttons["undo"].isEnabled)
        leave()
        select(6, scrollingDown: false)
        XCTAssertTrue(app.buttons["walk"].isHittable)
        XCTAssertTrue(app.buttons["reload"].isHittable)
        capture("harbor")
        leave()
    }
}
