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

@MainActor
final class ViewModelTests: XCTestCase {
  var mockWeatherFetcher: MockWeatherFetcher!

  override func setUpWithError() throws {
    try super.setUpWithError()
    mockWeatherFetcher = MockWeatherFetcher()
  }

  override func tearDownWithError() throws {
    mockWeatherFetcher = nil
    try super.tearDownWithError()
  }

  // MARK: - CurrentWeatherViewModel Tests
  func testCurrentWeatherViewModel_RefreshSuccess() async {
    // Given
    let expectedCity = "Seoul"
    let mockResponse = CurrentWeatherForecastResponse(
      coord: CurrentWeatherForecastResponse.Coord(lon: 127.0, lat: 37.5),
      main: CurrentWeatherForecastResponse.Main(
        temperature: 20.0,
        humidity: 60,
        maxTemperature: 22.0,
        minTemperature: 18.0
      )
    )
    mockWeatherFetcher.currentWeatherResult = .success(mockResponse)

    let sut = CurrentWeatherViewModel(city: expectedCity, weatherFetcher: mockWeatherFetcher)

    // When
    await sut.refresh()

    // Then
    XCTAssertNotNil(sut.dataSource)
    XCTAssertEqual(sut.dataSource?.temperature, "20.0°")
  }

  func testCurrentWeatherViewModel_RefreshFailure() async {
    // Given
    mockWeatherFetcher.currentWeatherResult = .failure(.network(description: "Network error"))

    let sut = CurrentWeatherViewModel(city: "Seoul", weatherFetcher: mockWeatherFetcher)

    // When
    await sut.refresh()

    // Then
    XCTAssertNil(sut.dataSource)
  }

  // MARK: - WeeklyWeatherViewModel Tests
  func testWeeklyWeatherViewModel_FetchWeatherSuccess() async {
    // Given
    let mockItem = WeeklyForecastResponse.Item(
      date: Date(timeIntervalSince1970: 1609459200),
      main: WeeklyForecastResponse.MainClass(temp: 15.5),
      weather: [
        WeeklyForecastResponse.Weather(
          main: .clear,
          weatherDescription: "clear sky"
        )
      ]
    )
    let mockResponse = WeeklyForecastResponse(list: [mockItem, mockItem])
    mockWeatherFetcher.weeklyWeatherResult = .success(mockResponse)

    let sut = WeeklyWeatherViewModel(weatherFetcher: mockWeatherFetcher)

    // When
    sut.fetchWeather(forCity: "Seoul")

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds

    // Then
    XCTAssertFalse(sut.dataSource.isEmpty)
  }

  func testWeeklyWeatherViewModel_FetchWeatherFailure() async {
    // Given
    mockWeatherFetcher.weeklyWeatherResult = .failure(.network(description: "Network error"))

    let sut = WeeklyWeatherViewModel(weatherFetcher: mockWeatherFetcher)

    // When
    sut.fetchWeather(forCity: "Seoul")

    // Wait for async task to complete
    try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds

    // Then
    XCTAssertTrue(sut.dataSource.isEmpty)
  }
}

// MARK: - Mock WeatherFetcher
class MockWeatherFetcher: WeatherFetchable {
  var weeklyWeatherResult: Result<WeeklyForecastResponse, WeatherError>?
  var currentWeatherResult: Result<CurrentWeatherForecastResponse, WeatherError>?

  func weeklyWeatherForecast(forCity city: String) async throws -> WeeklyForecastResponse {
    guard let result = weeklyWeatherResult else {
      throw WeatherError.network(description: "No mock result set")
    }

    switch result {
    case .success(let response):
      return response
    case .failure(let error):
      throw error
    }
  }

  func currentWeatherForecast(forCity city: String) async throws -> CurrentWeatherForecastResponse {
    guard let result = currentWeatherResult else {
      throw WeatherError.network(description: "No mock result set")
    }

    switch result {
    case .success(let response):
      return response
    case .failure(let error):
      throw error
    }
  }
}
