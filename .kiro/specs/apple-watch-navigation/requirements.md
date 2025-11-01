# Requirements Document

## Introduction

本ドキュメントは、Apple Watch専用ナビゲーションアプリ「Compass」の要件を定義します。このアプリは、Apple Watch上で視覚的に分かりやすいナビゲーション体験を提供し、モダンな矢印デザインで方向を示し、ユーザーが目的地に到達するまでの道案内を行います。iPhone連携による高精度測位とWatch単独動作の両方をサポートし、様々な移動手段（徒歩、自転車、車）に対応します。

**ビジネス価値**: Apple Watchの小さな画面でも一目で進行方向が分かる直感的なUIにより、スマートフォンを取り出すことなく安全にナビゲーションを利用できます。

---

## Requirements

### Requirement 1: ビジュアルナビゲーション表示

**Objective:** ユーザーとして、Apple Watchの小さな画面でも一目で進行方向が分かるよう、大きくモダンなデザインの矢印で方向指示が表示されることを望む。これにより、スマートフォンを見ることなく安全にナビゲーションを利用できる。

#### Acceptance Criteria

1. WHEN ナビゲーションが開始されている THEN アプリ SHALL 画面中央に大きな矢印を表示する
2. WHEN ユーザーが進行方向を変更する必要がある THEN 矢印 SHALL リアルタイムで回転して正しい方向を指し示す
3. WHEN 曲がる地点に近づいた THEN アプリ SHALL 曲がる場所までの距離を表示する
4. WHERE 次の曲がり角まで50メートル以内 THE アプリ SHALL 「まもなく右折」などの文字情報を表示する
5. WHEN 直進が続く場合 THEN 矢印 SHALL 上向きの状態を保持する
6. WHEN 目的地に到着した THEN アプリ SHALL 到着通知を表示し、ナビゲーションを終了する

---

### Requirement 2: 経路検索とルート選択

**Objective:** ユーザーとして、目的地を検索し、複数の推奨ルートから選択できることを望む。これにより、自分の移動手段や好みに合わせた最適な経路を選択できる。

#### Acceptance Criteria

1. WHEN ユーザーが目的地を検索する THEN アプリ SHALL 検索インターフェースを表示する
2. WHEN 目的地が入力された THEN アプリ SHALL 複数の候補ルート（最大3つ）を提案する
3. WHEN ルートが提案された THEN 各ルート SHALL 予想所要時間と距離を表示する
4. WHEN ユーザーが移動方式を選択する THEN アプリ SHALL 徒歩、自転車、車の選択肢を提供する
5. IF 移動方式が選択された THEN アプリ SHALL その方式に最適化されたルートを計算する
6. WHEN ユーザーがルートを選択する THEN アプリ SHALL ナビゲーション画面に遷移する
7. WHEN ナビゲーションが終了する THEN アプリ SHALL 検索画面に戻る

---

### Requirement 3: お気に入り機能

**Objective:** ユーザーとして、頻繁に訪れる場所をお気に入りとして登録できることを望む。これにより、毎回検索せずに素早くナビゲーションを開始できる。

#### Acceptance Criteria

1. WHEN ユーザーがメイン画面を開く THEN アプリ SHALL お気に入り一覧を表示する
2. WHEN ユーザーが新しい場所をお気に入りに追加する THEN アプリ SHALL その場所を保存し、一覧に表示する
3. WHEN お気に入りから場所が選択された THEN アプリ SHALL 即座にルート選択画面を表示する
4. WHEN ユーザーがお気に入りを編集する THEN アプリ SHALL 名前の変更と削除の機能を提供する
5. IF お気に入りが10件以上存在する THEN アプリ SHALL スクロール可能なリストとして表示する

---

### Requirement 4: 速度表示

**Objective:** ユーザーとして、ナビゲーション中に現在の移動速度を確認できることを望む。これにより、ペース配分や制限速度の確認ができる。

#### Acceptance Criteria

1. WHILE ナビゲーションが実行中 THE アプリ SHALL 現在の速度をリアルタイムで表示する
2. WHEN 速度が更新される THEN 表示 SHALL 1秒ごとに更新される
3. IF 移動方式が車の場合 THEN 速度 SHALL km/h単位で表示される
4. IF 移動方式が徒歩または自転車の場合 THEN 速度 SHALL km/hまたはm/min単位で表示される
5. WHEN ユーザーが停止している THEN 速度表示 SHALL 「0 km/h」を表示する

---

### Requirement 5: 音楽再生統合

**Objective:** ユーザーとして、ナビゲーション中に音楽を再生・コントロールできることを望む。これにより、アプリを切り替えることなく快適にナビゲーションを利用できる。

#### Acceptance Criteria

1. WHEN ナビゲーション画面が表示されている THEN アプリ SHALL 音楽コントロールボタンを表示する
2. WHEN ユーザーが再生ボタンをタップする THEN Apple Watch SHALL 音楽の再生を開始または停止する
3. WHEN 音楽が再生中 THEN アプリ SHALL 現在の曲名を表示する
4. WHEN ユーザーがスキップボタンをタップする THEN Apple Watch SHALL 次の曲または前の曲にスキップする
5. WHERE ナビゲーション指示が発生した THE 音楽の音量 SHALL 一時的に下がり、音声案内が聞こえるようにする

---

### Requirement 6: GPS測位とiPhone連携

**Objective:** ユーザーとして、iPhoneが近くにある場合は高精度なGPSを利用し、ない場合でもWatch単独で位置情報を取得できることを望む。これにより、様々な状況でナビゲーションを利用できる。

#### Acceptance Criteria

1. WHEN iPhoneがペアリングされており、Bluetooth範囲内にある THEN アプリ SHALL iPhoneのGPSデータを優先的に使用する
2. WHEN iPhoneが範囲外または未接続 AND Apple WatchがWi-Fiまたはセルラー接続されている THEN アプリ SHALL Watch内蔵のGPSを使用する
3. IF Apple WatchがGPS非搭載モデルの場合 AND iPhoneが利用できない THEN アプリ SHALL 位置情報が取得できない旨のエラーメッセージを表示する
4. WHILE 位置情報が取得されている THE アプリ SHALL 位置精度インジケーターを表示する
5. WHEN GPS信号が弱い THEN アプリ SHALL 警告アイコンを表示する
6. WHEN 位置情報の取得方法が切り替わる THEN アプリ SHALL 通知なしでシームレスに切り替える

---

### Requirement 7: ナビゲーションフロー管理

**Objective:** ユーザーとして、検索からナビゲーション開始、終了まで、スムーズな画面遷移で操作できることを望む。これにより、迷うことなく直感的にアプリを使用できる。

#### Acceptance Criteria

1. WHEN アプリが起動する THEN 初期画面 SHALL メイン画面（検索 + お気に入り）を表示する
2. WHEN 目的地が検索される THEN アプリ SHALL ルート選択画面に遷移する
3. WHEN ルートと移動方式が選択される THEN アプリ SHALL ナビゲーション画面に遷移する
4. WHEN ナビゲーションが終了する THEN アプリ SHALL メイン画面に戻る
5. WHEN ユーザーがナビゲーション中にキャンセルする THEN アプリ SHALL 確認ダイアログを表示し、承認後にメイン画面に戻る
6. IF ユーザーがルートから大きく逸脱した THEN アプリ SHALL 自動的に再ルート計算を実行する

---

### Requirement 8: ユーザーインターフェース設計原則

**Objective:** 開発チームとして、Apple Watchの小画面に最適化されたモダンで見やすいUIを実装することを望む。これにより、優れたユーザー体験を提供できる。

#### Acceptance Criteria

1. WHERE 全ての画面 THE デザイン SHALL Apple Watch Human Interface Guidelinesに準拠する
2. WHEN テキストが表示される THEN フォントサイズ SHALL 最小14pt以上とする
3. WHEN タップ可能な要素が表示される THEN タッチターゲット SHALL 最小44x44ptのサイズを確保する
4. WHILE ナビゲーション実行中 THE 画面 SHALL 常時点灯モードをサポートする
5. WHEN 重要な情報が表示される THEN 色だけでなく、アイコンやテキストでも情報を伝える
6. IF ダークモードが有効 THEN アプリ SHALL ダークモード対応の配色を使用する

---

## Project Description (Original Input)

# 作りたいアプリの概要
* Apple Watch上で視覚的に確認しやすいナビアプリを開発したい。見やすくてモダンなデザインの矢印で方向を指し、どの方向に進めばいいのかわかりやすく示す。またそのほかの情報として曲がる場所の提示や音楽の再生などもできるといいなと思っている。
* マップ検索→複数のルートを提案、方式(車、自転車、歩きなのかなど)を選ぶ→ナビゲーション開始→終了したら元の画面に戻る
* お気に入り機能とかあればいいな。
* スピードとかも表示して欲しい。
* スマホがある場合は、スマホのGPSを活用して高精度に、ない場合はWatch自身のみでも動作するようにしたい。(Wifi or セルラー環境において)
