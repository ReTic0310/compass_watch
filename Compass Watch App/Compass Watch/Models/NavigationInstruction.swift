import Foundation
import CoreLocation

/// ナビゲーション指示の値オブジェクト
///
/// ユーザーに表示する指示テキスト、距離、操作タイプを保持します。
///
/// - Requirements: 1.4, 1.5
struct NavigationInstruction: Equatable {
    /// 指示テキスト（例: "まもなく右折"）
    let text: String

    /// 次の操作までの距離（メートル）
    let distance: CLLocationDistance

    /// 操作のタイプ
    let maneuverType: ManeuverType

    /// イニシャライザ
    /// - Parameters:
    ///   - text: 指示テキスト
    ///   - distance: 次の操作までの距離
    ///   - maneuverType: 操作タイプ
    init(text: String, distance: CLLocationDistance, maneuverType: ManeuverType) {
        self.text = text
        self.distance = distance
        self.maneuverType = maneuverType
    }
}
