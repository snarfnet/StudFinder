import SwiftUI

struct ScanView: View {
    @Bindable var analyzer: KnockAnalyzer

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 24) {
                    levelMeter
                    scanButton
                    statusText

                    if let result = analyzer.lastResult {
                        resultCard(result)
                    }

                    Spacer()
                }
                .padding(.top, 20)
            }
            .navigationTitle(L.appTitle)
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Level Meter
    private var levelMeter: some View {
        HStack(spacing: 2) {
            ForEach(0..<30, id: \.self) { i in
                let threshold = Float(i) / 30.0
                RoundedRectangle(cornerRadius: 2)
                    .fill(barColor(index: i))
                    .frame(width: 8, height: 32)
                    .opacity(analyzer.currentLevel * 5 > threshold ? 1 : 0.15)
            }
        }
        .padding(.horizontal)
    }

    private func barColor(index: Int) -> Color {
        if index < 15 { return .green }
        if index < 22 { return .yellow }
        return .red
    }

    // MARK: - Scan Button
    private var scanButton: some View {
        Button {
            switch analyzer.state {
            case .idle, .detected, .error:
                analyzer.startListening()
            case .listening:
                analyzer.stopListening()
            }
        } label: {
            ZStack {
                if case .listening = analyzer.state {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                            .frame(width: 180 + CGFloat(i) * 30)
                            .scaleEffect(CGFloat(analyzer.currentLevel) * 3 + 1)
                            .animation(.easeOut(duration: 0.1), value: analyzer.currentLevel)
                    }
                }

                Circle()
                    .fill(
                        isListening
                        ? LinearGradient(colors: [.red, .orange], startPoint: .top, endPoint: .bottom)
                        : LinearGradient(colors: [.orange, .yellow], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 160, height: 160)
                    .shadow(color: isListening ? .red.opacity(0.4) : .orange.opacity(0.4), radius: 20)

                VStack(spacing: 4) {
                    Image(systemName: isListening ? "stop.fill" : "hand.tap.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.white)
                    Text(isListening ? L.stopScan : L.tabScan)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var isListening: Bool {
        if case .listening = analyzer.state { return true }
        return false
    }

    // MARK: - Status
    private var statusText: some View {
        Group {
            switch analyzer.state {
            case .idle:
                Text(L.tapToStart)
                    .foregroundStyle(.secondary)
            case .listening:
                HStack(spacing: 8) {
                    Circle().fill(.red).frame(width: 8, height: 8)
                    Text(L.listening)
                }
                .foregroundStyle(.primary)
            case .detected:
                Text(L.knockDetected)
                    .foregroundStyle(.orange)
                    .fontWeight(.bold)
            case .error(let msg):
                Text(msg)
                    .foregroundStyle(.red)
            }
        }
        .font(.subheadline)
    }

    // MARK: - Result Card
    private func resultCard(_ result: KnockResult) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: materialIcon(result.material))
                    .font(.title)
                    .foregroundStyle(materialColor(result.material))
                VStack(alignment: .leading) {
                    Text(result.material.labelJA)
                        .font(.title2.bold())
                        .foregroundStyle(materialColor(result.material))
                    Text("\(L.confidence): \(Int(result.confidence))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Color(.systemGray4), lineWidth: 6)
                        .frame(width: 56, height: 56)
                    Circle()
                        .trim(from: 0, to: result.confidence / 100)
                        .stroke(materialColor(result.material), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 56, height: 56)
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(result.confidence))")
                        .font(.system(.body, design: .monospaced).bold())
                }
            }

            Divider()

            Text(L.acousticParams)
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            paramRow(L.peakFreq, String(format: "%.0f Hz", result.peakFrequency))
            paramRow(L.decayRate, String(format: "%.1f dB/s", result.decayRate))
            paramRow(L.spectralCentroid, String(format: "%.0f Hz", result.spectralCentroid))
            paramRow(L.rmsLevel, String(format: "%.1f dB", result.rmsLevel))
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private func paramRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.system(.caption, design: .monospaced)).fontWeight(.semibold)
        }
    }

    private func materialIcon(_ m: WallMaterial) -> String {
        switch m {
        case .hollow: return "rectangle.dashed"
        case .stud: return "line.3.horizontal"
        case .solid: return "square.fill"
        case .unknown: return "questionmark.square"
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
