# Project Structure - Compass

## ルートディレクトリ構成

```
compass/
├── .kiro/                 # Kiro スペック駆動開発用ディレクトリ
│   ├── steering/          # プロジェクト全体のステアリングドキュメント
│   │   ├── product.md     # プロダクト概要と目的
│   │   ├── tech.md        # 技術スタックと環境
│   │   └── structure.md   # プロジェクト構造
│   └── specs/             # 機能別スペックディレクトリ
│       └── [feature-name]/ # 個別機能のスペック
│           ├── requirements.md  # 要件定義
│           ├── design.md        # 技術設計
│           └── tasks.md         # 実装タスク
├── .claude/               # Claude Code設定ディレクトリ
│   ├── commands/          # スラッシュコマンド定義
│   │   └── kiro:*.md      # Kiroワークフローコマンド
│   └── settings.json      # Claude Code設定（フック等）
├── compass/               # Swiftアプリケーションソースコード（今後作成）
│   ├── Models/            # データモデル
│   ├── Views/             # UI層（SwiftUI/UIKit）
│   ├── ViewModels/        # ビューモデル（MVVM採用時）
│   ├── Controllers/       # コントローラー層
│   ├── Services/          # ビジネスロジック層
│   ├── Utilities/         # ユーティリティ・ヘルパー
│   └── Resources/         # アセット、設定ファイル
├── compassTests/          # ユニットテスト（今後作成）
├── compassUITests/        # UIテスト（今後作成）
├── CLAUDE.md              # Claude Code プロジェクト指示書
└── README.md              # プロジェクトREADME（今後作成）
```

## サブディレクトリ構造

### `.kiro/steering/` - ステアリングドキュメント

**目的**: プロジェクト全体のルールとコンテキストをAIに提供

```
steering/
├── product.md      # ビジネスコンテキスト、機能概要、価値提供
├── tech.md         # 技術スタック、環境、コマンド、設定
├── structure.md    # ファイル構成、コード組織、命名規則
└── [custom].md     # プロジェクト固有のカスタムステアリング
```

**特徴**:
- **Always Included**: 全てのAIインタラクションで自動ロード
- `/kiro:steering` コマンドで自動生成・更新
- プロジェクト全体の一貫性を保証

### `.kiro/specs/` - 機能スペック

**目的**: 個別機能の開発プロセスを形式化

```
specs/
└── [feature-name]/
    ├── requirements.md  # 要件定義（Phase 1.1）
    ├── design.md        # 技術設計（Phase 1.2）
    └── tasks.md         # 実装タスク（Phase 1.3）
```

**ワークフロー**:
1. `/kiro:spec-init [description]` - スペック初期化
2. `/kiro:spec-requirements [feature]` - 要件生成
3. `/kiro:spec-design [feature]` - 設計作成（要件レビュー後）
4. `/kiro:spec-tasks [feature]` - タスク生成（設計レビュー後）
5. `/kiro:spec-impl [feature] [tasks]` - TDD実装

### `.claude/commands/` - スラッシュコマンド

**目的**: Kiroワークフローの自動化

```
commands/
├── kiro:steering.md              # ステアリング管理
├── kiro:steering-custom.md       # カスタムステアリング
├── kiro:spec-init.md             # スペック初期化
├── kiro:spec-requirements.md     # 要件生成
├── kiro:spec-design.md           # 設計作成
├── kiro:spec-tasks.md            # タスク生成
├── kiro:spec-impl.md             # TDD実装
├── kiro:spec-status.md           # ステータス確認
├── kiro:validate-design.md       # 設計品質レビュー
└── kiro:validate-gap.md          # 実装ギャップ分析
```

### `compass/` - アプリケーションソース（今後作成）

**目的**: Swiftアプリケーションの本体

```
compass/
├── Models/              # データモデル、エンティティ
│   ├── Domain/          # ドメインモデル
│   └── DTOs/            # データ転送オブジェクト
├── Views/               # UI層
│   ├── Screens/         # 画面単位のビュー
│   └── Components/      # 再利用可能なUIコンポーネント
├── ViewModels/          # ビューモデル（状態管理）
├── Services/            # ビジネスロジック
│   ├── API/             # API通信層
│   ├── Storage/         # データ永続化
│   └── Core/            # コアサービス
├── Utilities/           # 汎用ユーティリティ
│   ├── Extensions/      # 既存型の拡張
│   └── Helpers/         # ヘルパー関数
└── Resources/           # リソースファイル
    ├── Assets.xcassets  # 画像、色定義
    └── Localizable.strings # 多言語対応
```

## コード組織パターン

### レイヤーアーキテクチャ（推奨）

```
View (UI)
  ↓
ViewModel (Presentation Logic)
  ↓
Service (Business Logic)
  ↓
Repository (Data Access)
  ↓
Model (Data)
```

### 依存性の方向
- **上位レイヤー → 下位レイヤー**: 許可
- **下位レイヤー → 上位レイヤー**: 禁止（依存性逆転原則）
- **同一レイヤー内**: プロトコル経由で疎結合

### モジュール分割原則
- **単一責任**: 各ファイルは1つの責務のみ
- **凝集度**: 関連する機能は同じディレクトリに
- **疎結合**: プロトコル指向プログラミング

## ファイル命名規則

### Swift ファイル
```
[Type][Descriptor][Role].swift

例:
- UserProfileView.swift          # View
- UserProfileViewModel.swift     # ViewModel
- AuthenticationService.swift    # Service
- UserRepository.swift            # Repository
- User.swift                      # Model
```

### テストファイル
```
[TargetName]Tests.swift

例:
- UserProfileViewModelTests.swift
- AuthenticationServiceTests.swift
```

### ステアリング・スペックファイル
```
# ステアリング（固定名）
- product.md
- tech.md
- structure.md

# スペック（機能名ベース）
- .kiro/specs/user-authentication/requirements.md
- .kiro/specs/user-authentication/design.md
- .kiro/specs/user-authentication/tasks.md
```

## Import組織

### Import順序（Swift）
```swift
// 1. システムフレームワーク
import Foundation
import UIKit
import SwiftUI

// 2. サードパーティライブラリ
import Alamofire
import Kingfisher

// 3. 内部モジュール
import CompassCore
import CompassUI
```

### Import可視性
```swift
// 公開API
public class PublicService { }

// 内部実装
internal class InternalHelper { }

// プライベート実装
private class PrivateUtility { }
```

## 主要アーキテクチャ原則

### 1. Kiro スペック駆動開発
- **要件 → 設計 → タスク → 実装**: 段階的承認ワークフロー
- **人間レビュー必須**: 各フェーズで明示的な承認
- **ステアリング分離**: プロジェクト全体vs個別機能

### 2. プロトコル指向プログラミング
- **インターフェース優先**: 具象型より抽象化
- **テスタビリティ**: モックとスタブの容易な作成
- **拡張性**: 新機能の追加が既存コードに影響しない

### 3. SOLID原則
- **Single Responsibility**: 単一責任の原則
- **Open/Closed**: 開放閉鎖の原則
- **Liskov Substitution**: リスコフの置換原則
- **Interface Segregation**: インターフェース分離の原則
- **Dependency Inversion**: 依存性逆転の原則

### 4. テスト駆動開発（TDD）
- **Red-Green-Refactor**: 失敗テスト → 実装 → リファクタリング
- `/kiro:spec-impl` による自動化TDDワークフロー
- **高カバレッジ**: ビジネスロジックは100%カバレッジ目標

### 5. Clean Architecture
- **独立性**: フレームワーク、UI、DBから独立
- **テスト可能**: ビジネスルールのテストが容易
- **UI独立**: UIは簡単に変更可能
- **DB独立**: データベース変更が容易

## ディレクトリ作成ガイドライン

### 新機能追加時
1. `/kiro:spec-init [feature]` でスペック作成
2. スペックに従って `compass/[Module]/` 配下に実装
3. 対応するテストを `compassTests/[Module]/` に作成

### ファイル配置基準
- **ビジネスロジック**: `Services/` または専用モジュール
- **UI固有**: `Views/` または `ViewModels/`
- **データモデル**: `Models/Domain/` または `Models/DTOs/`
- **共通ユーティリティ**: `Utilities/`

### リファクタリング時
- ディレクトリ構造変更前に `/kiro:steering` を実行
- 変更後に `structure.md` を更新
- 影響範囲をスペックで文書化
