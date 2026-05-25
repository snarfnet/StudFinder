import Foundation

enum L {
    // MARK: - Tabs
    static let tabScan = String(localized: "tab_scan", defaultValue: "スキャン")
    static let tabHistory = String(localized: "tab_history", defaultValue: "履歴")
    static let tabGuide = String(localized: "tab_guide", defaultValue: "ガイド")

    // MARK: - Scan
    static let appTitle = String(localized: "app_title", defaultValue: "スタッドファインダー")
    static let appSubtitle = String(localized: "app_subtitle", defaultValue: "間柱検出器")
    static let tapToStart = String(localized: "tap_to_start", defaultValue: "タップしてスキャン開始")
    static let listening = String(localized: "listening", defaultValue: "壁をノックしてください")
    static let knockDetected = String(localized: "knock_detected", defaultValue: "ノック検出！")
    static let stopScan = String(localized: "stop_scan", defaultValue: "スキャン停止")

    // MARK: - Materials
    static let hollow = String(localized: "hollow", defaultValue: "空洞")
    static let stud = String(localized: "stud", defaultValue: "間柱")
    static let solid = String(localized: "solid", defaultValue: "コンクリート")
    static let unknown = String(localized: "unknown", defaultValue: "不明")

    // MARK: - Result
    static let confidence = String(localized: "confidence", defaultValue: "確信度")
    static let peakFreq = String(localized: "peak_freq", defaultValue: "ピーク周波数")
    static let decayRate = String(localized: "decay_rate", defaultValue: "減衰率")
    static let spectralCentroid = String(localized: "spectral_centroid", defaultValue: "スペクトル重心")
    static let rmsLevel = String(localized: "rms_level", defaultValue: "音圧")
    static let acousticParams = String(localized: "acoustic_params", defaultValue: "音響パラメータ")

    // MARK: - History
    static let noRecords = String(localized: "no_records", defaultValue: "まだ記録がありません")
    static let noRecordsHint = String(localized: "no_records_hint", defaultValue: "壁をノックすると結果がここに表示されます")
    static let scanHistory = String(localized: "scan_history", defaultValue: "スキャン履歴")
    static let clearHistory = String(localized: "clear_history", defaultValue: "履歴をクリア")

    // MARK: - Guide
    static let howToUse = String(localized: "how_to_use", defaultValue: "使い方")
    static let step1Title = String(localized: "step1_title", defaultValue: "スキャンを開始")
    static let step1Desc = String(localized: "step1_desc", defaultValue: "中央のボタンをタップしてマイクを起動します")
    static let step2Title = String(localized: "step2_title", defaultValue: "壁をノック")
    static let step2Desc = String(localized: "step2_desc", defaultValue: "iPhoneを壁に近づけ、指の関節で壁を叩きます。均一な力で2〜3回ノックしてください")
    static let step3Title = String(localized: "step3_title", defaultValue: "結果を確認")
    static let step3Desc = String(localized: "step3_desc", defaultValue: "音響分析の結果がリアルタイムで表示されます。間柱の位置を特定するには、壁に沿って30cm間隔でノックしてください")

    static let principleTitle = String(localized: "principle_title", defaultValue: "検出原理")
    static let principleDesc = String(localized: "principle_desc", defaultValue: "壁をノックした音のFFTスペクトル解析・減衰率・スペクトル重心から内部構造を推定します。空洞部は高周波で速い減衰、間柱部は中周波で鈍い音、コンクリートは低周波で遅い減衰という特性があります。")

    static let tipsTitle = String(localized: "tips_title", defaultValue: "精度を上げるコツ")
    static let tip1 = String(localized: "tip1", defaultValue: "静かな環境で使用する")
    static let tip2 = String(localized: "tip2", defaultValue: "指の関節で一定の力でノックする")
    static let tip3 = String(localized: "tip3", defaultValue: "iPhoneのマイクを壁面に近づける")
    static let tip4 = String(localized: "tip4", defaultValue: "同じ壁で複数箇所を比較する")

    static let disclaimer = String(localized: "disclaimer", defaultValue: "本アプリは参考ツールです。壁の施工や配線作業の前に、専門の間柱センサーや専門家による確認を行ってください。")

    // MARK: - Errors
    static let micError = String(localized: "mic_error", defaultValue: "マイクの初期化に失敗しました")
    static let micDenied = String(localized: "mic_denied", defaultValue: "マイクへのアクセスが拒否されました。設定から許可してください")
}
