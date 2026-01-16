import AVFoundation
import Foundation

class AudioRecorder {
    private var audioRecorder: AVAudioRecorder?
    private var timer: Timer?
    var onVolumeUpdate: ((Float) -> Void)?
    
    func startRecording() -> URL? {
        // ... (省略之前的代码) ...
        
        do {
            let documentsPath = FileManager.default.temporaryDirectory
            let recordingURL = documentsPath.appendingPathComponent(UUID().uuidString + ".wav")
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 16000.0,
                AVNumberOfChannelsKey: 1,
                AVLinearPCMBitDepthKey: 16,
                AVLinearPCMIsFloatKey: false,
                AVLinearPCMIsBigEndianKey: false,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            audioRecorder = try AVAudioRecorder(url: recordingURL, settings: settings)
            audioRecorder?.isMeteringEnabled = true // 开启计量
            audioRecorder?.record()
            
            startMetering()
            
            return recordingURL
        } catch {
            print("录音失败: \(error)")
            return nil
        }
    }
    
    func stopRecording() {
        timer?.invalidate()
        timer = nil
        audioRecorder?.stop()
        audioRecorder = nil
    }
    
    private func startMetering() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self, let recorder = self.audioRecorder else { return }
            recorder.updateMeters()
            let power = recorder.averagePower(forChannel: 0) // -160 to 0
            
            // 简单的线性转换: -60dB 到 0dB 映射为 0.0 到 1.0
            let minDb: Float = -60.0
            let volume = max(0.0, (power - minDb) / abs(minDb))
            
            DispatchQueue.main.async {
                self.onVolumeUpdate?(volume)
            }
        }
    }
}
