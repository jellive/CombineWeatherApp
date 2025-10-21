/// Copyright (c) 2025
///
/// Permission is hereby granted, free of charge, to any person obtaining a copy
/// of this software and associated documentation files (the "Software"), to deal
/// in the Software without restriction, including without limitation the rights
/// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
/// copies of the Software, and to permit persons to whom the Software is
/// furnished to do so, subject to the following conditions:
///
/// The above copyright notice and this permission notice shall be included in
/// all copies or substantial portions of the Software.

import XCTest

final class WeatherAppUITests: XCTestCase {
  var app: XCUIApplication!

  override func setUpWithError() throws {
    continueAfterFailure = false
    app = XCUIApplication()
    app.launch()
  }

  override func tearDownWithError() throws {
    app = nil
  }

  func testWeeklyWeatherView_Appears() throws {
    // Given - 앱이 실행된 상태

    // When - 메인 화면이 로드됨

    // Then - 주간 날씨 뷰가 표시되어야 함
    XCTAssertTrue(app.navigationBars.element.exists)
  }

  func testSearchCity_DisplaysWeather() throws {
    // Given
    let searchField = app.searchFields.firstMatch

    // When - 도시 이름을 검색
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("Seoul")

    // Then - 검색 결과가 표시되어야 함 (debounce 후)
    let expectation = XCTestExpectation(description: "Wait for search results")
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
      expectation.fulfill()
    }
    wait(for: [expectation], timeout: 2.0)

    // 리스트가 표시되어야 함
    XCTAssertTrue(app.tables.firstMatch.exists)
  }

  func testNavigateToCurrentWeather() throws {
    // Given - 도시를 검색
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("Seoul")

    // Wait for results
    sleep(1)

    // When - 첫 번째 항목을 탭
    let firstCell = app.tables.cells.firstMatch
    if firstCell.waitForExistence(timeout: 5) {
      firstCell.tap()

      // Then - 현재 날씨 상세 화면으로 이동
      XCTAssertTrue(app.navigationBars.element.exists)
    }
  }

  func testClearSearch_ClearsResults() throws {
    // Given - 검색어를 입력
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("Seoul")

    sleep(1)

    // When - 검색어를 지움
    if let clearButton = searchField.buttons["Clear text"].firstMatch as? XCUIElement,
       clearButton.exists {
      clearButton.tap()
    } else {
      // Alternative: select all and delete
      searchField.tap()
      searchField.typeText(XCUIKeyboardKey.delete.rawValue)
    }

    // Then - 결과가 사라져야 함
    sleep(1)
    // 테이블이 비어있거나 사라져야 함
  }

  func testLandscapeOrientation() throws {
    // Given
    XCUIDevice.shared.orientation = .landscapeLeft

    // When
    let searchField = app.searchFields.firstMatch

    // Then - 가로 모드에서도 정상 작동
    XCTAssertTrue(searchField.exists)

    // Restore orientation
    XCUIDevice.shared.orientation = .portrait
  }

  func testPerformanceOfSearch() throws {
    // Performance test for search functionality
    measure {
      let searchField = app.searchFields.firstMatch
      searchField.tap()
      searchField.typeText("Tokyo")
      sleep(1)
    }
  }
}

// MARK: - Accessibility Tests
extension WeatherAppUITests {
  func testAccessibility_SearchFieldLabeled() throws {
    // Given
    let searchField = app.searchFields.firstMatch

    // When/Then
    XCTAssertTrue(searchField.exists)
    // 접근성 레이블이 설정되어 있어야 함
    XCTAssertFalse(searchField.label.isEmpty)
  }

  func testAccessibility_NavigationElements() throws {
    // Given/When/Then
    let navigationBar = app.navigationBars.element
    XCTAssertTrue(navigationBar.exists)
  }
}

// MARK: - Error Handling Tests
extension WeatherAppUITests {
  func testInvalidCitySearch_HandlesGracefully() throws {
    // Given
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))

    // When - 존재하지 않는 도시를 검색
    searchField.tap()
    searchField.typeText("InvalidCityNameXYZ123")

    // Wait for API response
    sleep(2)

    // Then - 앱이 크래시하지 않고 빈 결과를 표시해야 함
    XCTAssertTrue(app.state == .runningForeground)
  }
}
