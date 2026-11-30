import ReplayKit
import AVFoundation
import CoreImage

final class BroadcastUploadHandler: RPBroadcastSampleHandler {
    private let analyzer = FrameAnalyzer()
    private var frameCount = 0

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        SharedStore.append(AnalysisEvent(kind: "capture", value: "ReplayKit capture started"))
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }
        frameCount += 1
        // Analyze at 5 FPS initially. This keeps the extension responsive and leaves room for a Core ML model.
        guard frameCount % 6 == 0 else { return }
        if let event = analyzer.analyze(sampleBuffer: sampleBuffer) {
            SharedStore.append(event)
        }
    }

    override func broadcastFinished() {
        SharedStore.append(AnalysisEvent(kind: "capture", value: "ReplayKit capture stopped"))
    }

    override func broadcastPaused() {
        SharedStore.append(AnalysisEvent(kind: "capture", value: "ReplayKit capture paused"))
    }

    override func broadcastResumed() {
        SharedStore.append(AnalysisEvent(kind: "capture", value: "ReplayKit capture resumed"))
    }
}

final class FrameAnalyzer {
    private let context = CIContext(options: [.useSoftwareRenderer: false])

    func analyze(sampleBuffer: CMSampleBuffer) -> AnalysisEvent? {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return nil }
        // Capture health event only for the first milestone. Card classification will be plugged in here.
        let width = CVPixelBufferGetWidth(imageBuffer)
        let height = CVPixelBufferGetHeight(imageBuffer)
        guard width > 0, height > 0 else { return nil }
        return AnalysisEvent(kind: "frame", value: "Capture frame received (\(width)×\(height))")
    }
}
