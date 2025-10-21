# 테스트 환경 설정 가이드

## 개요
이 프로젝트는 최신 Swift 5.10과 iOS 15.0을 타겟으로 하며, async/await를 사용한 현대적인 Swift 코드로 작성되었습니다.
Unit Test와 UI Test(e2e) 파일이 준비되어 있으며, Xcode에서 테스트 타겟을 추가하면 바로 사용할 수 있습니다.

## 프로젝트 업데이트 내역

### 1. 언어 및 플랫폼 업데이트
- **Swift 버전**: 5.0 → 5.10
- **iOS 최소 버전**: 13.0 → 15.0
- **Xcode 호환**: Xcode 14.0 이상 권장

### 2. 코드 현대화
#### Combine → async/await 전환
- `WeatherFetchable` 프로토콜을 async/await로 변경
- `WeatherFetcher` 구현을 `URLSession.data(for:)` 사용으로 현대화
- `Parsing.swift`의 decode 함수를 동기 throws 함수로 단순화

#### ViewModel 현대화
- `@MainActor` 어노테이션 추가로 메인 스레드 안전성 보장
- `CurrentWeatherViewModel.refresh()`를 async 함수로 변경
- `WeeklyWeatherViewModel`에서 Task 기반 비동기 처리 구현
- debounce는 Combine을 유지하되, 실제 네트워킹은 async/await 사용

#### View 업데이트
- `.onAppear(perform:)` → `.task` modifier로 변경
- async 함수 호출을 SwiftUI의 최신 방식으로 처리

### 3. 테스트 파일 작성
#### Unit Tests (CombinedWeatherAppTests/)
- `WeatherFetcherTests.swift`: 네트워킹 레이어 테스트
  - Mock URLProtocol을 사용한 네트워크 요청 모킹
  - 성공/실패 시나리오 테스트
  - 에러 핸들링 테스트

- `ViewModelTests.swift`: ViewModel 로직 테스트
  - Mock WeatherFetcher를 사용한 ViewModel 테스트
  - async/await 기반 테스트
  - @MainActor 고려한 테스트 작성

- `UtilityTests.swift`: 유틸리티 함수 테스트
  - Array extension 테스트
  - Parsing 함수 테스트
  - Formatters 테스트

#### UI Tests (CombinedWeatherAppUITests/)
- `WeatherAppUITests.swift`: 메인 화면 E2E 테스트
  - 검색 기능 테스트
  - 네비게이션 테스트
  - 접근성 테스트
  - 에러 핸들링 테스트

- `WeatherDetailUITests.swift`: 상세 화면 E2E 테스트
  - 날씨 상세 정보 표시 테스트
  - 로딩 상태 테스트
  - 네비게이션 테스트

## Xcode에서 테스트 타겟 추가하기

### 방법 1: Xcode GUI 사용 (권장)

#### Unit Test 타겟 추가
1. Xcode에서 프로젝트를 엽니다
2. Project Navigator에서 프로젝트 파일을 선택합니다
3. 하단의 "+" 버튼을 클릭하여 "Add Target"을 선택합니다
4. "iOS" > "Unit Testing Bundle"을 선택합니다
5. 다음 정보를 입력합니다:
   - Product Name: `CombinedWeatherAppTests`
   - Team: 사용자의 개발팀 선택
   - Organization Identifier: 기존과 동일하게 설정
   - Target to be Tested: `CombinedWeatherApp` 선택
6. "Finish"를 클릭합니다
7. 생성된 기본 테스트 파일을 삭제하고, 준비된 테스트 파일들을 추가합니다:
   - `WeatherFetcherTests.swift`
   - `ViewModelTests.swift`
   - `UtilityTests.swift`

#### UI Test 타겟 추가
1. 동일한 방법으로 "+" 버튼을 클릭하여 "Add Target"을 선택합니다
2. "iOS" > "UI Testing Bundle"을 선택합니다
3. 다음 정보를 입력합니다:
   - Product Name: `CombinedWeatherAppUITests`
   - Team: 사용자의 개발팀 선택
   - Organization Identifier: 기존과 동일하게 설정
   - Target to be Tested: `CombinedWeatherApp` 선택
4. "Finish"를 클릭합니다
5. 생성된 기본 테스트 파일을 삭제하고, 준비된 테스트 파일들을 추가합니다:
   - `WeatherAppUITests.swift`
   - `WeatherDetailUITests.swift`

#### 테스트 파일 추가하기
1. 각 테스트 타겟을 선택합니다
2. "Build Phases" 탭으로 이동합니다
3. "Compile Sources" 섹션을 확장합니다
4. "+" 버튼을 클릭하여 해당 디렉토리의 테스트 파일들을 추가합니다

#### 메인 앱 타겟 연결
1. Unit Test 타겟의 "Build Phases" > "Dependencies"에서 메인 앱 추가
2. Unit Test 타겟의 "Build Settings"에서:
   - "Test Host" 설정 확인
   - "Bundle Loader" 설정 확인

### 방법 2: 커맨드 라인 사용

Xcode 프로젝트 파일을 직접 수정하는 것은 복잡하므로, Xcode GUI 사용을 권장합니다.
하지만 `xcodegen`이나 다른 도구를 사용할 수도 있습니다.

## 테스트 실행하기

### Xcode에서 실행
1. `Cmd + U`: 모든 테스트 실행
2. `Cmd + Ctrl + U`: 현재 테스트 실행
3. Test Navigator (`Cmd + 6`)에서 개별 테스트 선택 가능

### 커맨드 라인에서 실행
```bash
# 모든 테스트 실행
xcodebuild test \
  -project CombinedWeatherApp.xcodeproj \
  -scheme CombinedWeatherApp \
  -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0'

# Unit Test만 실행
xcodebuild test \
  -project CombinedWeatherApp.xcodeproj \
  -scheme CombinedWeatherApp \
  -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0' \
  -only-testing:CombinedWeatherAppTests

# UI Test만 실행
xcodebuild test \
  -project CombinedWeatherApp.xcodeproj \
  -scheme CombinedWeatherApp \
  -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0' \
  -only-testing:CombinedWeatherAppUITests
```

## TDD (Test-Driven Development) 가이드

### TDD 사이클
1. **Red**: 실패하는 테스트 작성
2. **Green**: 테스트를 통과하는 최소한의 코드 작성
3. **Refactor**: 코드 개선

### 예시: 새로운 기능 추가하기
```swift
// 1. Red - 테스트 먼저 작성
func testTemperatureConversion_CelsiusToFahrenheit() {
    // Given
    let celsius = 20.0

    // When
    let fahrenheit = TemperatureConverter.toFahrenheit(celsius)

    // Then
    XCTAssertEqual(fahrenheit, 68.0, accuracy: 0.1)
}

// 2. Green - 구현
struct TemperatureConverter {
    static func toFahrenheit(_ celsius: Double) -> Double {
        return celsius * 9/5 + 32
    }
}

// 3. Refactor - 개선
```

## 테스트 모범 사례

### 1. Given-When-Then 패턴 사용
```swift
func testExample() {
    // Given - 테스트 전제 조건 설정
    let input = "test"

    // When - 테스트할 동작 수행
    let result = processInput(input)

    // Then - 결과 검증
    XCTAssertEqual(result, "expected")
}
```

### 2. Mock 객체 사용
```swift
class MockWeatherFetcher: WeatherFetchable {
    var shouldFail = false

    func weeklyWeatherForecast(forCity city: String) async throws -> WeeklyForecastResponse {
        if shouldFail {
            throw WeatherError.network(description: "Mock error")
        }
        return mockResponse
    }
}
```

### 3. async/await 테스트
```swift
func testAsyncFunction() async throws {
    // async 함수를 테스트할 때는 test 함수도 async로 선언
    let result = try await someAsyncFunction()
    XCTAssertNotNil(result)
}
```

### 4. @MainActor 테스트
```swift
@MainActor
func testMainActorViewModel() async {
    // ViewModel이 @MainActor로 선언된 경우
    let viewModel = MyViewModel()
    await viewModel.fetchData()
    XCTAssertNotNil(viewModel.data)
}
```

## CI/CD 통합

### GitHub Actions 예시
```yaml
name: iOS Tests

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
            -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.0' \
            -enableCodeCoverage YES
      - name: Upload coverage
        uses: codecov/codecov-action@v3
```

## 문제 해결

### 일반적인 문제

#### 1. "No such module" 에러
- 테스트 타겟의 "Build Phases" > "Dependencies"에서 메인 앱이 추가되었는지 확인
- `@testable import CombinedWeatherApp`가 올바르게 작성되었는지 확인

#### 2. async/await 관련 에러
- 테스트 함수가 `async`로 선언되었는지 확인
- iOS 15.0 이상을 타겟으로 하는지 확인

#### 3. @MainActor 관련 경고
- ViewModel 테스트 클래스에 `@MainActor` 추가
- 또는 `MainActor.run { }` 블록 사용

## 추가 자료

- [Swift Testing 공식 문서](https://developer.apple.com/documentation/xctest)
- [TDD by Example](https://www.amazon.com/Test-Driven-Development-Kent-Beck/dp/0321146530)
- [Modern Swift Concurrency](https://developer.apple.com/documentation/swift/concurrency)

## 라이선스
이 프로젝트는 교육 목적으로 작성되었습니다.
