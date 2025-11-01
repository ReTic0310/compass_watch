import XCTest
import MapKit
import CoreLocation
import Combine
@testable import Compass_Watch_App

/// プロトコル定義のユニットテスト
/// TDD Red Phase: これらのテストは実装前なので失敗する
final class ProtocolDefinitionsTests: XCTestCase {

    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        cancellables = Set<AnyCancellable>()
    }

    override func tearDown() {
        cancellables = nil
    }

    // MARK: - LocationProvider Protocol Tests

    func testLocationProviderProtocolConformance() {
        // Given: LocationProviderに準拠したモック
        let mockProvider = MockLocationProvider()

        // When: プロトコルメソッドを呼び出し
        mockProvider.startLocationUpdates()

        // Then: 位置情報が更新される
        XCTAssertNotNil(mockProvider.currentLocation, "位置情報が設定されること")
        XCTAssertNotEqual(mockProvider.accuracyLevel, .unavailable, "精度レベルが設定されること")
    }

    func testLocationProviderPublisher() {
        // Given: LocationProvider
        let mockProvider = MockLocationProvider()
        var receivedLocation: CLLocation?

        let expectation = XCTestExpectation(description: "位置情報がPublishされる")

        // When: Publisherを購読
        mockProvider.locationPublisher
            .sink { location in
                receivedLocation = location
                expectation.fulfill()
            }
            .store(in: &cancellables)

        mockProvider.startLocationUpdates()

        // Then: 位置情報を受信
        wait(for: [expectation], timeout: 1.0)
        XCTAssertNotNil(receivedLocation, "Publisherから位置情報を受信すること")
    }

    func testLocationAccuracyLevels() {
        // When: 各精度レベルを定義
        let high = LocationAccuracy.high
        let medium = LocationAccuracy.medium
        let low = LocationAccuracy.low
        let unavailable = LocationAccuracy.unavailable

        // Then: すべてのケースが定義されている
        XCTAssertNotNil(high, "高精度レベルが定義されていること")
        XCTAssertNotNil(medium, "中精度レベルが定義されていること")
        XCTAssertNotNil(low, "低精度レベルが定義されていること")
        XCTAssertNotNil(unavailable, "利用不可レベルが定義されていること")
    }

    // MARK: - RouteServiceProtocol Tests

    func testRouteServiceProtocolConformance() async throws {
        // Given: RouteServiceProtocolに準拠したモック
        let mockService = MockRouteService()
        let source = CLLocationCoordinate2D(latitude: 35.6812, longitude: 139.7671)
        let destination = CLLocationCoordinate2D(latitude: 35.6895, longitude: 139.6917)

        // When: ルート計算を実行
        let routes = try await mockService.calculateRoutes(
            from: source,
            to: destination,
            transportType: .walking
        )

        // Then: ルートが返される
        XCTAssertFalse(routes.isEmpty, "少なくとも1つのルートが返されること")
        XCTAssertGreaterThan(routes.first!.distance, 0, "距離が正の値であること")
    }

    func testRouteServiceCurrentInstruction() {
        // Given: RouteServiceとルート
        let mockService = MockRouteService()
        let route = createMockRoute()
        let currentLocation = CLLocation(latitude: 35.6812, longitude: 139.7671)

        // When: 現在の指示を取得
        let instruction = mockService.getCurrentInstruction(
            route: route,
            currentLocation: currentLocation
        )

        // Then: NavigationInstructionが返される
        XCTAssertNotNil(instruction, "ナビゲーション指示が返されること")
        XCTAssertFalse(instruction!.text.isEmpty, "指示テキストが空でないこと")
        XCTAssertGreaterThanOrEqual(instruction!.distance, 0, "距離が非負であること")
    }

    // MARK: - FavoriteRepositoryProtocol Tests

    func testFavoriteRepositoryProtocolConformance() throws {
        // Given: FavoriteRepositoryProtocolに準拠したモック
        let mockRepository = MockFavoriteRepository()

        // When: お気に入りを保存
        let favorite = FavoriteLocation(
            name: "テスト地点",
            coordinate: CLLocationCoordinate2D(latitude: 35.6812, longitude: 139.7671)
        )
        try mockRepository.save(favorite)

        // Then: 保存されたデータを取得できる
        let allFavorites = try mockRepository.fetchAll()
        XCTAssertEqual(allFavorites.count, 1, "1件のお気に入りが保存されていること")
        XCTAssertEqual(allFavorites.first?.name, "テスト地点", "名前が正しく保存されていること")
    }

    func testFavoriteRepositoryDelete() throws {
        // Given: 保存済みのお気に入り
        let mockRepository = MockFavoriteRepository()
        let favorite = FavoriteLocation(
            name: "削除予定",
            coordinate: CLLocationCoordinate2D(latitude: 35.0, longitude: 139.0)
        )
        try mockRepository.save(favorite)

        // When: 削除
        try mockRepository.delete(favorite)

        // Then: 削除されている
        let remaining = try mockRepository.fetchAll()
        XCTAssertEqual(remaining.count, 0, "お気に入りが削除されていること")
    }

    func testFavoriteRepositoryUpdate() throws {
        // Given: 保存済みのお気に入り
        let mockRepository = MockFavoriteRepository()
        let favorite = FavoriteLocation(
            name: "元の名前",
            coordinate: CLLocationCoordinate2D(latitude: 35.0, longitude: 139.0)
        )
        try mockRepository.save(favorite)

        // When: 名前を更新
        favorite.name = "更新後の名前"
        try mockRepository.update(favorite)

        // Then: 更新が反映されている
        let updated = try mockRepository.fetchAll().first
        XCTAssertEqual(updated?.name, "更新後の名前", "名前が更新されていること")
    }

    // MARK: - MusicControlProtocol Tests

    func testMusicControlProtocolConformance() {
        // Given: MusicControlProtocolに準拠したモック
        let mockMusicControl = MockMusicControl()

        // When: 再生・一時停止
        mockMusicControl.play()
        XCTAssertTrue(mockMusicControl.isPlaying, "再生状態になること")

        mockMusicControl.pause()
        XCTAssertFalse(mockMusicControl.isPlaying, "一時停止状態になること")
    }

    func testMusicControlSkipOperations() {
        // Given: MusicControl
        let mockMusicControl = MockMusicControl()
        mockMusicControl.nowPlayingTitle = "Current Song"

        // When: 次の曲へスキップ
        mockMusicControl.skipToNext()

        // Then: スキップ操作が実行される（モックで確認）
        XCTAssertEqual(mockMusicControl.skipToNextCallCount, 1, "skipToNextが1回呼ばれること")

        // When: 前の曲へスキップ
        mockMusicControl.skipToPrevious()

        // Then: スキップ操作が実行される
        XCTAssertEqual(mockMusicControl.skipToPreviousCallCount, 1, "skipToPreviousが1回呼ばれること")
    }

    func testMusicControlAudioDucking() {
        // Given: MusicControl
        let mockMusicControl = MockMusicControl()

        // When: ナビゲーション指示のための音量調整
        mockMusicControl.duckAudioForNavigationInstruction(duration: 3.0)

        // Then: 音量調整が実行される
        XCTAssertEqual(mockMusicControl.duckAudioCallCount, 1, "音量調整が1回呼ばれること")
    }

    func testMusicControlNowPlayingInfo() {
        // Given: MusicControl
        let mockMusicControl = MockMusicControl()

        // When: 現在再生中の曲情報を設定
        mockMusicControl.nowPlayingTitle = "Test Song"

        // Then: 曲情報が取得できる
        XCTAssertEqual(mockMusicControl.nowPlayingTitle, "Test Song", "曲名が取得できること")
    }

    // MARK: - Helper Methods

    private func createMockRoute() -> Route {
        let step1 = MKRoute.Step()
        let step2 = MKRoute.Step()

        return Route(
            steps: [step1, step2],
            distance: 1000.0,
            expectedTravelTime: 720.0,
            polyline: MKPolyline()
        )
    }
}

// MARK: - Mock Implementations

/// LocationProviderのモック実装（テスト用）
class MockLocationProvider: LocationProvider {
    var currentLocation: CLLocation? = CLLocation(latitude: 35.6812, longitude: 139.7671)
    var accuracyLevel: LocationAccuracy = .high

    private let locationSubject = PassthroughSubject<CLLocation, Never>()
    var locationPublisher: AnyPublisher<CLLocation, Never> {
        locationSubject.eraseToAnyPublisher()
    }

    func startLocationUpdates() {
        // モック実装: 即座に位置情報を発行
        if let location = currentLocation {
            locationSubject.send(location)
        }
    }

    func stopLocationUpdates() {
        // モック実装: 何もしない
    }
}

/// RouteServiceProtocolのモック実装（テスト用）
class MockRouteService: RouteServiceProtocol {
    func calculateRoutes(
        from source: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D,
        transportType: TransportType
    ) async throws -> [Route] {
        // モック実装: ダミールートを返す
        let route = Route(
            steps: [],
            distance: 5000.0,
            expectedTravelTime: 600.0,
            polyline: MKPolyline()
        )
        return [route]
    }

    func getCurrentInstruction(
        route: Route,
        currentLocation: CLLocation
    ) -> NavigationInstruction? {
        // モック実装: ダミー指示を返す
        return NavigationInstruction(
            text: "100m先を右折",
            distance: 100.0,
            maneuverType: .turnRight
        )
    }
}

/// FavoriteRepositoryProtocolのモック実装（テスト用）
class MockFavoriteRepository: FavoriteRepositoryProtocol {
    private var storage: [FavoriteLocation] = []

    func fetchAll() throws -> [FavoriteLocation] {
        return storage
    }

    func save(_ favorite: FavoriteLocation) throws {
        storage.append(favorite)
    }

    func delete(_ favorite: FavoriteLocation) throws {
        storage.removeAll { $0.id == favorite.id }
    }

    func update(_ favorite: FavoriteLocation) throws {
        // モック実装: インメモリなので自動反映
    }
}

/// MusicControlProtocolのモック実装（テスト用）
class MockMusicControl: MusicControlProtocol {
    var nowPlayingTitle: String?
    var isPlaying: Bool = false

    var skipToNextCallCount = 0
    var skipToPreviousCallCount = 0
    var duckAudioCallCount = 0

    func play() {
        isPlaying = true
    }

    func pause() {
        isPlaying = false
    }

    func skipToNext() {
        skipToNextCallCount += 1
    }

    func skipToPrevious() {
        skipToPreviousCallCount += 1
    }

    func duckAudioForNavigationInstruction(duration: TimeInterval) {
        duckAudioCallCount += 1
    }
}
