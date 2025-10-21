/// Unit Tests for WeatherFetcher
/// These tests demonstrate TDD (Test-Driven Development) principles

import XCTest
import Combine
@testable import CombinedWeatherApp

final class WeatherFetcherTests: XCTestCase {
  var sut: WeatherFetcher!
  var cancellables: Set<AnyCancellable>!

  override func setUpWithError() throws {
    try super.setUpWithError()
    // Create a mock URLSession for testing
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [MockURLProtocol.self]
    let session = URLSession(configuration: configuration)
    sut = WeatherFetcher(session: session)
    cancellables = []
  }

  override func tearDownWithError() throws {
    sut = nil
    cancellables = nil
    try super.tearDownWithError()
  }

  // MARK: - Async/Await Tests (Modern Swift 6.0+)

  func testWeeklyWeatherForecastAsync_Success() async throws {
    // Given
    let mockResponse = createMockWeeklyForecastResponse()
    MockURLProtocol.mockData = try JSONEncoder().encode(mockResponse)
    MockURLProtocol.mockResponse = HTTPURLResponse(
      url: URL(string: "https://api.openweathermap.org")!,
      statusCode: 200,
      httpVersion: nil,
      headerFields: nil
    )

    // When
    let result = try await sut.weeklyWeatherForecast(forCity: "Seoul")

    // Then
    XCTAssertEqual(result.list.count, mockResponse.list.count)
    XCTAssertEqual(result.list.first?.main.temp, mockResponse.list.first?.main.temp)
  }

  func testCurrentWeatherForecastAsync_Success() async throws {
    // Given
    let mockResponse = createMockCurrentWeatherResponse()
    MockURLProtocol.mockData = try JSONEncoder().encode(mockResponse)
    MockURLProtocol.mockResponse = HTTPURLResponse(
      url: URL(string: "https://api.openweathermap.org")!,
      statusCode: 200,
      httpVersion: nil,
      headerFields: nil
    )

    // When
    let result = try await sut.currentWeatherForecast(forCity: "Seoul")

    // Then
    XCTAssertEqual(result.main.temperature, mockResponse.main.temperature)
    XCTAssertEqual(result.coord.lat, mockResponse.coord.lat)
    XCTAssertEqual(result.coord.lon, mockResponse.coord.lon)
  }

  func testWeatherForecastAsync_NetworkError() async {
    // Given
    MockURLProtocol.mockError = URLError(.notConnectedToInternet)

    // When/Then
    do {
      _ = try await sut.weeklyWeatherForecast(forCity: "Seoul")
      XCTFail("Should have thrown an error")
    } catch let error as WeatherError {
      if case .network = error {
        // Expected error
      } else {
        XCTFail("Expected network error, got \(error)")
      }
    }
  }

  // MARK: - Combine Tests (Legacy)

  func testWeeklyWeatherForecast_Combine_Success() throws {
    // Given
    let expectation = expectation(description: "Fetch weekly weather")
    let mockResponse = createMockWeeklyForecastResponse()
    MockURLProtocol.mockData = try JSONEncoder().encode(mockResponse)
    MockURLProtocol.mockResponse = HTTPURLResponse(
      url: URL(string: "https://api.openweathermap.org")!,
      statusCode: 200,
      httpVersion: nil,
      headerFields: nil
    )

    var receivedResponse: WeeklyForecastResponse?

    // When
    sut.weeklyWeatherForecast(forCity: "Seoul")
      .sink(
        receiveCompletion: { completion in
          if case .failure = completion {
            XCTFail("Expected success")
          }
        },
        receiveValue: { response in
          receivedResponse = response
          expectation.fulfill()
        }
      )
      .store(in: &cancellables)

    // Then
    wait(for: [expectation], timeout: 2.0)
    XCTAssertNotNil(receivedResponse)
    XCTAssertEqual(receivedResponse?.list.count, mockResponse.list.count)
  }

  // MARK: - Helper Methods

  private func createMockWeeklyForecastResponse() -> WeeklyForecastResponse {
    let item = WeeklyForecastResponse.Item(
      date: Date(),
      main: WeeklyForecastResponse.MainClass(temp: 20.5),
      weather: [
        WeeklyForecastResponse.Weather(
          main: .clear,
          weatherDescription: "Clear sky"
        )
      ]
    )
    return WeeklyForecastResponse(list: [item])
  }

  private func createMockCurrentWeatherResponse() -> CurrentWeatherForecastResponse {
    return CurrentWeatherForecastResponse(
      coord: CurrentWeatherForecastResponse.Coord(lon: 126.9778, lat: 37.5683),
      main: CurrentWeatherForecastResponse.Main(
        temperature: 20.5,
        humidity: 65,
        maxTemperature: 22.0,
        minTemperature: 18.0
      )
    )
  }
}

// MARK: - Mock URLProtocol

class MockURLProtocol: URLProtocol {
  static var mockData: Data?
  static var mockResponse: HTTPURLResponse?
  static var mockError: Error?

  override class func canInit(with request: URLRequest) -> Bool {
    return true
  }

  override class func canonicalRequest(for request: URLRequest) -> URLRequest {
    return request
  }

  override func startLoading() {
    if let error = MockURLProtocol.mockError {
      client?.urlProtocol(self, didFailWithError: error)
      return
    }

    if let response = MockURLProtocol.mockResponse {
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    }

    if let data = MockURLProtocol.mockData {
      client?.urlProtocol(self, didLoad: data)
    }

    client?.urlProtocolDidFinishLoading(self)
  }

  override func stopLoading() {
    // No-op
  }
}
