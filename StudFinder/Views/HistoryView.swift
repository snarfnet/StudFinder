import SwiftUI

struct HistoryView: View {
    @Bindable var analyzer: KnockAnalyzer

    var body: some View {
        NavigationStack {
            Group {
                if analyzer.results.isEmpty {
                    ContentUnavailableView {
                        Label(L.noRecords, systemImage: "waveform.slash")
                    } description: {
                        Text(L.noRecordsHint)
                    }
                } else {
                    List {
                        ForEach(analyzer.results) { result in
                            resultRow(result)
                        }
                    }
                }
            }
            .navigationTitle(L.scanHistory)
        }
    }

    private func resultRow(_ result: KnockResult) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(materialColor(result.material))
                .frame(width: 12, height: 12)

            VStack(alignment: .leading, spacing: 2) {
                Text(result.material.labelJA)
                    .font(.headline)
                Text(result.timestamp, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(result.confidence))%")
                    .font(.system(.body, design: .monospaced).bold())
                Text(String(format: "%.0f Hz", result.peakFrequency))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func materialColor(_ m: WallMaterial) -> Color {
        switch m {
        case .hollow: return .blue
        case .stud: return .orange
        case .solid: return .gray
        case .unknown: return .secondary
        }
    }
}
