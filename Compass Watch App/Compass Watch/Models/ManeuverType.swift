import Foundation

/// ナビゲーション操作のタイプ
///
/// ユーザーが実行すべき操作（直進、左折、右折、到着）を表します。
///
/// - Requirements: 1.4, 1.5
enum ManeuverType: String, CaseIterable {

    /// 直進
    case straightAhead = "直進"

    /// 左折
    case turnLeft = "左折"

    /// 右折
    case turnRight = "右折"

    /// 目的地に到着
    case arrive = "到着"
}
