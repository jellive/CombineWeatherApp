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

final class WeatherFetcherTests: XCTestCase {
  var sut: WeatherFetcher!
  var mockSession: URLSession!

  override func setUpWithError() throws {
    try super.setUpWithError()
    // Mock URLSession 설정
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [MockURLProtocol.self]
    mockSession = URLSession(configuration: configuration)
    sut = WeatherFetcher(session: mockSession)
  }

  override func tearDownWithError() throws {
    sut = nil
    mockSession = nil
    MockURLProtocol.requestHandler = nil
    try super.tearDownWithError()
  }

  func testWeeklyWeatherForecast_Success() async throws {
    // Given
    let expectedCity = "Seoul"
    let mockData = """
    {
      "list": [
        {
          "dt": 1609459200,
          "main": {
            "temp": 15.5
          },
          "weather": [
            {
              "main": "Clear",
              "description": "clear sky"
            }
          ]
        }
      ]
    }
    """.data(using: .utf8)!

    MockURLProtocol.requestHandler = { request in
      let response = HTTPURLResponse(
        url: request.url!,
        statusCode: 200,
        httpVersion: nil,
        headerFields: nil
      )!
      return (response, mockData)
    }

    // When
    let result = try await sut.weeklyWeatherForecast(forCity: expectedCity)

    // Then
    XCTAssertEqual(result.list.count, 1)
    XCTAssertEqual(result.list.first?.main.temp, 15.5)
    XCTAssertEqual(result.list.first?.weather.first?.main, .clear)
  }

  func testCurrentWeatherForecast_Success() async throws {
    // Given
    let expectedCity = "Seoul"
    let mockData = """
    {
      "coord": {
        "lon": 127.0,
        "lat": 37.5
      },
      "main": {
        "temp": 20.0,
        "humidity": 60,
        "temp_max": 22.0,
        "temp_min": 18.0
      }
    }
    """.data(using: .utf8)!

    MockURLProtocol.requestHandler = { request in
      let response = HTTPURLResponse(
        url: request.url!,
        statusCode: 200,
        httpVersion: nil,
        headerFields: nil
      )!
      return (response, mockData)
    }

    // When
    let result = try await sut.currentWeatherForecast(forCity: expectedCity)

    // Then
    XCTAssertEqual(result.coord.lon, 127.0)
    XCTAssertEqual(result.coord.lat, 37.5)
    XCTAssertEqual(result.main.temperature, 20.0)
    XCTAssertEqual(result.main.humidity, 60)
  }

  func testWeatherForecast_NetworkError() async {
    // Given
    MockURLProtocol.requestHandler = { request in
      throw URLError(.notConnectedToInternet)
    }

    // When/Then
    do {
      _ = try await sut.weeklyWeatherForecast(forCity: "Seoul")
      XCTFail("Expected error to be thrown")
    } catch let error as WeatherError {
      if case .network = error {
        // Success - expected error type
      } else {
        XCTFail("Expected WeatherError.network, got \(error)")
      }
    } catch {
      XCTFail("Expected WeatherError, got \(error)")
    }
  }

  func testWeatherForecast_ParsingError() async {
    // Given
    let invalidData = "Invalid JSON".data(using: .utf8)!

    MockURLProtocol.requestHandler = { request in
      let response = HTTPURLResponse(
        url: request.url!,
        statusCode: 200,
        httpVersion: nil,
        headerFields: nil
      )!
      return (response, invalidData)
    }

    // When/Then
    do {
      _ = try await sut.weeklyWeatherForecast(forCity: "Seoul")
      XCTFail("Expected error to be thrown")
    } catch let error as WeatherError {
      if case .parsing = error {
        // Success - expected error type
      } else {
        XCTFail("Expected WeatherError.parsing, got \(error)")
      }
    } catch {
      XCTFail("Expected WeatherError, got \(error)")
    }
  }
}

// MARK: - Mock URLProtocol
class MockURLProtocol: URLProtocol {
  static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

  override class func canInit(with request: URLRequest) -> Bool {
    return true
  }

  override class func canonicalRequest(for request: URLRequest) -> URLRequest {
    return request
  }

  override func startLoading() {
    guard let handler = MockURLProtocol.requestHandler else {
      fatalError("Handler is unavailable.")
    }

    do {
      let (response, data) = try handler(request)
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: data)
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  override func stopLoading() {
    // Required but not needed for mock
  }
}
