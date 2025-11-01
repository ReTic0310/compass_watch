import Foundation
import SwiftData
import CoreLocation

/// お気に入り地点を表すSwiftDataモデル
///
/// このモデルは、ユーザーが頻繁に訪れる場所を保存し、
/// 素早くナビゲーションを開始できるようにします。
///
/// - Requirements: 3.1, 3.2
@Model
final class FavoriteLocation {

    // MARK: - Properties

    /// 一意の識別子
    @Attribute(.unique) var id: UUID

    /// お気に入り地点の名前（例: "自宅", "職場"）
    var name: String

    /// 緯度（-90.0 〜 +90.0）
    var latitude: Double

    /// 経度（-180.0 〜 +180.0）
    var longitude: Double

    /// 作成日時（ソート用）
    var createdAt: Date

    // MARK: - Computed Properties

    /// CLLocationCoordinate2Dとして座標を取得
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    // MARK: - Initialization

    /// 新しいお気に入り地点を作成
    ///
    /// - Parameters:
    ///   - name: 地点の名前
    ///   - coordinate: 地点の座標
    init(name: String, coordinate: CLLocationCoordinate2D) {
        self.id = UUID()
        self.name = name
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.createdAt = Date()
    }
}

// MARK: - Identifiable Conformance

extension FavoriteLocation: Identifiable {
    // SwiftDataの@Model macro が自動的にIdentifiableに適合
    // idプロパティが既に定義されているため、追加実装不要
}
