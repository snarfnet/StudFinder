import SwiftUI

struct ContentView: View {
    @State private var analyzer = KnockAnalyzer()

    var body: some View {
        TabView {
            ScanView(analyzer: analyzer)
                .tabItem {
                    Label(L.tabScan, systemImage: "waveform.badge.magnifyingglass")
                }
            HistoryView(analyzer: analyzer)
                .tabItem {
                    Label(L.tabHistory, systemImage: "list.bullet.clipboard")
                }
            GuideView()
                .tabItem {
                    Label(L.tabGuide, systemImage: "questionmark.circle")
                }
        }
        .tint(.orange)
    }
}
