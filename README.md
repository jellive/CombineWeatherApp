# CombinedWeatherApp - Modern Swift 6.0 Weather Application

## 개요 (Overview)

이 프로젝트는 SwiftUI와 Combine 프레임워크를 사용한 날씨 앱으로, Swift 6.0의 최신 기능과 concurrency 모델을 적용하여 현대화되었습니다.

This is a weather application built with SwiftUI and Combine framework, modernized with Swift 6.0's latest features and concurrency model.

## 주요 변경사항 (Major Changes)

### 1. Swift 6.0으로 업그레이드
- **Swift 버전**: 5.0 → 6.0
- **iOS Deployment Target**: 13.0 → 17.0
- **Xcode 호환**: 11.0 → 16.0+

### 2. Strict Concurrency 적용
- 모든 데이터 모델에 `Sendable` 프로토콜 적용
- ViewModels에 `@MainActor` 적용
- Thread-safe 코드 구현

### 3. Modern Async/Await 지원
- Combine 기반 코드와 함께 async/await API 추가
- `WeatherFetchableAsync` 프로토콜을 통한 현대적 비동기 처리
- 기존 Combine 코드는 하위 호환성을 위해 유지

### 4. 테스팅 인프라 구축
- **Unit Tests**: TDD 방식의 단위 테스트
- **UI Tests**: E2E 테스트 시나리오
- Mock 객체를 활용한 테스트 격리

## 프로젝트 구조 (Project Structure)

```
CombinedWeatherApp/
├── CombinedWeatherApp/              # 메인 앱
│   ├── Weather/                     # 날씨 관련 기능
│   │   ├── CurrentWeather/          # 현재 날씨
│   │   ├── WeeklyWeather/           # 주간 날씨
│   │   └── OpenWeatherAPI/          # API 통신
│   ├── Utilities/                   # 유틸리티
│   └── Supporting Files/            # 지원 파일
├── CombinedWeatherAppTests/         # 단위 테스트
│   ├── WeatherFetcherTests.swift
│   └── ViewModelTests.swift
└── CombinedWeatherAppUITests/       # UI 테스트
    └── CombinedWeatherAppUITests.swift
```

## 기술 스택 (Tech Stack)

- **Language**: Swift 6.0
- **UI Framework**: SwiftUI
- **Reactive**: Combine + async/await
- **Architecture**: MVVM
- **Testing**: XCTest (Unit & UI)
- **iOS Version**: 17.0+

## 설정 방법 (Setup)

### 1. 요구사항
- Xcode 16.0 이상
- macOS Sonoma 이상
- iOS 17.0+ 시뮬레이터 또는 기기

### 2. API 키 설정
OpenWeatherMap API 키를 설정해야 합니다:

1. [OpenWeatherMap](https://openweathermap.org/api)에서 무료 API 키 발급
2. `WeatherFetcher.swift` 파일의 `OpenWeatherAPI.key`를 본인의 키로 변경

```swift
struct OpenWeatherAPI {
  static let key = "YOUR_API_KEY_HERE"  // 여기에 API 키 입력
}
```

### 3. 프로젝트 열기
```bash
cd CombineWeatherApp
open CombinedWeatherApp.xcodeproj
```

## 테스트 실행 (Running Tests)

### Unit Tests (단위 테스트)

Xcode에서:
```
⌘ + U (Cmd + U)
```

터미널에서:
```bash
xcodebuild test \
  -project CombinedWeatherApp.xcodeproj \
  -scheme CombinedWeatherApp \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

### UI Tests (E2E 테스트)

Xcode에서:
1. Test Navigator 열기 (⌘ + 6)
2. CombinedWeatherAppUITests 선택
3. 테스트 실행

터미널에서:
```bash
xcodebuild test \
  -project CombinedWeatherApp.xcodeproj \
  -scheme CombinedWeatherApp \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:CombinedWeatherAppUITests
```

## TDD 개발 프로세스 (TDD Development Process)

이 프로젝트는 TDD(Test-Driven Development) 원칙을 따릅니다:

### 1. Red Phase (실패하는 테스트 작성)
```swift
func testWeatherFetch_Success() async throws {
  // Given
  let fetcher = WeatherFetcher()

  // When
  let result = try await fetcher.weeklyWeatherForecast(forCity: "Seoul")

  // Then
  XCTAssertNotNil(result)
}
```

### 2. Green Phase (최소한의 코드로 테스트 통과)
```swift
func weeklyWeatherForecast(forCity city: String) async throws -> WeeklyForecastResponse {
  // 구현...
}
```

### 3. Refactor Phase (코드 개선)
- 중복 제거
- 가독성 향상
- 성능 최적화

## 주요 기능 및 코드 예제 (Key Features & Code Examples)

### 1. Async/Await 네트워킹
```swift
// Modern async/await
let weather = try await weatherFetcher.currentWeatherForecast(forCity: "Seoul")

// Legacy Combine (여전히 지원)
weatherFetcher.currentWeatherForecast(forCity: "Seoul")
  .sink(receiveCompletion: { _ in }, receiveValue: { weather in })
  .store(in: &cancellables)
```

### 2. Swift 6 Concurrency
```swift
@MainActor
final class CurrentWeatherViewModel: ObservableObject {
  @Published var dataSource: CurrentWeatherRowViewModel?

  func refreshAsync() async {
    let response = try await fetcher.currentWeatherForecast(forCity: city)
    self.dataSource = CurrentWeatherRowViewModel(item: response)
  }
}
```

### 3. Sendable 타입
```swift
struct WeeklyForecastResponse: Codable, Sendable {
  let list: [Item]

  struct Item: Codable, Sendable {
    let date: Date
    let main: MainClass
    let weather: [Weather]
  }
}
```

## 테스트 커버리지 (Test Coverage)

### Unit Tests
- ✅ WeatherFetcher (Combine & async/await)
- ✅ ViewModels (데이터 바인딩, 에러 처리)
- ✅ Response 모델 (Codable, Sendable)
- ✅ Mock 객체를 활용한 격리 테스트

### UI Tests
- ✅ 앱 실행 테스트
- ✅ 도시 검색 플로우
- ✅ 날씨 데이터 표시
- ✅ 에러 처리 (잘못된 도시명)
- ✅ 성능 테스트
- ✅ 접근성 테스트

## CI/CD 통합 (CI/CD Integration)

GitHub Actions 예제:
```yaml
name: Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run tests
        run: |
          xcodebuild test \
            -project CombinedWeatherApp.xcodeproj \
            -scheme CombinedWeatherApp \
            -destination 'platform=iOS Simulator,name=iPhone 15'
```

## 성능 최적화 (Performance Optimizations)

1. **메모리 관리**
   - `AnyCancellable`을 통한 자동 구독 해제
   - `[weak self]` 캡처로 순환 참조 방지

2. **네트워크 최적화**
   - Debounce를 통한 과도한 API 호출 방지
   - 에러 처리 및 재시도 로직

3. **UI 반응성**
   - `@MainActor`를 통한 UI 업데이트 보장
   - 비동기 작업의 백그라운드 실행

## 문제 해결 (Troubleshooting)

### 빌드 에러
1. **Swift 버전 불일치**
   - Xcode 16.0 이상 사용 확인
   - Build Settings에서 Swift Language Version이 6.0인지 확인

2. **Concurrency 경고**
   - `SWIFT_STRICT_CONCURRENCY = complete` 설정 확인
   - Sendable 프로토콜 준수 확인

### 테스트 실패
1. **API 키 에러**
   - OpenWeatherMap API 키가 올바른지 확인
   - Mock 테스트는 실제 API 호출 없이 동작

2. **타임아웃**
   - 네트워크 연결 확인
   - 테스트 타임아웃 시간 조정

## 기여 방법 (Contributing)

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Write tests for your changes (TDD!)
4. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
5. Push to the branch (`git push origin feature/AmazingFeature`)
6. Open a Pull Request

## 라이선스 (License)

Copyright (c) 2019 Razeware LLC

## 참고 자료 (References)

- [Swift 6.0 Documentation](https://docs.swift.org/swift-book/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [Combine Framework](https://developer.apple.com/documentation/combine)
- [Swift Concurrency](https://docs.swift.org/swift-book/LanguageGuide/Concurrency.html)
- [XCTest Documentation](https://developer.apple.com/documentation/xctest)
- [OpenWeatherMap API](https://openweathermap.org/api)

## 변경 이력 (Changelog)

### v2.0.0 (2025)
- ✨ Swift 6.0으로 업그레이드
- ✨ Async/await 지원 추가
- ✨ Strict concurrency 적용
- ✨ Unit Tests 추가
- ✨ UI Tests 추가
- ✨ iOS 17.0+ 지원
- 📚 문서 개선

### v1.0.0 (2019)
- 🎉 초기 릴리스
- SwiftUI + Combine 구현
- 날씨 데이터 표시

---

**Made with ❤️ using Swift 6.0 and SwiftUI**
