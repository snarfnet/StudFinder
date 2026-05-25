import AVFoundation
import Accelerate
import Observation

enum ScanState {
    case idle, listening, detected, error(String)
}

enum WallMaterial: String {
    case hollow, stud, solid, unknown

    var labelJA: String {
        switch self {
        case .hollow: return L.hollow
        case .stud: return L.stud
        case .solid: return L.solid
        case .unknown: return L.unknown
        }
    }

    var labelEN: String {
        switch self {
        case .hollow: return "Hollow"
        case .stud: return "Stud"
        case .solid: return "Solid"
        case .unknown: return "Unknown"
        }
    }
}

struct KnockResult: Identifiable {
    let id = UUID()
    let material: WallMaterial
    let confidence: Double       // 0-100
    let peakFrequency: Double    // Hz
    let decayRate: Double        // dB/s
    let spectralCentroid: Double // Hz
    let rmsLevel: Double         // dB
    let timestamp: Date
}

@Observable
final class KnockAnalyzer {
    var state: ScanState = .idle
    var currentLevel: Float = 0
    var lastResult: KnockResult?
    var results: [KnockResult] = []

    private var engine: AVAudioEngine?
    private var isMonitoring = false
    private let sampleRate: Double = 44100
    private let bufferSize: AVAudioFrameCount = 4096
    private var knockBuffer: [Float] = []
    private let knockThreshold: Float = 0.15
    private var lastKnockTime: Date = .distantPast
    private let knockCooldown: TimeInterval = 0.3

    func startListening() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement)
            try session.setActive(true)
        } catch {
            state = .error(L.micError)
            return
        }

        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                if granted {
                    self?.setupEngine()
                } else {
                    self?.state = .error(L.micDenied)
                }
            }
        }
    }

    func stopListening() {
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        engine = nil
        isMonitoring = false
        state = .idle
    }

    private func setupEngine() {
        let eng = AVAudioEngine()
        let input = eng.inputNode
        let format = input.outputFormat(forBus: 0)

        input.installTap(onBus: 0, bufferSize: bufferSize, format: format) { [weak self] buffer, _ in
            self?.processBuffer(buffer)
        }

        do {
            try eng.start()
            engine = eng
            isMonitoring = true
            state = .listening
        } catch {
            state = .error(L.micError)
        }
    }

    private func processBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let data = buffer.floatChannelData?[0] else { return }
        let count = Int(buffer.frameLength)
        let samples = Array(UnsafeBufferPointer(start: data, count: count))

        // RMS level
        var rms: Float = 0
        vDSP_rmsqv(samples, 1, &rms, vDSP_Length(count))

        DispatchQueue.main.async {
            self.currentLevel = rms
        }

        // Knock detection via threshold
        if rms > knockThreshold {
            let now = Date()
            guard now.timeIntervalSince(lastKnockTime) > knockCooldown else { return }
            lastKnockTime = now

            // Capture extended buffer for analysis
            knockBuffer = samples
            analyzeKnock(samples: samples, sampleRate: Float(buffer.format.sampleRate))
        }
    }

    private func analyzeKnock(samples: [Float], sampleRate: Float) {
        let count = samples.count
        guard count > 0 else { return }

        // 1. RMS in dB
        var rms: Float = 0
        vDSP_rmsqv(samples, 1, &rms, vDSP_Length(count))
        let rmsDB = 20 * log10(max(rms, 1e-10))

        // 2. FFT - spectral analysis
        let log2n = vDSP_Length(log2(Float(count)))
        let fftSize = Int(1 << log2n)
        guard let fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else { return }

        var realPart = [Float](samples.prefix(fftSize))
        var imagPart = [Float](repeating: 0, count: fftSize)
        var splitComplex = DSPSplitComplex(realp: &realPart, imagp: &imagPart)

        // Apply Hanning window
        var window = [Float](repeating: 0, count: fftSize)
        vDSP_hann_window(&window, vDSP_Length(fftSize), Int32(vDSP_HANN_NORM))
        vDSP_vmul(realPart, 1, window, 1, &realPart, 1, vDSP_Length(fftSize))

        vDSP_fft_zip(fftSetup, &splitComplex, 1, log2n, FFTDirection(FFT_FORWARD))

        // Magnitude spectrum
        let halfSize = fftSize / 2
        var magnitudes = [Float](repeating: 0, count: halfSize)
        vDSP_zvabs(&splitComplex, 1, &magnitudes, 1, vDSP_Length(halfSize))

        // 3. Peak frequency
        var maxVal: Float = 0
        var maxIdx: vDSP_Length = 0
        vDSP_maxvi(magnitudes, 1, &maxVal, &maxIdx, vDSP_Length(halfSize))
        let peakFreq = Double(maxIdx) * Double(sampleRate) / Double(fftSize)

        // 4. Spectral centroid
        var freqBins = [Float](repeating: 0, count: halfSize)
        for i in 0..<halfSize {
            freqBins[i] = Float(i) * sampleRate / Float(fftSize)
        }
        var weighted = [Float](repeating: 0, count: halfSize)
        vDSP_vmul(magnitudes, 1, freqBins, 1, &weighted, 1, vDSP_Length(halfSize))
        var sumWeighted: Float = 0
        var sumMag: Float = 0
        vDSP_sve(weighted, 1, &sumWeighted, vDSP_Length(halfSize))
        vDSP_sve(magnitudes, 1, &sumMag, vDSP_Length(halfSize))
        let centroid = sumMag > 0 ? Double(sumWeighted / sumMag) : 0

        // 5. Decay rate - compare first half vs second half energy
        let halfCount = count / 2
        var rmsFirst: Float = 0
        var rmsSecond: Float = 0
        vDSP_rmsqv(samples, 1, &rmsFirst, vDSP_Length(halfCount))
        let secondHalf = Array(samples[halfCount...])
        vDSP_rmsqv(secondHalf, 1, &rmsSecond, vDSP_Length(halfCount))
        let dbFirst = 20 * log10(max(rmsFirst, 1e-10))
        let dbSecond = 20 * log10(max(rmsSecond, 1e-10))
        let duration = Double(count) / Double(sampleRate)
        let decayRate = Double(dbFirst - dbSecond) / (duration / 2)

        vDSP_destroy_fftsetup(fftSetup)

        // 6. Classification
        // Hollow: high freq, fast decay, high centroid
        // Stud: mid freq, moderate decay, lower centroid
        // Solid: low freq, slow decay, low centroid
        let material = classify(peakFreq: peakFreq, decayRate: decayRate, centroid: centroid)

        let result = KnockResult(
            material: material.0,
            confidence: material.1,
            peakFrequency: peakFreq,
            decayRate: decayRate,
            spectralCentroid: centroid,
            rmsLevel: Double(rmsDB),
            timestamp: Date()
        )

        DispatchQueue.main.async {
            self.lastResult = result
            self.results.insert(result, at: 0)
            if self.results.count > 50 { self.results.removeLast() }
            self.state = .detected
        }
    }

    private func classify(peakFreq: Double, decayRate: Double, centroid: Double) -> (WallMaterial, Double) {
        // Scoring system based on acoustic properties
        // Hollow cavities resonate at higher frequencies with faster decay
        // Studs produce a duller, shorter sound with moderate characteristics
        // Solid walls have low frequency, slow decay

        var hollowScore: Double = 0
        var studScore: Double = 0
        var solidScore: Double = 0

        // Peak frequency analysis
        if peakFreq > 800 {
            hollowScore += 3
        } else if peakFreq > 400 {
            studScore += 3
        } else {
            solidScore += 3
        }

        // Decay rate analysis (dB/s)
        if decayRate > 60 {
            hollowScore += 2
        } else if decayRate > 30 {
            studScore += 2
        } else {
            solidScore += 2
        }

        // Spectral centroid
        if centroid > 1500 {
            hollowScore += 2
        } else if centroid > 700 {
            studScore += 2
        } else {
            solidScore += 2
        }

        let total = hollowScore + studScore + solidScore
        let maxScore = max(hollowScore, studScore, solidScore)
        let confidence = min((maxScore / total) * 100, 95)

        if hollowScore >= studScore && hollowScore >= solidScore {
            return (.hollow, confidence)
        } else if studScore >= hollowScore && studScore >= solidScore {
            return (.stud, confidence)
        } else {
            return (.solid, confidence)
        }
    }
}
