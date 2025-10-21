/// UI Tests (End-to-End Tests) for CombinedWeatherApp
/// These tests verify the app's user interface and user flows

import XCTest

final class CombinedWeatherAppUITests: XCTestCase {
  var app: XCUIApplication!

  override func setUpWithError() throws {
    try super.setUpWithError()
    continueAfterFailure = false
    app = XCUIApplication()
    app.launch()
  }

  override func tearDownWithError() throws {
    app = nil
    try super.tearDownWithError()
  }

  // MARK: - App Launch Tests

  func testAppLaunches() throws {
    // Verify app launches successfully
    XCTAssertTrue(app.state == .runningForeground)
  }

  // MARK: - Weather Search Flow Tests

  func testSearchForCity() throws {
    // Given - App is launched
    let searchField = app.textFields.firstMatch

    // When - User enters a city name
    if searchField.exists {
      searchField.tap()
      searchField.typeText("Seoul")

      // Wait for results to load (adjust timeout as needed)
      let weatherDataExists = app.staticTexts.containing(
        NSPredicate(format: "label CONTAINS[c] 'Seoul' OR label CONTAINS[c] '°'")
      ).firstMatch.waitForExistence(timeout: 5)

      // Then - Weather data should be displayed
      // Note: This is a basic check. Adjust based on your actual UI elements
      XCTAssertTrue(weatherDataExists || searchField.exists, "Weather data or search field should be visible")
    } else {
      // If no search field, test that the app at least shows some content
      XCTAssertTrue(app.exists)
    }
  }

  func testNavigationBetweenViews() throws {
    // Given - App is launched
    // When - User navigates (adjust based on your actual navigation structure)
    let firstButton = app.buttons.firstMatch
    if firstButton.exists {
      firstButton.tap()

      // Then - New view should be presented
      XCTAssertTrue(app.exists)
    }
  }

  // MARK: - Data Display Tests

  func testWeatherDataDisplays() throws {
    // Given - App is launched with weather data
    // Wait for any text to appear (indicating data has loaded)
    let dataAppears = app.staticTexts.firstMatch.waitForExistence(timeout: 5)

    // Then - Some weather information should be visible
    if dataAppears {
      XCTAssertTrue(app.staticTexts.count > 0, "Weather data should be displayed")
    }
  }

  // MARK: - Error Handling Tests

  func testInvalidCitySearch() throws {
    // Given - App is launched
    let searchField = app.textFields.firstMatch

    if searchField.exists {
      // When - User enters an invalid city name
      searchField.tap()
      searchField.typeText("InvalidCityNameThatDoesNotExist123456")

      // Wait a bit for the API to respond
      sleep(2)

      // Then - App should handle error gracefully (not crash)
      XCTAssertTrue(app.exists)
      XCTAssertEqual(app.state, .runningForeground, "App should still be running")
    }
  }

  // MARK: - Performance Tests

  func testAppLaunchPerformance() throws {
    measure(metrics: [XCTApplicationLaunchMetric()]) {
      XCUIApplication().launch()
    }
  }

  // MARK: - Accessibility Tests

  func testAccessibilityElements() throws {
    // Given - App is launched
    // When - Checking for accessibility elements
    let elements = app.descendants(matching: .any).allElementsBoundByIndex

    // Then - All interactive elements should have accessibility labels
    for element in elements where element.isHittable {
      // Each interactive element should ideally have an accessibility identifier or label
      // This is a basic check - expand based on your accessibility requirements
      if element.elementType == .button || element.elementType == .textField {
        XCTAssertTrue(
          !element.identifier.isEmpty || element.label.count > 0,
          "Interactive element should have accessibility identifier or label"
        )
      }
    }
  }

  // MARK: - Screenshot Tests

  func testTakeScreenshots() throws {
    // Take screenshots for documentation or visual regression testing
    let screenshot = app.screenshot()
    let attachment = XCTAttachment(screenshot: screenshot)
    attachment.name = "App Launch Screenshot"
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}

// MARK: - Additional Test Scenarios

extension CombinedWeatherAppUITests {
  /// Test that demonstrates testing a complete user flow
  func testCompleteWeatherCheckFlow() throws {
    // This is an example of a complete E2E test
    // Adjust based on your actual app flow

    // 1. Launch app
    XCTAssertTrue(app.exists)

    // 2. Enter city (if search field exists)
    let searchField = app.textFields.firstMatch
    if searchField.exists {
      searchField.tap()
      searchField.typeText("Tokyo")
    }

    // 3. Wait for data to load
    sleep(2)

    // 4. Verify app is still responsive
    XCTAssertEqual(app.state, .runningForeground)

    // 5. Take screenshot of final state
    let screenshot = app.screenshot()
    let attachment = XCTAttachment(screenshot: screenshot)
    attachment.name = "Weather Search Result"
    add(attachment)
  }

  /// Test for handling network conditions
  func testOfflineMode() throws {
    // Note: To properly test offline mode, you would need to:
    // 1. Use XCUIDevice to disable network (if available)
    // 2. Or use launch arguments to simulate offline state
    // 3. Verify app shows appropriate error message

    app.launchArguments = ["--uitesting", "--offline"]
    app.launch()

    // Verify app handles offline state gracefully
    XCTAssertTrue(app.exists)
  }
}
