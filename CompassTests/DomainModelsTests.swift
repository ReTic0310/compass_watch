import XCTest
import MapKit
import CoreLocation
@testable import Compass_Watch_App

/// ドメインモデルと値オブジェクトのユニットテスト
/// TDD Red Phase: これらのテストは実装前なので失敗する
final class DomainModelsTests: XCTestCase {

    // MARK: - TransportType Tests

    func testTransportTypeRawValues() {
        // Given & When: TransportType の各ケース
        let walking = TransportType.walking
        let cycling = TransportType.cycling
        let driving = TransportType.driving

        // Then: 日本語の表示名を持つ
        XCTAssertEqual(walking.rawValue, "徒歩", "徒歩の表示名が正しいこと")
        XCTAssertEqual(cycling.rawValue, "自転車", "自転車の表示名が正しいこと")
        XCTAssertEqual(driving.rawValue, "車", "車の表示名が正しいこと")
    }

    func testTransportTypeAllCases() {
        // When: 全ケースを取得
        let allCases = TransportType.allCases

        // Then: 3つの移動方式が存在
        XCTAssertEqual(allCases.count, 3, "3つの移動方式があること")
        XCTAssertTrue(allCases.contains(.walking), "徒歩が含まれること")
        XCTAssertTrue(allCases.contains(.cycling), "自転車が含まれること")
        XCTAssertTrue(allCases.contains(.driving), "車が含まれること")
    }

    func testTransportTypeToMKDirectionsTransportType() {
        // Given: TransportType
        let walking = TransportType.walking
        let cycling = TransportType.cycling
        let driving = TransportType.driving

        // When: MapKit の型に変換
        let walkingMK = walking.mkDirectionsTransportType
        let cyclingMK = cycling.mkDirectionsTransportType
        let drivingMK = driving.mkDirectionsTransportType

        // Then: 正しくマッピングされている
        XCTAssertEqual(walkingMK, .walking, "徒歩はMKDirectionsTransportType.walkingに変換")
        XCTAssertEqual(cyclingMK, .walking, "自転車は徒歩として扱う（MapKit制約）")
        XCTAssertEqual(drivingMK, .automobile, "車はMKDirectionsTransportType.automobileに変換")
    }

    // MARK: - ManeuverType Tests

    func testManeuverTypeAllCases() {
        // When: 全ケースを取得
        let allCases = ManeuverType.allCases

        // Then: 基本的な操作タイプが存在
        XCTAssertTrue(allCases.contains(.straightAhead), "直進が含まれること")
        XCTAssertTrue(allCases.contains(.turnLeft), "左折が含まれること")
        XCTAssertTrue(allCases.contains(.turnRight), "右折が含まれること")
        XCTAssertTrue(allCases.contains(.arrive), "到着が含まれること")
    }

    // MARK: - NavigationInstruction Tests

    func testNavigationInstructionInitialization() {
        // Given: ナビゲーション指示のパラメータ
        let text = "まもなく右折"
        let distance: CLLocationDistance = 100.0
        let maneuverType = ManeuverType.turnRight

        // When: NavigationInstructionを作成
        let instruction = NavigationInstruction(
            text: text,
            distance: distance,
            maneuverType: maneuverType
        )

        // Then: プロパティが正しく設定されている
        XCTAssertEqual(instruction.text, text, "指示テキストが正しいこと")
        XCTAssertEqual(instruction.distance, distance, accuracy: 0.01, "距離が正しいこと")
        XCTAssertEqual(instruction.maneuverType, maneuverType, "操作タイプが正しいこと")
    }

    func testNavigationInstructionEquality() {
        // Given: 同じ内容の2つの指示
        let instruction1 = NavigationInstruction(text: "左折", distance: 50, maneuverType: .turnLeft)
        let instruction2 = NavigationInstruction(text: "左折", distance: 50, maneuverType: .turnLeft)

        // Then: 値が同じなら等しい
        XCTAssertEqual(instruction1, instruction2, "同じ値の指示は等しいこと")
    }

    func testNavigationInstructionInequality() {
        // Given: 異なる内容の指示
        let instruction1 = NavigationInstruction(text: "直進", distance: 100, maneuverType: .straightAhead)
        let instruction2 = NavigationInstruction(text: "右折", distance: 50, maneuverType: .turnRight)

        // Then: 値が異なれば等しくない
        XCTAssertNotEqual(instruction1, instruction2, "異なる値の指示は等しくないこと")
    }

    // MARK: - Route Tests

    func testRouteInitialization() {
        // Given: ルートのパラメータ
        let steps: [MKRoute.Step] = []
        let distance: CLLocationDistance = 5000.0
        let expectedTravelTime: TimeInterval = 600.0 // 10分
        let polyline = MKPolyline()

        // When: Routeを作成
        let route = Route(
            steps: steps,
            distance: distance,
            expectedTravelTime: expectedTravelTime,
            polyline: polyline
        )

        // Then: プロパティが正しく設定されている
        XCTAssertNotNil(route.id, "UUIDが自動生成されていること")
        XCTAssertEqual(route.distance, distance, accuracy: 0.01, "距離が正しいこと")
        XCTAssertEqual(route.expectedTravelTime, expectedTravelTime, accuracy: 0.01, "所要時間が正しいこと")
        XCTAssertEqual(route.steps.count, 0, "ステップ数が正しいこと")
    }

    func testRouteUniqueID() {
        // Given: 同じパラメータで2つのルートを作成
        let polyline = MKPolyline()
        let route1 = Route(steps: [], distance: 1000, expectedTravelTime: 120, polyline: polyline)
        let route2 = Route(steps: [], distance: 1000, expectedTravelTime: 120, polyline: polyline)

        // Then: IDは異なる
        XCTAssertNotEqual(route1.id, route2.id, "各ルートは一意のIDを持つこと")
    }

    func testRouteWithMultipleSteps() {
        // Given: 複数のステップを持つルート
        let step1 = MKRoute.Step()
        let step2 = MKRoute.Step()
        let step3 = MKRoute.Step()
        let steps = [step1, step2, step3]

        // When: ルートを作成
        let route = Route(
            steps: steps,
            distance: 3000,
            expectedTravelTime: 360,
            polyline: MKPolyline()
        )

        // Then: ステップが保持されている
        XCTAssertEqual(route.steps.count, 3, "3つのステップが保持されていること")
    }

    // MARK: - Distance and Time Formatting Tests

    func testDistanceFormattingShort() {
        // Given: 短距離のルート
        let route = Route(steps: [], distance: 500, expectedTravelTime: 60, polyline: MKPolyline())

        // When: 距離をフォーマット
        let formatted = formatDistance(route.distance)

        // Then: メートル単位で表示
        XCTAssertTrue(formatted.contains("500"), "距離が含まれること")
        XCTAssertTrue(formatted.contains("m") || formatted.contains("メートル"), "メートル単位であること")
    }

    func testDistanceFormattingLong() {
        // Given: 長距離のルート
        let route = Route(steps: [], distance: 5000, expectedTravelTime: 600, polyline: MKPolyline())

        // When: 距離をフォーマット
        let formatted = formatDistance(route.distance)

        // Then: キロメートル単位で表示
        XCTAssertTrue(formatted.contains("5") || formatted.contains("5.0"), "距離が含まれること")
        XCTAssertTrue(formatted.contains("km") || formatted.contains("キロ"), "キロメートル単位であること")
    }

    func testTimeFormatting() {
        // Given: 所要時間
        let travelTime: TimeInterval = 3665 // 1時間1分5秒

        // When: 時間をフォーマット
        let formatted = formatTravelTime(travelTime)

        // Then: 人間が読める形式
        XCTAssertTrue(formatted.contains("1") && (formatted.contains("時間") || formatted.contains("h")), "時間が含まれること")
        XCTAssertTrue(formatted.contains("1") && (formatted.contains("分") || formatted.contains("m")), "分が含まれること")
    }

    // MARK: - Helper Functions (実装で使用)

    private func formatDistance(_ meters: CLLocationDistance) -> String {
        if meters < 1000 {
            return String(format: "%.0f m", meters)
        } else {
            return String(format: "%.1f km", meters / 1000)
        }
    }

    private func formatTravelTime(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60

        if hours > 0 {
            return "\(hours)時間\(minutes)分"
        } else {
            return "\(minutes)分"
        }
    }
}
