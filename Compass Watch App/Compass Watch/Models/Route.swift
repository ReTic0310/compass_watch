import Foundation
import MapKit
import CoreLocation

/// ルートドメインモデル
///
/// MapKitから取得したルート情報をアプリケーション層で扱いやすい形で保持します。
///
/// - Requirements: 2.1, 2.2, 2.3
struct Route: Identifiable {
    /// 一意の識別子
    let id: UUID

    /// ルートのステップ（MapKitから取得）
    let steps: [MKRoute.Step]

    /// ルートの総距離（メートル）
    let distance: CLLocationDistance

    /// 予想所要時間（秒）
    let expectedTravelTime: TimeInterval

    /// ルートのポリライン（地図表示用）
    let polyline: MKPolyline

    /// イニシャライザ
    /// - Parameters:
    ///   - steps: ルートのステップ
    ///   - distance: 総距離
    ///   - expectedTravelTime: 予想所要時間
    ///   - polyline: ポリライン
    init(steps: [MKRoute.Step], distance: CLLocationDistance,
         expectedTravelTime: TimeInterval, polyline: MKPolyline) {
        self.id = UUID()
        self.steps = steps
        self.distance = distance
        self.expectedTravelTime = expectedTravelTime
        self.polyline = polyline
    }
}
