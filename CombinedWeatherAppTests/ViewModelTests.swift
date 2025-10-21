/// Unit Tests for ViewModels
/// Demonstrates TDD approach for testing business logic

import XCTest
import Combine
@testable import CombinedWeatherApp

@MainActor
final class ViewModelTests: XCTestCase {
  var mockWeatherFetcher: MockWeatherFetcher!
  var cancellables: Set<AnyCancellable>!

  override func setUpWithError() throws {
    try super.setUpWithError()
    mockWeatherFetcher = MockWeatherFetcher()
    cancellables = []
  }

  override func tearDownWithError() throws {
    mockWeatherFetcher = nil
    cancellables = nil
    try super.tearDownWithError()
  }

  // MARK: - CurrentWeatherViewModel Tests

  func testCurrentWeatherViewModel_Refresh_Success() {
    // Given
    let viewModel = CurrentWeatherViewModel(
      city: "Seoul",
      weatherFetcher: mockWeatherFetcher
    )
    let expectation = expectation(description: "Refresh weather")

    mockWeatherFetcher.shouldSucceed = true

    // When
    viewModel.$dataSource
      .dropFirst()
      .sink { data in
        if data != nil {
          expectation.fulfill()
        }
      }
      .store(in: &cancellables)

    viewModel.refresh()

    // Then
    wait(for: [expectation], timeout: 2.0)
    XCTAssertNotNil(viewModel.dataSource)
  }

  func testCurrentWeatherViewModel_Refresh_Failure() {
    // Given
    let viewModel = CurrentWeatherViewModel(
      city: "InvalidCity",
      weatherFetcher: mockWeatherFetcher
    )
    let expectation = expectation(description: "Refresh weather failure")

    mockWeatherFetcher.shouldSucceed = false

    // When
    viewModel.$dataSource
      .dropFirst()
      .sink { data in
        expectation.fulfill()
      }
      .store(in: &cancellables)

    viewModel.refresh()

    // Then
    wait(for: [expectation], timeout: 2.0)
    XCTAssertNil(viewModel.dataSource)
  }

  func testCurrentWeatherViewModel_RefreshAsync_Success() async {
    // Given
    let viewModel = CurrentWeatherViewModel(
      city: "Seoul",
      weatherFetcher: mockWeatherFetcher
    )
    mockWeatherFetcher.shouldSucceed = true

    // When
    await viewModel.refreshAsync()

    // Then
    XCTAssertNotNil(viewModel.dataSource)
    XCTAssertEqual(viewModel.city, "Seoul")
  }

  // MARK: - WeeklyWeatherViewModel Tests

  func testWeeklyWeatherViewModel_FetchWeather_Success() {
    // Given
    let viewModel = WeeklyWeatherViewModel(weatherFetcher: mockWeatherFetcher)
    let expectation = expectation(description: "Fetch weekly weather")

    mockWeatherFetcher.shouldSucceed = true

    // When
    viewModel.$dataSource
      .dropFirst()
      .sink { data in
        if !data.isEmpty {
          expectation.fulfill()
        }
      }
      .store(in: &cancellables)

    viewModel.fetchWeather(forCity: "Seoul")

    // Then
    wait(for: [expectation], timeout: 2.0)
    XCTAssertFalse(viewModel.dataSource.isEmpty)
  }

  func testWeeklyWeatherViewModel_FetchWeatherAsync_Success() async {
    // Given
    let viewModel = WeeklyWeatherViewModel(weatherFetcher: mockWeatherFetcher)
    mockWeatherFetcher.shouldSucceed = true

    // When
    await viewModel.fetchWeatherAsync(forCity: "Seoul")

    // Then
    XCTAssertFalse(viewModel.dataSource.isEmpty)
  }

  // MARK: - DailyWeatherRowViewModel Tests

  func testDailyWeatherRowViewModel_Properties() {
    // Given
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

    // When
    let viewModel = DailyWeatherRowViewModel(item: item)

    // Then
    XCTAssertEqual(viewModel.temperature, "20.5")
    XCTAssertEqual(viewModel.title, "Clear")
    XCTAssertEqual(viewModel.fullDescription, "Clear sky")
    XCTAssertFalse(viewModel.day.isEmpty)
    XCTAssertFalse(viewModel.month.isEmpty)
  }

  func testDailyWeatherRowViewModel_Equality() {
    // Given
    let date = Date()
    let item1 = WeeklyForecastResponse.Item(
      date: date,
      main: WeeklyForecastResponse.MainClass(temp: 20.5),
      weather: [
        WeeklyForecastResponse.Weather(
          main: .clear,
          weatherDescription: "Clear sky"
        )
      ]
    )
    let item2 = WeeklyForecastResponse.Item(
      date: date,
      main: WeeklyForecastResponse.MainClass(temp: 21.5),
      weather: [
        WeeklyForecastResponse.Weather(
          main: .clouds,
          weatherDescription: "Cloudy"
        )
      ]
    )

    let viewModel1 = DailyWeatherRowViewModel(item: item1)
    let viewModel2 = DailyWeatherRowViewModel(item: item2)

    // When/Then - Same day should be equal
    XCTAssertEqual(viewModel1, viewModel2)
    XCTAssertEqual(viewModel1.hashValue, viewModel2.hashValue)
  }
}

// MARK: - Mock Weather Fetcher

final class MockWeatherFetcher: WeatherFetchable, WeatherFetchableAsync {
  var shouldSucceed = true

  func weeklyWeatherForecast(forCity city: String) -> AnyPublisher<WeeklyForecastResponse, WeatherError> {
    if shouldSucceed {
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
      let response = WeeklyForecastResponse(list: [item])
      return Just(response)
        .setFailureType(to: WeatherError.self)
        .eraseToAnyPublisher()
    } else {
      return Fail(error: WeatherError.network(description: "Mock error"))
        .eraseToAnyPublisher()
    }
  }

  func currentWeatherForecast(forCity city: String) -> AnyPublisher<CurrentWeatherForecastResponse, WeatherError> {
    if shouldSucceed {
      let response = CurrentWeatherForecastResponse(
        coord: CurrentWeatherForecastResponse.Coord(lon: 126.9778, lat: 37.5683),
        main: CurrentWeatherForecastResponse.Main(
          temperature: 20.5,
          humidity: 65,
          maxTemperature: 22.0,
          minTemperature: 18.0
        )
      )
      return Just(response)
        .setFailureType(to: WeatherError.self)
        .eraseToAnyPublisher()
    } else {
      return Fail(error: WeatherError.network(description: "Mock error"))
        .eraseToAnyPublisher()
    }
  }

  func weeklyWeatherForecast(forCity city: String) async throws -> WeeklyForecastResponse {
    if shouldSucceed {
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
    } else {
      throw WeatherError.network(description: "Mock error")
    }
  }

  func currentWeatherForecast(forCity city: String) async throws -> CurrentWeatherForecastResponse {
    if shouldSucceed {
      return CurrentWeatherForecastResponse(
        coord: CurrentWeatherForecastResponse.Coord(lon: 126.9778, lat: 37.5683),
        main: CurrentWeatherForecastResponse.Main(
          temperature: 20.5,
          humidity: 65,
          maxTemperature: 22.0,
          minTemperature: 18.0
        )
      )
    } else {
      throw WeatherError.network(description: "Mock error")
    }
  }
}
