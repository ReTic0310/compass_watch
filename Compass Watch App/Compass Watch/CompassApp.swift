import SwiftUI
import SwiftData

/// Compass Watch Appのメインエントリーポイント
@main
struct CompassApp: App {

    // MARK: - SwiftData Container

    /// SwiftDataのモデルコンテナ
    /// FavoriteLocationモデルを管理
    var modelContainer: ModelContainer = {
        let schema = Schema([
            FavoriteLocation.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false // 永続化を有効化
        )

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("ModelContainerの初期化に失敗しました: \(error)")
        }
    }()

    // MARK: - Body

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
