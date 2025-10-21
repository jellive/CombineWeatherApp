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
@testable import CombinedWeatherApp

final class UtilityTests: XCTestCase {

  // MARK: - Array Extension Tests
  func testRemoveDuplicates() {
    // Given
    struct TestItem: Identifiable, Hashable {
      let id: Int
      let name: String
    }

    let items = [
      TestItem(id: 1, name: "A"),
      TestItem(id: 2, name: "B"),
      TestItem(id: 1, name: "A"),
      TestItem(id: 3, name: "C"),
      TestItem(id: 2, name: "B")
    ]

    // When
    let uniqueItems = items.removeDuplicates()

    // Then
    XCTAssertEqual(uniqueItems.count, 3)
    XCTAssertEqual(uniqueItems[0].id, 1)
    XCTAssertEqual(uniqueItems[1].id, 2)
    XCTAssertEqual(uniqueItems[2].id, 3)
  }

  func testRemoveDuplicates_EmptyArray() {
    // Given
    let items: [Int] = []

    // When
    let uniqueItems = items.removeDuplicates()

    // Then
    XCTAssertTrue(uniqueItems.isEmpty)
  }

  // MARK: - Parsing Tests
  func testDecode_Success() throws {
    // Given
    struct TestModel: Codable {
      let name: String
      let age: Int
    }

    let jsonString = """
    {
      "name": "John",
      "age": 30
    }
    """
    let data = jsonString.data(using: .utf8)!

    // When
    let result: TestModel = try decode(data)

    // Then
    XCTAssertEqual(result.name, "John")
    XCTAssertEqual(result.age, 30)
  }

  func testDecode_Failure() {
    // Given
    struct TestModel: Codable {
      let name: String
      let age: Int
    }

    let invalidData = "Invalid JSON".data(using: .utf8)!

    // When/Then
    XCTAssertThrowsError(try decode(invalidData) as TestModel) { error in
      guard let weatherError = error as? WeatherError else {
        XCTFail("Expected WeatherError")
        return
      }

      if case .parsing = weatherError {
        // Success - expected error type
      } else {
        XCTFail("Expected WeatherError.parsing")
      }
    }
  }

  func testDecode_DateDecoding() throws {
    // Given
    struct TestModel: Codable {
      let timestamp: Date
    }

    let jsonString = """
    {
      "timestamp": 1609459200
    }
    """
    let data = jsonString.data(using: .utf8)!

    // When
    let result: TestModel = try decode(data)

    // Then
    XCTAssertEqual(result.timestamp, Date(timeIntervalSince1970: 1609459200))
  }

  // MARK: - Formatters Tests
  func testFormatters_Exist() {
    // Given/When
    let dateFormatter = DateFormatter.yearMonthDay
    let timeFormatter = DateFormatter.time

    // Then
    XCTAssertNotNil(dateFormatter)
    XCTAssertNotNil(timeFormatter)
    XCTAssertEqual(dateFormatter.dateFormat, "yyyy-MM-dd")
    XCTAssertEqual(timeFormatter.dateFormat, "HH:mm")
  }
}
