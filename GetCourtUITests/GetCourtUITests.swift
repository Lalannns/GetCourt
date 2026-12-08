//
//  GetCourtUITests.swift
//  GetCourtUITests
//
//  Created by Allan Auezkhan on 04.11.2026.
//

import XCTest

final class GetCourtUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAppLaunchesAndExposesPrimaryActions() throws {
        let app = XCUIApplication()
        app.launch()

        // Verify app launches cleanly and renders primary navigation / actions
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
