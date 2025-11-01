# Technical Design Document

## Overview

本機能は、Apple Watch専用のナビゲーションアプリケーション「Compass」を提供します。Apple Watchの小画面に最適化された視覚的に明瞭なナビゲーション体験を実現し、大きなモダンな矢印デザインによる方向指示、複数ルート提案、移動方式選択（徒歩・自転車・車）、お気に入り管理、速度表示、音楽再生統合を含みます。

**目的**: スマートフォンを取り出すことなく、Apple Watch上で安全かつ直感的にナビゲーションを利用できる環境を提供します。

**ユーザー**: Apple Watchユーザーが、徒歩・自転車・車での移動中に、手首を見るだけで進行方向と距離を確認し、目的地まで到達できます。

**影響**: watchOS用のネイティブSwiftアプリとして、新規開発します。既存システムは存在しないため、すべてのコンポーネントを一から構築します。

### Goals

- Apple Watchの小画面で視認性の高い大きな矢印による方向表示
- マップ検索、複数ルート提案、移動方式選択の完全なナビゲーションフロー
- iPhone GPS連携とWatch単独動作の両対応（シームレスな切り替え）
- お気に入り機能による頻繁に訪れる場所への素早いアクセス
- リアルタイム速度表示と音楽再生統合

### Non-Goals

- iPad/Mac向けのコンパニオンアプリ（Apple Watch専用）
- オフラインマップダウンロード機能（初期バージョンでは対象外）
- AR（拡張現実）ナビゲーション機能
- 複数人でのルート共有やソーシャル機能
- カスタムマップスタイルやテーマ変更

---

## Architecture

### High-Level Architecture

```mermaid
graph TB
    subgraph "Apple Watch App"
        UI[SwiftUI Views Layer]
        VM[ViewModels Layer]
        SVC[Services Layer]
        DATA[Data Layer]
    end

    subgraph "Apple Frameworks"
        MAPKIT[MapKit]
        CORELOC[CoreLocation]
        MEDIA[MediaPlayer/MusicKit]
        CONN[WatchConnectivity]
    end

    subgraph "iPhone Companion Optional"
        PHONE[iPhone App Extension]
        PHONEGPS[iPhone GPS]
    end

    UI --> VM
    VM --> SVC
    SVC --> DATA
    SVC --> MAPKIT
    SVC --> CORELOC
    SVC --> MEDIA
    SVC --> CONN
    CONN -.->|GPS優先| PHONE
    PHONE -.-> PHONEGPS

    CORELOC -.->|Fallback| WATCH_GPS[Watch GPS]
```

### Architecture Integration

**新規開発のため、以下の設計パターンを採用**:

- **MVVMアーキテクチャ**: SwiftUIとの親和性が高く、テスタビリティとコードの再利用性を向上
- **プロトコル指向プログラミング**: 依存性注入とモックテストの容易化
- **単方向データフロー**: ViewModelが状態を保持し、Viewは状態を購読して表示
- **Repository パターン**: データアクセスの抽象化（お気に入り永続化、ルートキャッシュ）

**技術整合性**:
- SwiftUI for watchOS（最新SDK）
- Combine フレームワーク（リアクティブプログラミング）
- Swift Concurrency（async/await）
- Apple標準フレームワーク（MapKit, CoreLocation, MediaPlayer）

**ステアリング準拠**:
- structure.mdで定義されたレイヤーアーキテクチャに準拠
- tech.mdで指定されたSwiftUI + MVVMパターンを採用
- SOLID原則とClean Architectureの原則を適用

---

## Technology Stack and Design Decisions

### Frontend Layer
- **UI Framework**: SwiftUI for watchOS
  - **選択理由**: Apple Watch向けの宣言的UI構築、リアルタイムプレビュー、状態管理の簡潔性
  - **代替案**: UIKit（より低レベルだが学習コストが高く、watchOS向けには非推奨）

- **Navigation**: SwiftUI NavigationStack
  - **選択理由**: watchOS 9以降の標準ナビゲーション、スタック管理の明確性
  - **代替案**: 従来のNavigationView（非推奨）

### Business Logic Layer
- **Architecture Pattern**: MVVM (Model-View-ViewModel)
  - **選択理由**: SwiftUIとの親和性、テスタビリティ、ロジックとUIの分離
  - **代替案**: TCA (The Composable Architecture)（学習曲線が急、初期実装には過剰）

- **Reactive Programming**: Combine フレームワーク
  - **選択理由**: Appleの標準フレームワーク、SwiftUIとの統合、GPS/速度のリアルタイム更新に最適
  - **代替案**: RxSwift（サードパーティ依存が増える）

### Data Layer
- **Position & Navigation**: MapKit + CoreLocation
  - **選択理由**: Appleの公式ナビゲーションフレームワーク、ルート計算と方向案内の完全サポート
  - **代替案**: Google Maps SDK（ライセンスコスト、watchOS未対応）

- **Persistence**: SwiftData (iOS 17+/watchOS 10+)
  - **選択理由**: 最新のSwift-native永続化フレームワーク、モデル定義の簡潔性
  - **代替案**: CoreData（より複雑、SwiftDataの前世代技術）

- **iPhone Connectivity**: WatchConnectivity Framework
  - **選択理由**: Apple公式のWatch-iPhone通信フレームワーク、GPS データ共有に最適
  - **代替案**: カスタムネットワーク通信（信頼性と電力効率が劣る）

### Media Integration
- **Music Control**: MediaPlayer Framework (MPNowPlayingInfoCenter)
  - **選択理由**: システム音楽プレイヤーとの統合、再生/一時停止/スキップの標準API
  - **代替案**: MusicKit（watchOSでの再生制限あり、メタデータ取得のみ推奨）

---

## Key Design Decisions

### Decision 1: iPhone GPS優先戦略とシームレス切り替え

**Decision**: WatchConnectivityを使用してiPhoneのGPSデータを優先的に使用し、接続喪失時に自動的にWatch内蔵GPSにフォールバックする。

**Context**:
- Requirement 6で、iPhoneが利用可能な場合は高精度GPSを使用し、ない場合はWatch単独で動作する必要がある
- iPhoneのGPSチップはWatchよりも精度が高く、バッテリー消費も効率的
- ユーザーに切り替えを意識させず、透過的に動作させる必要がある

**Alternatives**:
1. **常にWatch GPSのみ使用**: シンプルだが精度が劣り、バッテリー消費が大きい
2. **ユーザーに選択させる**: 柔軟性は高いが、UX が複雑化し、最適な選択をユーザーに委ねる
3. **選択したアプローチ**: WatchConnectivity経由でiPhone GPSを優先、自動フォールバック

**Selected Approach**:
```swift
protocol LocationProvider {
    var currentLocation: CLLocation? { get }
    var accuracyLevel: LocationAccuracy { get }
    func startLocationUpdates()
    func stopLocationUpdates()
}

class HybridLocationService: LocationProvider {
    private let watchLocationManager: CLLocationManager
    private let watchConnectivity: WCSession
    private var preferredSource: LocationSource = .iPhone

    func determineLocationSource() {
        if watchConnectivity.isReachable && watchConnectivity.activationState == .activated {
            preferredSource = .iPhone
            requestLocationFromiPhone()
        } else {
            preferredSource = .watch
            watchLocationManager.startUpdatingLocation()
        }
    }
}
```

**Rationale**:
- 最高の精度を自動的に選択（iPhone GPS優先）
- 接続状態の変化に応じて透過的に切り替え
- ユーザーエクスペリエンスを損なわない（通知なしでシームレス）
- 電力効率の最適化（iPhone使用時はWatch GPS停止）

**Trade-offs**:
- **利点**: 高精度、自動最適化、UXシンプル、電力効率
- **欠点**: WatchConnectivity実装の複雑性、デバッグ時の状態把握の難しさ、iPhone依存時のレイテンシー微増

---

### Decision 2: 大画面矢印専用Viewの独立コンポーネント化

**Decision**: ナビゲーション画面の中央に配置される大きな矢印を、回転角度・距離・指示テキストを受け取る独立した再利用可能なSwiftUI Viewコンポーネントとして設計する。

**Context**:
- Requirement 1で、画面中央に大きなモダンな矢印をリアルタイムで回転させる必要がある
- Apple Watchの小画面（38mm〜45mm）で視認性を最大化する必要がある
- 矢印の回転、距離表示、指示テキスト（「まもなく右折」など）を統合的に管理

**Alternatives**:
1. **View内で直接描画**: シンプルだが再利用性ゼロ、テスト困難
2. **SF Symbols の矢印を使用**: 標準的だがカスタマイズ性が低い、モダンなデザイン表現に限界
3. **選択したアプローチ**: カスタムShapeとViewModifierによる独立コンポーネント

**Selected Approach**:
```swift
struct NavigationArrowView: View {
    let bearingDegrees: Double
    let distanceMeters: Double
    let instructionText: String?

    var body: some View {
        VStack(spacing: 8) {
            // カスタム矢印Shape（大画面占有）
            ArrowShape()
                .fill(Color.accentColor)
                .frame(width: 100, height: 100)
                .rotationEffect(.degrees(bearingDegrees))
                .animation(.easeInOut(duration: 0.3), value: bearingDegrees)

            // 距離表示
            Text(formatDistance(distanceMeters))
                .font(.title2)
                .fontWeight(.bold)

            // 指示テキスト（50m以内で表示）
            if let instruction = instructionText, distanceMeters <= 50 {
                Text(instruction)
                    .font(.caption)
                    .foregroundColor(.orange)
            }
        }
    }
}
```

**Rationale**:
- コンポーネントの責務が明確（矢印表示のみ）
- ViewModelから受け取る状態のみで動作（単方向データフロー）
- 再利用可能でテストが容易（プレビューで動作確認）
- アニメーションの集中管理（回転のスムーズさ）

**Trade-offs**:
- **利点**: 高い再利用性、テスタビリティ、アニメーション制御の集中化、責務分離
- **欠点**: 初期実装コストがやや増加、Shapeの描画ロジックを別途実装

---

### Decision 3: お気に入りデータのSwiftDataによるローカル永続化

**Decision**: お気に入り地点をSwiftDataフレームワークで永続化し、Watch単独でデータ管理を完結させる。

**Context**:
- Requirement 3で、お気に入り機能が必要（頻繁に訪れる場所の保存）
- watchOS 10以降はSwiftDataが利用可能（Swift-native、シンプルなモデル定義）
- iPhoneとの同期は初期バージョンでは対象外（Non-Goal）

**Alternatives**:
1. **CoreData**: 成熟したフレームワークだが、ボイラープレートが多く、SwiftDataの前世代技術
2. **UserDefaults**: シンプルだがクエリ機能が貧弱、大量データに不向き
3. **選択したアプローチ**: SwiftData（Swift-native、最新推奨技術）

**Selected Approach**:
```swift
import SwiftData

@Model
class FavoriteLocation {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var createdAt: Date

    init(name: String, coordinate: CLLocationCoordinate2D) {
        self.id = UUID()
        self.name = name
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.createdAt = Date()
    }
}

class FavoriteRepository {
    private let modelContext: ModelContext

    func fetchAll() -> [FavoriteLocation] {
        let descriptor = FetchDescriptor<FavoriteLocation>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func save(_ favorite: FavoriteLocation) throws {
        modelContext.insert(favorite)
        try modelContext.save()
    }

    func delete(_ favorite: FavoriteLocation) throws {
        modelContext.delete(favorite)
        try modelContext.save()
    }
}
```

**Rationale**:
- SwiftはAppleが推奨する最新技術（iOS 17+/watchOS 10+）
- `@Model`マクロによる簡潔なモデル定義
- クエリとソートが型安全で直感的
- CoreDataと比較してボイラープレートが大幅削減

**Trade-offs**:
- **利点**: コード量削減、型安全性、Swiftネイティブ、学習コスト低
- **欠点**: watchOS 10未満は非サポート（要件として最新OS想定）、CoreDataほどの成熟度なし（新技術のリスク）

---

## System Flows

### User Navigation Flow

```mermaid
graph TB
    START[アプリ起動] --> MAIN[メイン画面]
    MAIN --> SEARCH{検索 or お気に入り}

    SEARCH -->|検索| SEARCH_UI[検索UI表示]
    SEARCH -->|お気に入り| FAV_SELECT[お気に入り選択]

    SEARCH_UI --> DEST_INPUT[目的地入力]
    DEST_INPUT --> ROUTE_CALC[ルート計算]

    FAV_SELECT --> ROUTE_CALC

    ROUTE_CALC --> ROUTE_SELECT[ルート選択画面]
    ROUTE_SELECT --> TRANSPORT[移動方式選択]
    TRANSPORT --> NAV_START[ナビゲーション開始]

    NAV_START --> NAV_ACTIVE[ナビゲーション実行中]
    NAV_ACTIVE --> UPDATE{位置更新}

    UPDATE -->|進行中| ARROW_UPDATE[矢印回転・距離更新]
    ARROW_UPDATE --> NAV_ACTIVE

    UPDATE -->|逸脱検出| REROUTE[再ルート計算]
    REROUTE --> NAV_ACTIVE

    UPDATE -->|到着| ARRIVAL[到着通知]
    ARRIVAL --> MAIN

    NAV_ACTIVE -->|キャンセル| CONFIRM[確認ダイアログ]
    CONFIRM -->|Yes| MAIN
    CONFIRM -->|No| NAV_ACTIVE
```

### GPS Source Selection Flow

```mermaid
graph TB
    START[位置情報要求] --> CHECK_CONN{WatchConnectivity<br/>接続状態}

    CHECK_CONN -->|接続 & Reachable| IPHONE_GPS[iPhone GPS使用]
    CHECK_CONN -->|未接続 or 圏外| CHECK_WATCH{Watch GPS<br/>搭載?}

    IPHONE_GPS --> MONITOR_CONN[接続状態監視]
    MONITOR_CONN --> CONN_LOST{接続喪失?}

    CONN_LOST -->|Yes| CHECK_WATCH
    CONN_LOST -->|No| IPHONE_GPS

    CHECK_WATCH -->|搭載| WATCH_GPS[Watch GPS使用]
    CHECK_WATCH -->|非搭載| ERROR[エラー表示:<br/>位置情報取得不可]

    WATCH_GPS --> MONITOR_CONN2[接続状態監視]
    MONITOR_CONN2 --> CONN_RESTORED{接続回復?}

    CONN_RESTORED -->|Yes| IPHONE_GPS
    CONN_RESTORED -->|No| WATCH_GPS
```

---

## Requirements Traceability

| Requirement | 要件概要 | 実現コンポーネント | インターフェース | 関連フロー |
|-------------|----------|-------------------|----------------|-----------|
| 1.1-1.6 | ビジュアルナビゲーション表示 | NavigationViewModel, NavigationArrowView | `updateBearing()`, `formatDistance()` | User Navigation Flow - 矢印回転更新 |
| 2.1-2.7 | 経路検索とルート選択 | RouteService, RouteSelectionViewModel | `searchDestination()`, `calculateRoutes()` | User Navigation Flow - ルート計算・選択 |
| 3.1-3.5 | お気に入り機能 | FavoriteRepository, FavoritesViewModel | `fetchAll()`, `save()`, `delete()` | メイン画面 - お気に入り一覧表示 |
| 4.1-4.5 | 速度表示 | SpeedMonitorService, NavigationViewModel | `currentSpeed`, `updateSpeed()` | ナビゲーション実行中 - 速度リアルタイム更新 |
| 5.1-5.5 | 音楽再生統合 | MusicControlService, MusicControlView | `play()`, `pause()`, `skip()` | ナビゲーション画面 - 音楽コントロール |
| 6.1-6.6 | GPS測位とiPhone連携 | HybridLocationService, WatchConnectivityManager | `determineLocationSource()`, `startLocationUpdates()` | GPS Source Selection Flow |
| 7.1-7.6 | ナビゲーションフロー管理 | AppCoordinator, NavigationState | `navigateTo()`, `goBack()` | User Navigation Flow 全体 |
| 8.1-8.6 | UI設計原則 | すべてのViewコンポーネント | Apple Watch HIG準拠 | すべての画面 |

---

## Components and Interfaces

### Presentation Layer

#### NavigationViewModel

**Responsibility & Boundaries**
- **Primary Responsibility**: ナビゲーション実行中の状態管理（現在位置、方向、距離、速度、指示テキスト）
- **Domain Boundary**: Presentation Layer - ナビゲーション画面の状態と表示ロジック
- **Data Ownership**: 現在のナビゲーション状態（ルート、進行状況、次の曲がり角）
- **Transaction Boundary**: 単一ナビゲーションセッション（開始から終了まで）

**Dependencies**
- **Inbound**: NavigationView（SwiftUI）
- **Outbound**: HybridLocationService, RouteService, SpeedMonitorService
- **External**: Combine（リアクティブ更新）

**Contract Definition**

**Service Interface**:
```swift
@MainActor
class NavigationViewModel: ObservableObject {
    @Published var currentBearing: Double = 0.0
    @Published var distanceToNextTurn: Double = 0.0
    @Published var instructionText: String?
    @Published var currentSpeed: Double = 0.0
    @Published var isNavigating: Bool = false

    private let locationService: LocationProvider
    private let routeService: RouteServiceProtocol
    private let speedMonitor: SpeedMonitorProtocol

    func startNavigation(route: Route, transportType: TransportType)
    func stopNavigation()
    func updateLocation(_ location: CLLocation)

    private func calculateBearing(from: CLLocation, to: CLLocationCoordinate2D) -> Double
    private func detectRouteDeviation(current: CLLocation) -> Bool
}
```

**Preconditions**:
- `startNavigation()` 呼び出し前にルートが計算済み
- 位置情報の利用が許可されている

**Postconditions**:
- `isNavigating = true` 時、位置更新ごとに状態が更新される
- `stopNavigation()` 呼び出し後、すべての購読が解除される

**Invariants**:
- `currentBearing` は常に 0.0〜360.0 の範囲
- `distanceToNextTurn` は常に非負値

---

#### RouteSelectionViewModel

**Responsibility & Boundaries**
- **Primary Responsibility**: 目的地検索、ルート提案、移動方式選択の状態管理
- **Domain Boundary**: Presentation Layer - ルート選択画面の状態
- **Data Ownership**: 検索結果、提案されたルート一覧、選択された移動方式
- **Transaction Boundary**: 検索からルート選択まで

**Dependencies**
- **Inbound**: RouteSelectionView
- **Outbound**: RouteService, GeocodingService
- **External**: MapKit（MKLocalSearch）

**Contract Definition**

```swift
@MainActor
class RouteSelectionViewModel: ObservableObject {
    @Published var searchQuery: String = ""
    @Published var suggestedRoutes: [Route] = []
    @Published var selectedTransportType: TransportType = .walking
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    func searchDestination(query: String) async
    func calculateRoutes(to destination: CLLocationCoordinate2D) async
    func selectRoute(_ route: Route)
}

enum TransportType: String, CaseIterable {
    case walking = "徒歩"
    case cycling = "自転車"
    case driving = "車"

    var mkDirectionsTransportType: MKDirectionsTransportType {
        switch self {
        case .walking: return .walking
        case .cycling: return .walking // MapKitは自転車非対応、徒歩で代用
        case .driving: return .automobile
        }
    }
}
```

---

#### FavoritesViewModel

**Responsibility & Boundaries**
- **Primary Responsibility**: お気に入り地点の一覧表示、追加、編集、削除の状態管理
- **Domain Boundary**: Presentation Layer - お気に入り画面の状態
- **Data Ownership**: お気に入り一覧の表示状態
- **Transaction Boundary**: 個別のお気に入り操作（追加・削除は即座にコミット）

**Dependencies**
- **Inbound**: FavoritesView, MainView
- **Outbound**: FavoriteRepository
- **External**: SwiftData（ModelContext経由）

**Contract Definition**

```swift
@MainActor
class FavoritesViewModel: ObservableObject {
    @Published var favorites: [FavoriteLocation] = []
    @Published var isEditing: Bool = false

    private let repository: FavoriteRepository

    func loadFavorites()
    func addFavorite(name: String, coordinate: CLLocationCoordinate2D) throws
    func deleteFavorite(_ favorite: FavoriteLocation) throws
    func updateFavoriteName(_ favorite: FavoriteLocation, newName: String) throws
}
```

---

### Business Logic Layer

#### HybridLocationService

**Responsibility & Boundaries**
- **Primary Responsibility**: iPhone GPS と Watch GPS のハイブリッド位置情報取得、自動切り替え
- **Domain Boundary**: Business Logic Layer - 位置情報管理
- **Data Ownership**: 現在の位置情報、GPS精度レベル、位置情報ソース
- **Transaction Boundary**: 位置情報セッション（アプリ起動から終了まで）

**Dependencies**
- **Inbound**: NavigationViewModel, SpeedMonitorService
- **Outbound**: CoreLocation (CLLocationManager), WatchConnectivityManager
- **External**: CoreLocation, WatchConnectivity

**External Dependencies Investigation**:

**CoreLocation Framework**:
- **調査結果**: watchOS 2以降、Watch単独でCLLocationManagerを使用可能。`requestWhenInUseAuthorization()` で位置情報許可を取得。
- **制約事項**: iPhone接続時は自動的にiPhoneのGPSが優先使用される（watchOSの仕様）
- **精度**: `desiredAccuracy = kCLLocationAccuracyBest` でメートル級精度
- **電力**: `allowsBackgroundLocationUpdates = false` でバッテリー消費を抑制（ナビゲーション中のみ）

**WatchConnectivity Framework**:
- **調査結果**: `WCSession` を使用してiPhone-Watch間でリアルタイムメッセージング。`isReachable` でiPhoneの接続状態を確認。
- **GPS転送**: `sendMessage(_:replyHandler:)` でiPhoneにGPSリクエスト、応答で位置情報を取得
- **レイテンシ**: 通常100-300ms程度（Bluetooth経由）
- **リスク**: Bluetooth切断時の遅延検出、再接続時の状態同期

**Contract Definition**

```swift
protocol LocationProvider {
    var currentLocation: CLLocation? { get }
    var accuracyLevel: LocationAccuracy { get }
    var locationPublisher: AnyPublisher<CLLocation, Never> { get }

    func startLocationUpdates()
    func stopLocationUpdates()
}

enum LocationAccuracy {
    case high      // iPhone GPS
    case medium    // Watch GPS (良好)
    case low       // Watch GPS (信号弱)
    case unavailable
}

class HybridLocationService: LocationProvider, ObservableObject {
    @Published var currentLocation: CLLocation?
    @Published var accuracyLevel: LocationAccuracy = .unavailable

    private let watchLocationManager: CLLocationManager
    private let connectivityManager: WatchConnectivityManager
    private var cancellables = Set<AnyCancellable>()

    private(set) lazy var locationPublisher: AnyPublisher<CLLocation, Never> = {
        $currentLocation
            .compactMap { $0 }
            .eraseToAnyPublisher()
    }()

    func startLocationUpdates() {
        connectivityManager.activateSession()
        determineLocationSource()
    }

    private func determineLocationSource() {
        if connectivityManager.isPhoneReachable {
            requestLocationFromiPhone()
        } else {
            watchLocationManager.startUpdatingLocation()
        }
    }

    private func requestLocationFromiPhone() {
        connectivityManager.sendMessage(["action": "requestLocation"]) { [weak self] reply in
            if let lat = reply["latitude"] as? Double,
               let lon = reply["longitude"] as? Double {
                let location = CLLocation(latitude: lat, longitude: lon)
                self?.currentLocation = location
                self?.accuracyLevel = .high
            }
        }
    }
}
```

**Preconditions**:
- アプリが位置情報利用許可を取得済み
- WatchConnectivityがアクティベート済み（iPhoneペアリング時）

**Postconditions**:
- `locationPublisher` が位置更新を発行
- iPhone接続喪失時、自動的にWatch GPSに切り替え

**Invariants**:
- `currentLocation` は常に最新の位置情報（1秒以内の鮮度）
- `accuracyLevel` は現在の位置情報ソースを反映

---

#### RouteService

**Responsibility & Boundaries**
- **Primary Responsibility**: MapKitを使用したルート計算、複数ルート提案、再ルート計算
- **Domain Boundary**: Business Logic Layer - ナビゲーションロジック
- **Data Ownership**: 計算されたルート、ステップバイステップの指示
- **Transaction Boundary**: 単一ルート計算リクエスト

**Dependencies**
- **Inbound**: RouteSelectionViewModel, NavigationViewModel
- **Outbound**: MapKit (MKDirections)
- **External**: MapKit

**External Dependencies Investigation**:

**MapKit MKDirections**:
- **調査結果**: watchOS 9以降、MapKit Directions APIが利用可能。`MKDirections.Request` でルート計算、`alternateRoutes = true` で最大3ルート取得。
- **移動方式**: `.walking`, `.automobile` をサポート（自転車は非対応、徒歩で代用）
- **ルート精度**: Appleマップデータベース使用、リアルタイム交通情報は車のみ
- **制約**: オフライン非対応（ネットワーク必須）
- **リスク**: ネットワーク障害時のエラーハンドリング必須

**Contract Definition**

```swift
protocol RouteServiceProtocol {
    func calculateRoutes(
        from source: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D,
        transportType: TransportType
    ) async throws -> [Route]

    func getCurrentInstruction(
        route: Route,
        currentLocation: CLLocation
    ) -> NavigationInstruction?
}

struct Route {
    let id: UUID
    let steps: [MKRoute.Step]
    let distance: CLLocationDistance
    let expectedTravelTime: TimeInterval
    let polyline: MKPolyline
}

struct NavigationInstruction {
    let text: String
    let distance: CLLocationDistance
    let maneuverType: ManeuverType
}

enum ManeuverType {
    case straightAhead
    case turnLeft
    case turnRight
    case arrive
}

class RouteService: RouteServiceProtocol {
    func calculateRoutes(
        from source: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D,
        transportType: TransportType
    ) async throws -> [Route] {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: source))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destination))
        request.transportType = transportType.mkDirectionsTransportType
        request.requestsAlternateRoutes = true

        let directions = MKDirections(request: request)
        let response = try await directions.calculate()

        return response.routes.map { mkRoute in
            Route(
                id: UUID(),
                steps: mkRoute.steps,
                distance: mkRoute.distance,
                expectedTravelTime: mkRoute.expectedTravelTime,
                polyline: mkRoute.polyline
            )
        }
    }
}
```

---

#### SpeedMonitorService

**Responsibility & Boundaries**
- **Primary Responsibility**: 現在の移動速度の計算と単位変換（km/h, m/min）
- **Domain Boundary**: Business Logic Layer - 速度計算
- **Data Ownership**: 現在速度、速度履歴（平滑化用）
- **Transaction Boundary**: ナビゲーションセッション中

**Dependencies**
- **Inbound**: NavigationViewModel
- **Outbound**: HybridLocationService
- **External**: CoreLocation

**Contract Definition**

```swift
protocol SpeedMonitorProtocol {
    var currentSpeed: Double { get }
    var speedPublisher: AnyPublisher<Double, Never> { get }

    func startMonitoring(locationProvider: LocationProvider)
    func stopMonitoring()
    func formatSpeed(for transportType: TransportType) -> String
}

class SpeedMonitorService: SpeedMonitorProtocol, ObservableObject {
    @Published var currentSpeed: Double = 0.0

    private var cancellables = Set<AnyCancellable>()

    private(set) lazy var speedPublisher: AnyPublisher<Double, Never> = {
        $currentSpeed.eraseToAnyPublisher()
    }()

    func startMonitoring(locationProvider: LocationProvider) {
        locationProvider.locationPublisher
            .sink { [weak self] location in
                // location.speed は m/s 単位
                self?.currentSpeed = max(0, location.speed * 3.6) // km/h に変換
            }
            .store(in: &cancellables)
    }

    func formatSpeed(for transportType: TransportType) -> String {
        switch transportType {
        case .driving:
            return String(format: "%.0f km/h", currentSpeed)
        case .walking, .cycling:
            return String(format: "%.1f km/h", currentSpeed)
        }
    }
}
```

---

#### MusicControlService

**Responsibility & Boundaries**
- **Primary Responsibility**: システム音楽プレイヤーの再生・一時停止・スキップ、現在再生中の曲情報取得
- **Domain Boundary**: Business Logic Layer - 音楽統合
- **Data Ownership**: 現在再生中の曲メタデータ
- **Transaction Boundary**: 音楽プレイヤーセッション

**Dependencies**
- **Inbound**: MusicControlView, NavigationViewModel（音声案内時の音量調整）
- **Outbound**: MediaPlayer (MPNowPlayingInfoCenter, MPMusicPlayerController)
- **External**: MediaPlayer Framework

**External Dependencies Investigation**:

**MediaPlayer Framework (watchOS)**:
- **調査結果**: `MPMusicPlayerController.systemMusicPlayer` でシステム音楽プレイヤーにアクセス可能
- **再生制御**: `.play()`, `.pause()`, `.skipToNextItem()`, `.skipToPreviousItem()` をサポート
- **メタデータ**: `MPNowPlayingInfoCenter.default().nowPlayingInfo` で現在再生中の曲情報取得
- **制約**: MusicKitでの直接再生はwatchOSで制限あり、システムプレイヤー経由を推奨
- **音量調整**: ナビゲーション指示時の自動音量調整は `AVAudioSession` で実装可能

**Contract Definition**

```swift
protocol MusicControlProtocol {
    var nowPlayingTitle: String? { get }
    var isPlaying: Bool { get }

    func play()
    func pause()
    func skipToNext()
    func skipToPrevious()
    func duckAudioForNavigationInstruction(duration: TimeInterval)
}

class MusicControlService: MusicControlProtocol, ObservableObject {
    @Published var nowPlayingTitle: String?
    @Published var isPlaying: Bool = false

    private let musicPlayer = MPMusicPlayerController.systemMusicPlayer
    private let nowPlayingCenter = MPNowPlayingInfoCenter.default()

    func play() {
        musicPlayer.play()
        isPlaying = true
    }

    func pause() {
        musicPlayer.pause()
        isPlaying = false
    }

    func skipToNext() {
        musicPlayer.skipToNextItem()
    }

    func skipToPrevious() {
        musicPlayer.skipToPreviousItem()
    }

    func duckAudioForNavigationInstruction(duration: TimeInterval) {
        // AVAudioSession を使用して一時的に音量を下げる
        // duration 後に元の音量に戻す
    }

    private func updateNowPlayingInfo() {
        if let info = nowPlayingCenter.nowPlayingInfo,
           let title = info[MPMediaItemPropertyTitle] as? String {
            nowPlayingTitle = title
        }
    }
}
```

---

### Data Layer

#### FavoriteRepository

**Responsibility & Boundaries**
- **Primary Responsibility**: お気に入り地点のCRUD操作、SwiftDataによる永続化
- **Domain Boundary**: Data Layer - お気に入りデータアクセス
- **Data Ownership**: お気に入り地点の永続データ
- **Transaction Boundary**: 個別のCRUD操作（即座にコミット）

**Dependencies**
- **Inbound**: FavoritesViewModel
- **Outbound**: SwiftData (ModelContext)
- **External**: SwiftData Framework

**External Dependencies Investigation**:

**SwiftData Framework (watchOS 10+)**:
- **調査結果**: `@Model` マクロでモデル定義、`ModelContext` でデータ操作
- **クエリ**: `FetchDescriptor` で型安全なクエリ、ソート・フィルタをサポート
- **永続化**: 自動的にWatch内のSQLiteデータベースに保存
- **制約**: watchOS 10未満は非対応（要件として最新OS想定）
- **同期**: iCloudによる自動同期は設定次第で有効化可能（初期バージョンでは無効）

**Contract Definition**

```swift
protocol FavoriteRepositoryProtocol {
    func fetchAll() throws -> [FavoriteLocation]
    func save(_ favorite: FavoriteLocation) throws
    func delete(_ favorite: FavoriteLocation) throws
    func update(_ favorite: FavoriteLocation) throws
}

class FavoriteRepository: FavoriteRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() throws -> [FavoriteLocation] {
        let descriptor = FetchDescriptor<FavoriteLocation>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func save(_ favorite: FavoriteLocation) throws {
        modelContext.insert(favorite)
        try modelContext.save()
    }

    func delete(_ favorite: FavoriteLocation) throws {
        modelContext.delete(favorite)
        try modelContext.save()
    }

    func update(_ favorite: FavoriteLocation) throws {
        // SwiftDataは変更自動検出、saveのみで更新
        try modelContext.save()
    }
}
```

---

#### WatchConnectivityManager

**Responsibility & Boundaries**
- **Primary Responsibility**: iPhone-Watch間のメッセージング、GPS データ転送、接続状態管理
- **Domain Boundary**: Data Layer - デバイス間通信
- **Data Ownership**: 接続状態、送受信メッセージキュー
- **Transaction Boundary**: メッセージ単位

**Dependencies**
- **Inbound**: HybridLocationService
- **Outbound**: WatchConnectivity (WCSession)
- **External**: WatchConnectivity Framework

**Contract Definition**

```swift
protocol WatchConnectivityProtocol {
    var isPhoneReachable: Bool { get }
    var activationState: WCSessionActivationState { get }

    func activateSession()
    func sendMessage(_ message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void)
}

class WatchConnectivityManager: NSObject, WatchConnectivityProtocol, ObservableObject {
    @Published var isPhoneReachable: Bool = false

    private let session: WCSession

    var activationState: WCSessionActivationState {
        session.activationState
    }

    override init() {
        self.session = WCSession.default
        super.init()

        if WCSession.isSupported() {
            session.delegate = self
        }
    }

    func activateSession() {
        guard WCSession.isSupported() else { return }
        session.activate()
    }

    func sendMessage(_ message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        guard session.isReachable else {
            replyHandler(["error": "iPhone not reachable"])
            return
        }

        session.sendMessage(message, replyHandler: replyHandler) { error in
            replyHandler(["error": error.localizedDescription])
        }
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        isPhoneReachable = session.isReachable
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        isPhoneReachable = session.isReachable
    }
}
```

---

## Data Models

### Domain Model

**Core Concepts**:

**Aggregates**:
- **NavigationSession**: ナビゲーションの開始から終了までの一貫性境界。ルート、現在位置、進行状況を含む。
- **FavoriteCollection**: お気に入り地点のコレクション。個別のお気に入りは独立したエンティティ。

**Entities**:
- **Route**: 一意のID、ステップ、距離、所要時間を持つルート
- **FavoriteLocation**: 一意のID、名前、座標、作成日時を持つお気に入り地点

**Value Objects**:
- **Coordinate**: 緯度・経度の不変ペア
- **NavigationInstruction**: 指示テキスト、距離、操作タイプの不変オブジェクト
- **TransportType**: 移動方式（徒歩・自転車・車）の列挙型

**Domain Events**:
- **NavigationStarted**: ナビゲーション開始時
- **RouteDeviationDetected**: ルート逸脱検出時
- **DestinationArrived**: 目的地到着時
- **LocationSourceChanged**: GPS ソース切り替え時

**Business Rules & Invariants**:
- ルートは必ず1つ以上のステップを持つ
- お気に入りの名前は空文字列不可、最大50文字
- 速度は常に非負値（0 km/h以上）
- 位置精度は高→中→低の順で優先度付け

```mermaid
graph TB
    NavigationSession -->|contains| Route
    NavigationSession -->|tracks| CurrentLocation[Current Location]
    Route -->|consists of| Steps[Route Steps]
    Steps -->|has| Instruction[Navigation Instruction]

    FavoriteCollection -->|manages| FavoriteLocation
    FavoriteLocation -->|has| Coordinate

    HybridLocationService -->|provides| CurrentLocation
    HybridLocationService -->|switches| LocationSource[iPhone GPS / Watch GPS]
```

---

### Physical Data Model

#### SwiftData Models (Local Persistence)

**FavoriteLocation Model**:

```swift
import SwiftData
import CoreLocation

@Model
class FavoriteLocation {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var createdAt: Date

    init(name: String, coordinate: CLLocationCoordinate2D) {
        self.id = UUID()
        self.name = name
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.createdAt = Date()
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
```

**Storage Strategy**:
- SwiftDataの自動永続化（Watch内のSQLiteデータベース）
- インデックス: `id`（主キー）、`createdAt`（ソート用）
- 制約: `name` は空文字列不可

---

### Data Contracts & Integration

#### Location Data Transfer (WatchConnectivity)

**Request Schema**:
```json
{
  "action": "requestLocation",
  "timestamp": 1699012345
}
```

**Response Schema**:
```json
{
  "latitude": 35.6812,
  "longitude": 139.7671,
  "accuracy": 10.0,
  "timestamp": 1699012345
}
```

**Error Response**:
```json
{
  "error": "GPS unavailable"
}
```

**Versioning Strategy**: メッセージに `version` フィールドを追加し、将来的なスキーマ変更に対応

---

## Error Handling

### Error Strategy

エラーは3つのカテゴリに分類し、それぞれ適切な回復メカニズムを提供します：

1. **ユーザーエラー（4xx相当）**: 入力検証、権限不足、リソース未検出
2. **システムエラー（5xx相当）**: ネットワーク障害、GPS取得失敗、デバイス非対応
3. **ビジネスロジックエラー（422相当）**: ルート計算失敗、ルート逸脱検出

### Error Categories and Responses

#### User Errors

**Invalid Input**:
- **エラー**: 検索クエリが空文字列、お気に入り名が50文字超過
- **対応**: フィールドレベルのバリデーションエラー表示、入力ガイダンス
- **例**: "目的地を入力してください" / "名前は50文字以内で入力してください"

**Unauthorized**:
- **エラー**: 位置情報利用許可が未承認
- **対応**: 許可リクエストダイアログ表示、設定アプリへの誘導
- **例**: "位置情報の利用を許可してください。Watch設定 > プライバシー > 位置情報サービス"

**Not Found**:
- **エラー**: 検索結果が0件、お気に入りが削除済み
- **対応**: 空状態の表示、検索クエリの修正提案
- **例**: "該当する場所が見つかりませんでした。別のキーワードで検索してください"

#### System Errors

**Infrastructure Failures**:
- **エラー**: ネットワーク接続エラー（ルート計算API呼び出し失敗）
- **対応**: グレースフルデグラデーション - キャッシュされたルートを表示、再試行ボタン
- **例**: "ネットワークに接続できません。再試行してください"

**GPS Unavailable**:
- **エラー**: GPS信号が取得できない（屋内、GPS非搭載モデル）
- **対応**: エラーメッセージ表示、iPhone接続の提案
- **例**: "位置情報を取得できません。屋外に移動するか、iPhoneを接続してください"

**Timeout**:
- **エラー**: ルート計算タイムアウト（30秒）、iPhone GPS リクエストタイムアウト（5秒）
- **対応**: サーキットブレーカーパターン - 3回失敗でフォールバック、手動再試行
- **例**: "ルート計算に時間がかかっています。後でもう一度お試しください"

**Resource Exhaustion**:
- **エラー**: お気に入りが上限（100件）に到達
- **対応**: レート制限メッセージ、古いお気に入りの削除提案
- **例**: "お気に入りは最大100件まで登録できます。不要な項目を削除してください"

#### Business Logic Errors

**Route Calculation Failed**:
- **エラー**: 目的地までのルートが計算できない（道路なし、距離超過）
- **対応**: 条件説明と代替提案
- **例**: "この目的地までのルートを計算できません。移動方式を変更してみてください"

**Route Deviation**:
- **エラー**: ユーザーがルートから100m以上逸脱
- **対応**: 自動再ルート計算、確認なしで新ルート適用
- **例**: "ルートを再計算しています..." （通知は最小限）

**State Conflict**:
- **エラー**: ナビゲーション中に別のナビゲーション開始を試行
- **対応**: 状態遷移ガイダンス、現在のナビゲーション終了確認
- **例**: "現在のナビゲーションを終了してから新しいルートを開始してください"

---

### Error Flow Visualization

```mermaid
graph TB
    START[エラー発生] --> CLASSIFY{エラー分類}

    CLASSIFY -->|User Error| USER_HANDLE[ユーザー修正可能]
    CLASSIFY -->|System Error| SYSTEM_HANDLE[システム回復試行]
    CLASSIFY -->|Business Error| BUSINESS_HANDLE[ビジネスロジック処理]

    USER_HANDLE --> VALIDATION[フィールドエラー表示]
    USER_HANDLE --> AUTH[許可リクエスト]
    USER_HANDLE --> NOTFOUND[検索提案]

    SYSTEM_HANDLE --> RETRY{再試行可能?}
    RETRY -->|Yes| CIRCUIT[サーキットブレーカー]
    RETRY -->|No| FALLBACK[フォールバック処理]

    CIRCUIT -->|3回失敗| FALLBACK
    CIRCUIT -->|成功| RECOVER[回復]

    FALLBACK --> CACHE[キャッシュデータ使用]
    FALLBACK --> MANUAL[手動再試行提示]

    BUSINESS_HANDLE --> REROUTE[自動再ルート]
    BUSINESS_HANDLE --> ALTERNATIVE[代替案提示]

    VALIDATION --> LOG[エラーログ記録]
    AUTH --> LOG
    NOTFOUND --> LOG
    MANUAL --> LOG
    REROUTE --> LOG
    ALTERNATIVE --> LOG
```

---

### Monitoring

**Error Tracking**:
- すべてのエラーを `OSLog` で記録（カテゴリ別：user, system, business）
- クラッシュは自動的にCrashlytics/Sentryに送信（今後導入予定）

**Logging Strategy**:
```swift
import OSLog

extension Logger {
    static let navigation = Logger(subsystem: "com.compass.app", category: "navigation")
    static let location = Logger(subsystem: "com.compass.app", category: "location")
    static let favorites = Logger(subsystem: "com.compass.app", category: "favorites")
}

// 使用例
Logger.navigation.error("Route calculation failed: \(error.localizedDescription)")
Logger.location.info("GPS source switched to Watch GPS")
```

**Health Monitoring**:
- GPS精度の定期チェック（30秒ごと）
- ルート計算成功率のトラッキング
- Watch-iPhone接続安定性の監視

---

## Testing Strategy

### Unit Tests

**Core Functions/Modules**:
1. **NavigationViewModel.calculateBearing()**: 2地点間の方位角計算のテスト
   - 北方向（0度）、東方向（90度）、南方向（180度）、西方向（270度）の各ケース
   - 同一地点（0度を返す）、極地点での計算精度

2. **SpeedMonitorService.formatSpeed()**: 速度フォーマットのテスト
   - 移動方式別の単位変換（km/h, m/min）
   - 負値の処理（0に丸める）
   - 境界値（0, 極端に大きい値）

3. **HybridLocationService.determineLocationSource()**: GPS ソース選択ロジック
   - iPhone接続時はiPhone GPSを選択
   - iPhone未接続時はWatch GPSにフォールバック
   - GPS非搭載モデルでのエラー処理

4. **FavoriteRepository CRUD操作**: お気に入りの保存・削除・更新
   - 新規保存、重複ID防止
   - 削除後の一覧更新
   - 名前更新の反映

5. **RouteService.getCurrentInstruction()**: 現在位置から次の指示を取得
   - 直進、左折、右折、到着の各指示タイプ
   - 距離計算の精度
   - ルート終点での到着判定

### Integration Tests

**Cross-Component Flows**:
1. **お気に入り選択 → ルート計算 → ナビゲーション開始**: エンドツーエンドのナビゲーションフロー
   - FavoritesViewModel → RouteService → NavigationViewModel の連携
   - 各コンポーネントの状態遷移を検証

2. **GPS ソース切り替え**: iPhone接続 → Watch GPSへのフォールバック
   - WatchConnectivityManagerの接続状態変化
   - HybridLocationServiceの自動切り替え
   - 位置情報の継続的な取得を確認

3. **ルート逸脱検出 → 再ルート計算**: ナビゲーション中のルート再計算
   - NavigationViewModel.detectRouteDeviation()
   - RouteService.calculateRoutes() の再呼び出し
   - 新ルートの自動適用

4. **音楽再生中のナビゲーション指示**: 音量調整の統合
   - MusicControlService.duckAudioForNavigationInstruction()
   - NavigationViewModelからのトリガー
   - 音量復帰のタイミング

5. **複数ルート提案 → ユーザー選択 → ナビゲーション画面遷移**: UI フロー全体
   - RouteSelectionView → NavigationView の遷移
   - 選択されたルートの状態保持
   - 戻るボタンでの状態クリア

### E2E/UI Tests (XCUITest)

**Critical User Paths**:
1. **初回起動 → 位置情報許可 → メイン画面表示**: オンボーディングフロー
   - 許可ダイアログの自動承認（テスト環境）
   - メイン画面のお気に入り一覧表示を確認

2. **目的地検索 → ルート選択 → ナビゲーション開始 → 到着 → メイン画面復帰**: 完全なナビゲーションフロー
   - 検索UIへの入力
   - ルート選択タップ
   - ナビゲーション画面での矢印表示確認
   - 到着通知の表示
   - メイン画面への自動遷移

3. **お気に入り追加 → 編集 → 削除**: お気に入り管理フロー
   - 新規追加ボタンタップ
   - 名前入力と保存
   - 一覧での表示確認
   - スワイプ削除

4. **ナビゲーション中の音楽コントロール**: 音楽統合フロー
   - ナビゲーション画面での音楽コントロールボタン表示
   - 再生/一時停止ボタンのタップ
   - 曲名表示の確認

5. **ダークモード切り替え**: UI適応テスト
   - システム設定変更
   - アプリの配色自動更新
   - 矢印色とテキスト可読性の確認

### Performance/Load Tests

**Concurrency & High-Volume Operations**:
1. **リアルタイムGPS更新（1秒間隔）**: 位置情報の高頻度更新
   - 1秒ごとの位置更新を10分間継続
   - メモリリークの検出（Instruments - Leaks）
   - UI応答性の維持（60fps）

2. **複数ルート計算の並列実行**: 同時リクエスト処理
   - 3ルート同時計算のレスポンスタイム（<3秒）
   - MapKit APIのレート制限対応

3. **お気に入り100件登録時のリスト表示**: 大量データのレンダリング
   - スクロール性能（60fps維持）
   - 初期ロード時間（<1秒）

4. **長時間ナビゲーション（1時間）**: 連続動作の安定性
   - メモリ使用量の推移（リーク検出）
   - バッテリー消費率の測定
   - GPS精度の維持

---

## Security Considerations

### 位置情報プライバシー保護

**Threat**: 位置情報の不正アクセス、ログからの位置履歴漏洩

**Security Controls**:
- 位置情報は最小限の期間のみメモリに保持（ナビゲーション終了後は即座に破棄）
- ログには座標の生データではなく、抽象化されたイベント（"位置更新成功"）のみ記録
- お気に入りの座標はSwiftDataで暗号化ストレージに保存（デフォルトで有効）

**Compliance**: Apple Watch アプリのプライバシーガイドラインに準拠、位置情報の利用目的を明示

**Implementation**:
```swift
// 位置情報の一時保持のみ、永続化しない
class NavigationViewModel {
    private var currentLocation: CLLocation? // ナビゲーション中のみ保持

    func stopNavigation() {
        currentLocation = nil // 明示的に破棄
        // ログには座標を含めない
        Logger.navigation.info("Navigation stopped")
    }
}
```

---

### WatchConnectivity通信のセキュリティ

**Threat**: Watch-iPhone間の通信の傍受、中間者攻撃

**Security Controls**:
- WatchConnectivityはBluetooth LE経由で暗号化通信（Appleのペアリング機構に依存）
- メッセージペイロードに機密データを含めない（位置情報のみ、認証トークン等は送信しない）
- タイムアウト設定による不正リクエストの防止

**Implementation**:
```swift
// タイムスタンプによる古いメッセージの拒否
func sendMessage(_ message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
    var payload = message
    payload["timestamp"] = Date().timeIntervalSince1970

    session.sendMessage(payload, replyHandler: { reply in
        // レスポンスのタイムスタンプ検証
        if let timestamp = reply["timestamp"] as? TimeInterval,
           Date().timeIntervalSince1970 - timestamp < 5.0 {
            replyHandler(reply)
        }
    })
}
```

---

### お気に入りデータの保護

**Threat**: デバイス紛失時のお気に入り地点（自宅・職場等）の漏洩

**Security Controls**:
- SwiftDataのデフォルト暗号化ストレージを使用（デバイスロック時に保護）
- バックアップ時の暗号化（iCloud/iTunes バックアップで自動）
- デバイスパスコード必須（アプリ起動条件として推奨）

**Compliance**: GDPR（個人を特定可能な位置情報）、Apple App Store Review Guidelinesのプライバシー要件

---

## Performance & Scalability

### Target Metrics

**Response Time**:
- ルート計算: <3秒（3ルート提案）
- 位置更新: <100ms（UIへの反映まで）
- お気に入り読み込み: <500ms（100件時）

**Throughput**:
- GPS更新頻度: 1秒間隔（標準）、ナビゲーション中は連続
- 音楽コントロール応答: <200ms（タップからシステム反映まで）

**Resource Limits**:
- メモリ使用量: <50MB（ナビゲーション実行中）
- バッテリー消費: 1時間ナビゲーションで<15%消費

---

### Scaling Approaches

**Horizontal Scaling**: 該当なし（Watch単独アプリ、サーバーレス）

**Vertical Scaling**:
- SwiftUIのレンダリング最適化（LazyVStack使用、不要な再描画の削減）
- 位置情報の更新頻度調整（静止時は10秒間隔に緩和）

---

### Caching Strategies

**Route Caching**:
- 計算済みルートをメモリキャッシュ（最大3ルート、ナビゲーション終了まで保持）
- ルート逸脱時の再計算結果もキャッシュ（次回の再逸脱に備える）

**Location Caching**:
- GPS位置情報は1秒間隔で更新、中間値は補間（バッテリー節約）
- iPhone GPSが利用不可時、最後の既知位置を5秒間保持

**Map Tile Caching**:
- MapKitの自動キャッシュ機構を利用（オフライン対応は初期バージョン外）

---

### Optimization Techniques

**Lazy Loading**:
- お気に入り一覧はLazyVStackで必要な行のみレンダリング
- MapViewは画面外では非アクティブ化

**Background Processing**:
- ルート計算はバックグラウンドスレッド（async/await）
- GPS更新のコールバック処理は非同期

**Resource Pooling**:
- CLLocationManagerインスタンスをシングルトン化（複数生成を防止）
- WCSessionも単一インスタンス

---

これで技術設計ドキュメントが完成しました。次のステップとして、`/kiro:spec-tasks apple-watch-navigation -y` を実行して実装タスクを生成してください。
