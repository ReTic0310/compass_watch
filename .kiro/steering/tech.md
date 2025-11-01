# Technology Stack - Compass

## アーキテクチャ

### システム設計
- **プロジェクトタイプ**: Swift iOS/macOSアプリケーション
- **開発フレームワーク**: Kiroスタイルスペック駆動開発
- **AI統合**: Claude Code (Anthropic)
- **ドキュメント管理**: Markdownベースのステアリング・スペックシステム

### コア技術スタック
- **プログラミング言語**: Swift
- **プラットフォーム**: iOS / macOS (Apple ecosystem)
- **AI協働ツール**: Claude Code
- **バージョン管理**: Git (推奨)

## フロントエンド

### Swiftフレームワーク
- **UI Framework**: SwiftUI / UIKit (今後決定)
- **アーキテクチャパターン**: TBD（MVVM、TCA、Clean Architectureなど検討予定）
- **依存性管理**: Swift Package Manager (SPM) 推奨

### 開発ツール
- **IDE**: Xcode
- **AI統合**: Claude Code VSCode Extension
- **ビルドシステム**: Xcode Build System

## バックエンド

### サーバーサイド（該当する場合）
- **言語**: Swift (Vapor、Kitura等のサーバーサイドSwift検討可能)
- **API設計**: RESTful / GraphQL (今後決定)
- **データ永続化**: CoreData / SwiftData / Realm (今後決定)

## 開発環境

### 必須ツール
- **Xcode**: 最新安定版
- **Swift**: 最新安定版
- **Claude Code**: VSCode Extension
- **Git**: バージョン管理用

### 推奨環境
- **OS**: macOS (Swift開発の標準環境)
- **メモリ**: 16GB以上推奨
- **ストレージ**: SSD推奨（Xcodeビルド高速化のため）

## 一般的なコマンド

### Kiro開発ワークフロー
```bash
# ステアリング管理
/kiro:steering              # ステアリングドキュメント作成・更新
/kiro:steering-custom       # カスタムステアリング作成

# スペック作成
/kiro:spec-init [description]   # スペック初期化
/kiro:spec-requirements [feature] # 要件生成
/kiro:spec-design [feature]      # 設計作成
/kiro:spec-tasks [feature]       # タスク生成

# 進捗管理
/kiro:spec-status [feature]      # スペックステータス確認
/kiro:spec-impl [feature] [tasks] # TDD実装
/kiro:validate-design [feature]  # 設計品質レビュー
/kiro:validate-gap [feature]     # 実装ギャップ分析
```

### Swift開発コマンド
```bash
# Xcodeプロジェクト操作
open *.xcodeproj          # Xcodeでプロジェクトを開く
xcodebuild                # コマンドラインビルド
xcodebuild test           # テスト実行

# Swift Package Manager
swift build               # ビルド
swift test                # テスト実行
swift run                 # 実行
swift package init        # パッケージ初期化
```

## 環境変数

### プロジェクト設定
```bash
# Claude Code設定（.claude/ディレクトリ）
# スラッシュコマンド: .claude/commands/
# フック設定: .claude/settings.json

# Kiro設定
KIRO_STEERING_DIR=".kiro/steering/"
KIRO_SPECS_DIR=".kiro/specs/"
```

### 開発環境変数（今後追加予定）
```bash
# API設定（必要に応じて）
# API_BASE_URL=
# API_KEY=

# デバッグ設定
# DEBUG=true
# LOG_LEVEL=verbose
```

## ポート設定

### ローカル開発（該当する場合）
- **アプリケーション**: iOSシミュレータ / macOSアプリ（ポート不要）
- **開発サーバー**: TBD（バックエンド実装時に決定）
- **デバッグポート**: Xcode標準デバッガ使用

## ビルド・デプロイ

### ビルド設定
- **Debug**: 開発用、最適化なし、デバッグシンボル有効
- **Release**: リリース用、最適化有効、サイズ・速度最適化

### テスト戦略
- **ユニットテスト**: XCTest
- **UIテスト**: XCUITest
- **TDD**: `/kiro:spec-impl` コマンドによるテスト駆動開発

### CI/CD（今後設定予定）
- **GitHub Actions**: 自動ビルド・テスト
- **TestFlight**: ベータ配信
- **App Store Connect**: リリース配信

## コーディング規約

### Swift Style Guide
- **命名規則**: Swift API Design Guidelines準拠
- **フォーマット**: SwiftFormat / SwiftLint（今後導入検討）
- **ドキュメント**: コード内コメント、HeaderDoc形式

### Kiro開発規約
- **思考言語**: 英語
- **回答言語**: 日本語
- **ステアリングモード**: Always（3つのコアファイル）
- **承認ワークフロー**: 必須（要件 → 設計 → タスク）
