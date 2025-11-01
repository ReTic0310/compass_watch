import Foundation
import MapKit
import CoreLocation

/// ルート計算サービスのプロトコル
///
/// MapKitを使用したルート検索、複数ルート提案、ナビゲーション指示の生成を抽象化します。
///
/// - Requirements: 2.1, 2.2, 2.3, 2.4, 2.5
protocol RouteServiceProtocol {
    /// 出発地から目的地までのルートを計算
    ///
    /// - Parameters:
    ///   - source: 出発地の座標
    ///   - destination: 目的地の座標
    ///   - transportType: 移動方式（徒歩、自転車、車）
    /// - Returns: 計算されたルートの配列（複数ルート提案）
    /// - Throws: ルート計算エラー（ネットワークエラー、経路なしなど）
    func calculateRoutes(
        from source: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D,
        transportType: TransportType
    ) async throws -> [Route]

    /// 現在位置に基づいて次のナビゲーション指示を取得
    ///
    /// - Parameters:
    ///   - route: ナビゲーション中のルート
    ///   - currentLocation: 現在位置
    /// - Returns: 次の操作の指示（距離50m以内で有効）
    func getCurrentInstruction(
        route: Route,
        currentLocation: CLLocation
    ) -> NavigationInstruction?
}
