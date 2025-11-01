import SwiftUI

/// メインビュー（プレースホルダー）
///
/// このビューはタスク8.2で本格実装されます。
/// 現在はプロジェクトのビルドを通すための最小限の実装です。
struct ContentView: View {
    var body: some View {
        VStack {
            Text("Compass")
                .font(.title)
            Text("Navigation App")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    ContentView()
}
