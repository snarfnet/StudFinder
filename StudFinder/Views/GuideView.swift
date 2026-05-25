import SwiftUI

struct GuideView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // How to use
                    sectionHeader(L.howToUse, icon: "hand.tap")

                    stepCard(1, title: L.step1Title, desc: L.step1Desc, icon: "power.circle")
                    stepCard(2, title: L.step2Title, desc: L.step2Desc, icon: "hand.raised")
                    stepCard(3, title: L.step3Title, desc: L.step3Desc, icon: "chart.bar.xaxis")

                    Divider()

                    // Detection principle
                    sectionHeader(L.principleTitle, icon: "waveform.path.ecg")

                    Text(L.principleDesc)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)

                    // Material comparison
                    materialComparisonCard

                    Divider()

                    // Tips
                    sectionHeader(L.tipsTitle, icon: "lightbulb")

                    VStack(alignment: .leading, spacing: 8) {
                        tipRow(L.tip1)
                        tipRow(L.tip2)
                        tipRow(L.tip3)
                        tipRow(L.tip4)
                    }
                    .padding(.horizontal)

                    Divider()

                    // Disclaimer
                    Text(L.disclaimer)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                }
                .padding(.top, 8)
            }
            .navigationTitle(L.tabGuide)
        }
    }

    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(.orange)
            Text(title)
                .font(.title3.bold())
        }
        .padding(.horizontal)
    }

    private func stepCard(_ number: Int, title: String, desc: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(.orange)
                    .frame(width: 36, height: 36)
                Text("\(number)")
                    .font(.headline)
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(desc)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
    }

    private var materialComparisonCard: some View {
        VStack(spacing: 0) {
            materialRow(L.hollow, freq: "> 800 Hz", decay: "Fast", color: .blue)
            Divider()
            materialRow(L.stud, freq: "400-800 Hz", decay: "Moderate", color: .orange)
            Divider()
            materialRow(L.solid, freq: "< 400 Hz", decay: "Slow", color: .gray)
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }

    private func materialRow(_ name: String, freq: String, decay: String, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(name).font(.subheadline.bold())
            Spacer()
            Text(freq).font(.system(.caption, design: .monospaced))
            Text("/ \(decay)").font(.caption).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func tipRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .font(.subheadline)
            Text(text)
                .font(.subheadline)
        }
    }
}
