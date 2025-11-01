import Foundation

/// お気に入り地点のデータアクセスプロトコル
///
/// SwiftDataによる永続化を抽象化し、CRUD操作を提供します。
///
/// - Requirements: 3.1, 3.2, 3.3, 3.4, 3.5
protocol FavoriteRepositoryProtocol {
    /// すべてのお気に入り地点を取得
    ///
    /// - Returns: お気に入り地点の配列（作成日時の降順）
    /// - Throws: データベースエラー
    func fetchAll() throws -> [FavoriteLocation]

    /// お気に入り地点を保存
    ///
    /// - Parameter favorite: 保存するお気に入り地点
    /// - Throws: 保存エラー（重複、バリデーションエラーなど）
    func save(_ favorite: FavoriteLocation) throws

    /// お気に入り地点を削除
    ///
    /// - Parameter favorite: 削除するお気に入り地点
    /// - Throws: 削除エラー
    func delete(_ favorite: FavoriteLocation) throws

    /// お気に入り地点を更新
    ///
    /// - Parameter favorite: 更新するお気に入り地点
    /// - Throws: 更新エラー
    func update(_ favorite: FavoriteLocation) throws
}
