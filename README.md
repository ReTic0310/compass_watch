# Compass - Apple Watch Navigation App

Apple Watch専用のナビゲーションアプリ。視覚的に分かりやすい矢印デザインで方向を示し、iPhone連携とWatch単独動作の両方をサポートします。

## プロジェクト概要

- **プラットフォーム**: watchOS 10.0+
- **言語**: Swift 5.9+
- **UI**: SwiftUI
- **アーキテクチャ**: MVVM
- **データ永続化**: SwiftData
- **開発方法**: Kiroスタイルスペック駆動開発（TDD）

## 主要機能

- 🎯 大きな矢印による視覚的なナビゲーション表示
- 🗺️ マップ検索と複数ルート提案
- 🚗🚶‍♂️🚴‍♀️ 移動方式選択（車、自転車、徒歩）
- ⭐ お気に入り機能
- 📊 リアルタイム速度表示
- 🎵 音楽再生統合
- 📱 iPhone GPS連携 & Watch単独動作対応

## プロジェクト構造

```
compass/
├── .kiro/                          # スペック駆動開発ドキュメント
│   ├── steering/                   # プロジェクト全体のガイドライン
│   └── specs/                      # 機能別スペック
├── Compass/                        # iOS アプリケーション（将来のiPhone連携用）
├── Compass Watch App/
│   └── Compass Watch/              # watchOS アプリケーション
│       ├── Models/                 # データモデル
│       ├── Views/                  # UI層
│       ├── ViewModels/             # プレゼンテーションロジック
│       ├── Services/               # ビジネスロジック
│       ├── Protocols/              # プロトコル定義
│       ├── Utilities/              # ヘルパー・拡張
│       └── Assets.xcassets         # リソース
├── Compass WatchTests/             # Watch Appユニットテスト
├── Compass WatchUITests/           # Watch App UIテスト
├── Compass Watch AppTests/         # iOS Appユニットテスト
├── Compass Watch AppUITests/       # iOS App UIテスト
└── Compass.xcodeproj               # Xcodeプロジェクト
```

## セットアップ

### 前提条件

- Xcode 15.0以上
- macOS Sonoma 14.0以上
- watchOS 10.0以上のシミュレータまたは実機

### プロジェクトのセットアップ

プロジェクトは既に構成済みです。以下の手順でセットアップできます：

1. **リポジトリのクローン**
   ```bash
   git clone <repository-url>
   cd compass
   ```

2. **Xcodeでプロジェクトを開く**
   ```bash
   open Compass.xcodeproj
   ```

3. **プロジェクト構成の確認**
   - **iOSアプリターゲット**: `Compass` - 将来的なiPhone連携用
   - **Watch Appターゲット**: `Compass Watch` - メインのWatch App
   - **テストターゲット**: 各ターゲットに対応するテストバンドル

4. **ビルド設定**:
   - Deployment Target: watchOS 10.0+
   - Swift Language Version: Swift 5.9+
   - Bundle Identifier形式:
     - iOS App: `com.yourcompany.compass`
     - Watch App: `com.yourcompany.compass.watchkitapp`

### ビルドと実行

#### コマンドライン

```bash
# Watch Appのビルド
xcodebuild -scheme "Compass Watch" -destination 'platform=watchOS Simulator,name=Apple Watch Series 9 (45mm)'

# Watch Appのテスト実行
xcodebuild test -scheme "Compass Watch" -destination 'platform=watchOS Simulator,name=Apple Watch Series 9 (45mm)'

# iOS Appのビルド（将来実装時）
xcodebuild -scheme "Compass" -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

#### Xcode IDE

1. スキーム選択:
   - **Watch App開発**: `Compass Watch` スキームを選択
   - **iOS App開発**: `Compass` スキームを選択
2. デバイス: 対応するシミュレータを選択
3. 実行:
   - ⌘R (Run) - アプリ起動
   - ⌘U (Test) - テスト実行
   - ⌘B (Build) - ビルドのみ

## 開発ワークフロー

このプロジェクトはKiroスタイルのスペック駆動開発を採用しています：

### スペック確認

```bash
# 現在のステータス確認
/kiro:spec-status apple-watch-navigation

# 要件確認
cat .kiro/specs/apple-watch-navigation/requirements.md

# 設計確認
cat .kiro/specs/apple-watch-navigation/design.md

# タスク確認
cat .kiro/specs/apple-watch-navigation/tasks.md
```

### TDD実装

```bash
# 次のタスクを実装
/kiro:spec-impl apple-watch-navigation <task-number>

# 例: タスク1.1の実装
/kiro:spec-impl apple-watch-navigation 1.1
```

## 実装済み機能（タスク1.1）

### ✅ FavoriteLocationモデル

- SwiftDataによるお気に入り地点の永続化
- 緯度・経度の座標保持
- 一意性制約とソート順の設定
- 包括的なユニットテスト（11テストケース）

### テストカバレッジ

- [x] モデルの初期化
- [x] 一意のID生成
- [x] 座標変換
- [x] SwiftData保存・取得・削除
- [x] ソート順（作成日時の降順）
- [x] バリデーション（空の名前、長い名前）

## 次のステップ

次に実装するタスク:

```bash
# タスク1.2: ドメインモデルと値オブジェクトの実装
/kiro:spec-impl apple-watch-navigation 1.2
```

実装計画の詳細は [tasks.md](.kiro/specs/apple-watch-navigation/tasks.md) を参照してください。

## ライセンス

このプロジェクトは開発中です。

## コントリビューション

Kiroスペック駆動開発プロセスに従ってください：
1. 要件の確認
2. 設計の理解
3. TDD（Red-Green-Refactor）サイクルでの実装
4. テストの通過確認
5. コードレビュー
