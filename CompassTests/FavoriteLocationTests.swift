import XCTest
import SwiftData
import CoreLocation
@testable import Compass_Watch_App

/// FavoriteLocationモデルのユニットテスト
/// TDD Red Phase: これらのテストは実装前なので失敗する
final class FavoriteLocationTests: XCTestCase {

    var modelContext: ModelContext!
    var modelContainer: ModelContainer!

    override func setUp() async throws {
        // テスト用のインメモリModelContainerを作成
        let schema = Schema([FavoriteLocation.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        modelContext = ModelContext(modelContainer)
    }

    override func tearDown() async throws {
        modelContext = nil
        modelContainer = nil
    }

    // MARK: - 初期化テスト

    func testFavoriteLocationInitialization() throws {
        // Given: 名前と座標
        let name = "自宅"
        let coordinate = CLLocationCoordinate2D(latitude: 35.6812, longitude: 139.7671)

        // When: FavoriteLocationを作成
        let favorite = FavoriteLocation(name: name, coordinate: coordinate)

        // Then: プロパティが正しく設定されている
        XCTAssertEqual(favorite.name, name, "名前が正しく設定されていること")
        XCTAssertEqual(favorite.latitude, coordinate.latitude, accuracy: 0.0001, "緯度が正しく設定されていること")
        XCTAssertEqual(favorite.longitude, coordinate.longitude, accuracy: 0.0001, "経度が正しく設定されていること")
        XCTAssertNotNil(favorite.id, "UUIDが自動生成されていること")
        XCTAssertNotNil(favorite.createdAt, "作成日時が自動設定されていること")
    }

    func testFavoriteLocationUniqueID() throws {
        // Given: 同じ名前と座標
        let name = "東京駅"
        let coordinate = CLLocationCoordinate2D(latitude: 35.6812, longitude: 139.7671)

        // When: 2つのFavoriteLocationを作成
        let favorite1 = FavoriteLocation(name: name, coordinate: coordinate)
        let favorite2 = FavoriteLocation(name: name, coordinate: coordinate)

        // Then: IDは異なる
        XCTAssertNotEqual(favorite1.id, favorite2.id, "各インスタンスは一意のIDを持つこと")
    }

    // MARK: - 座標変換テスト

    func testCoordinateComputedProperty() throws {
        // Given: お気に入り地点
        let latitude = 35.6812
        let longitude = 139.7671
        let favorite = FavoriteLocation(
            name: "渋谷",
            coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        )

        // When: coordinateプロパティにアクセス
        let coordinate = favorite.coordinate

        // Then: CLLocationCoordinate2Dに変換されている
        XCTAssertEqual(coordinate.latitude, latitude, accuracy: 0.0001, "緯度が正しく変換されていること")
        XCTAssertEqual(coordinate.longitude, longitude, accuracy: 0.0001, "経度が正しく変換されていること")
    }

    // MARK: - SwiftData永続化テスト

    func testSaveFavoriteLocation() throws {
        // Given: 新しいお気に入り
        let favorite = FavoriteLocation(
            name: "職場",
            coordinate: CLLocationCoordinate2D(latitude: 35.6762, longitude: 139.6503)
        )

        // When: ModelContextに挿入して保存
        modelContext.insert(favorite)
        try modelContext.save()

        // Then: データが永続化されている
        let fetchDescriptor = FetchDescriptor<FavoriteLocation>()
        let savedFavorites = try modelContext.fetch(fetchDescriptor)

        XCTAssertEqual(savedFavorites.count, 1, "1件のお気に入りが保存されていること")
        XCTAssertEqual(savedFavorites.first?.name, "職場", "名前が正しく保存されていること")
    }

    func testFetchAllFavorites() throws {
        // Given: 複数のお気に入り
        let favorite1 = FavoriteLocation(name: "場所1", coordinate: CLLocationCoordinate2D(latitude: 35.0, longitude: 139.0))
        let favorite2 = FavoriteLocation(name: "場所2", coordinate: CLLocationCoordinate2D(latitude: 36.0, longitude: 140.0))
        let favorite3 = FavoriteLocation(name: "場所3", coordinate: CLLocationCoordinate2D(latitude: 37.0, longitude: 141.0))

        // When: 全て保存
        modelContext.insert(favorite1)
        modelContext.insert(favorite2)
        modelContext.insert(favorite3)
        try modelContext.save()

        // Then: 全て取得できる
        let fetchDescriptor = FetchDescriptor<FavoriteLocation>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        let allFavorites = try modelContext.fetch(fetchDescriptor)

        XCTAssertEqual(allFavorites.count, 3, "3件のお気に入りが取得できること")
    }

    func testDeleteFavoriteLocation() throws {
        // Given: 保存済みのお気に入り
        let favorite = FavoriteLocation(
            name: "削除予定",
            coordinate: CLLocationCoordinate2D(latitude: 35.0, longitude: 139.0)
        )
        modelContext.insert(favorite)
        try modelContext.save()

        // When: 削除
        modelContext.delete(favorite)
        try modelContext.save()

        // Then: データが削除されている
        let fetchDescriptor = FetchDescriptor<FavoriteLocation>()
        let remainingFavorites = try modelContext.fetch(fetchDescriptor)

        XCTAssertEqual(remainingFavorites.count, 0, "お気に入りが削除されていること")
    }

    // MARK: - バリデーションテスト

    func testFavoriteLocationWithEmptyName() throws {
        // Given: 空の名前
        let emptyName = ""

        // When: FavoriteLocationを作成
        let favorite = FavoriteLocation(
            name: emptyName,
            coordinate: CLLocationCoordinate2D(latitude: 35.0, longitude: 139.0)
        )

        // Then: 空の名前でも作成可能（バリデーションはViewModel層で実施）
        XCTAssertEqual(favorite.name, emptyName, "モデルは空の名前を許容すること")
    }

    func testFavoriteLocationWithLongName() throws {
        // Given: 50文字の名前
        let longName = String(repeating: "あ", count: 50)

        // When: FavoriteLocationを作成
        let favorite = FavoriteLocation(
            name: longName,
            coordinate: CLLocationCoordinate2D(latitude: 35.0, longitude: 139.0)
        )

        // Then: 50文字の名前が設定されている
        XCTAssertEqual(favorite.name.count, 50, "50文字の名前を保持できること")
    }

    // MARK: - ソート順テスト

    func testFavoritesSortedByCreatedDate() throws {
        // Given: 異なる時刻に作成されたお気に入り
        let favorite1 = FavoriteLocation(name: "古い", coordinate: CLLocationCoordinate2D(latitude: 35.0, longitude: 139.0))
        modelContext.insert(favorite1)
        try modelContext.save()

        // 少し待機（作成日時を分けるため）
        Thread.sleep(forTimeInterval: 0.01)

        let favorite2 = FavoriteLocation(name: "新しい", coordinate: CLLocationCoordinate2D(latitude: 36.0, longitude: 140.0))
        modelContext.insert(favorite2)
        try modelContext.save()

        // When: 作成日時の降順でソート
        let fetchDescriptor = FetchDescriptor<FavoriteLocation>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        let sortedFavorites = try modelContext.fetch(fetchDescriptor)

        // Then: 新しいものが先頭
        XCTAssertEqual(sortedFavorites.first?.name, "新しい", "新しいお気に入りが先頭にあること")
        XCTAssertEqual(sortedFavorites.last?.name, "古い", "古いお気に入りが最後にあること")
    }
}
