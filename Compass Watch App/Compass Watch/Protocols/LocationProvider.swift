import Foundation
import CoreLocation
import Combine

/// 位置情報提供者のプロトコル
///
/// GPS位置情報の取得と精度管理を抽象化します。
/// HybridLocationServiceなど、複数の実装が可能です。
///
/// - Requirements: 6.1, 6.2, 6.4, 6.5
protocol LocationProvider {
    /// 現在の位置情報
    var currentLocation: CLLocation? { get }

    /// GPS精度レベル
    var accuracyLevel: LocationAccuracy { get }

    /// 位置情報の更新を購読するPublisher
    var locationPublisher: AnyPublisher<CLLocation, Never> { get }

    /// 位置情報の更新を開始
    func startLocationUpdates()

    /// 位置情報の更新を停止
    func stopLocationUpdates()
}

/// GPS位置情報の精度レベル
///
/// 位置情報ソース（iPhone GPS / Watch GPS）と信号強度に基づいて精度を分類します。
///
/// - Requirements: 6.4, 6.5
enum LocationAccuracy {
    /// 高精度（iPhone GPS）
    case high

    /// 中精度（Watch GPS - 良好な信号）
    case medium

    /// 低精度（Watch GPS - 弱い信号）
    case low

    /// 位置情報利用不可
    case unavailable
}
