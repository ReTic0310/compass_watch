import Foundation
import MapKit

/// 移動方式を表す列挙型
///
/// ユーザーが選択可能な移動手段（徒歩、自転車、車）を定義します。
/// MapKitのMKDirectionsTransportTypeへの変換もサポートします。
///
/// - Requirements: 2.4, 2.5
enum TransportType: String, CaseIterable {

    /// 徒歩
    case walking = "徒歩"

    /// 自転車
    case cycling = "自転車"

    /// 車
    case driving = "車"

    // MARK: - MapKit Integration

    /// MapKit の MKDirectionsTransportType に変換
    ///
    /// MapKitは自転車モードをサポートしていないため、
    /// 自転車は徒歩として扱います。
    var mkDirectionsTransportType: MKDirectionsTransportType {
        switch self {
        case .walking:
            return .walking
        case .cycling:
            // MapKitは自転車非対応のため、徒歩で代用
            return .walking
        case .driving:
            return .automobile
        }
    }
}
