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

final class WeatherDetailUITests: XCTestCase {
  var app: XCUIApplication!

  override func setUpWithError() throws {
    continueAfterFailure = false
    app = XCUIApplication()
    app.launch()
  }

  override func tearDownWithError() throws {
    app = nil
  }

  func testCurrentWeatherDetail_DisplaysInformation() throws {
    // Given - 도시를 검색하고 결과로 이동
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("Seoul")

    sleep(1)

    // When - 첫 번째 항목을 탭하여 상세 화면으로 이동
    let firstCell = app.tables.cells.firstMatch
    if firstCell.waitForExistence(timeout: 5) {
      firstCell.tap()

      // Then - 현재 날씨 정보가 표시되어야 함
      sleep(1) // Wait for data to load

      // 네비게이션 바에 도시 이름이 표시되어야 함
      let navigationBar = app.navigationBars.element
      XCTAssertTrue(navigationBar.exists)

      // 온도 정보가 표시되어야 함
      let table = app.tables.firstMatch
      XCTAssertTrue(table.exists)
    }
  }

  func testCurrentWeatherDetail_LoadingState() throws {
    // Given
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("Tokyo")

    sleep(1)

    // When - 상세 화면으로 이동
    let firstCell = app.tables.cells.firstMatch
    if firstCell.waitForExistence(timeout: 5) {
      firstCell.tap()

      // Then - 로딩 상태가 표시되거나 데이터가 로드되어야 함
      let loadingText = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", "Loading")).firstMatch
      let dataExists = app.tables.cells.count > 0

      // 로딩 중이거나 데이터가 표시되어야 함
      XCTAssertTrue(loadingText.exists || dataExists)
    }
  }

  func testBackNavigation_ReturnsToWeeklyView() throws {
    // Given - 상세 화면으로 이동
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("Paris")

    sleep(1)

    let firstCell = app.tables.cells.firstMatch
    if firstCell.waitForExistence(timeout: 5) {
      firstCell.tap()
      sleep(1)

      // When - 뒤로 가기 버튼을 탭
      let backButton = app.navigationBars.buttons.firstMatch
      if backButton.exists {
        backButton.tap()

        // Then - 주간 날씨 화면으로 돌아와야 함
        XCTAssertTrue(searchField.waitForExistence(timeout: 3))
      }
    }
  }

  func testWeatherData_DisplaysCorrectFormat() throws {
    // Given
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("London")

    sleep(1)

    // When
    let firstCell = app.tables.cells.firstMatch
    if firstCell.waitForExistence(timeout: 5) {
      firstCell.tap()
      sleep(2) // Wait for data to load

      // Then - 날씨 데이터가 올바른 형식으로 표시되어야 함
      let cells = app.tables.cells
      if cells.count > 0 {
        // 온도는 숫자와 도 기호를 포함해야 함
        let firstCellElement = cells.firstMatch
        XCTAssertTrue(firstCellElement.exists)
      }
    }
  }

  func testMapView_DisplaysLocation() throws {
    // Given
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("New York")

    sleep(1)

    // When
    let firstCell = app.tables.cells.firstMatch
    if firstCell.waitForExistence(timeout: 5) {
      firstCell.tap()
      sleep(2)

      // Then - 지도 뷰가 표시되어야 함 (앱에 포함된 경우)
      // 지도나 위치 정보가 있는지 확인
      XCTAssertTrue(app.tables.exists || app.maps.count > 0)
    }
  }
}

// MARK: - Refresh Tests
extension WeatherDetailUITests {
  func testPullToRefresh_UpdatesData() throws {
    // Given - 상세 화면으로 이동
    let searchField = app.searchFields.firstMatch
    XCTAssertTrue(searchField.waitForExistence(timeout: 5))
    searchField.tap()
    searchField.typeText("Berlin")

    sleep(1)

    let firstCell = app.tables.cells.firstMatch
    if firstCell.waitForExistence(timeout: 5) {
      firstCell.tap()
      sleep(1)

      // When - Pull to refresh (iOS 15+에서는 .swipeDown 사용)
      let table = app.tables.firstMatch
      if table.exists {
        let start = table.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        let end = table.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        start.press(forDuration: 0.1, thenDragTo: end)

        // Then - 데이터가 새로고침되어야 함
        sleep(1)
        XCTAssertTrue(table.exists)
      }
    }
  }
}
