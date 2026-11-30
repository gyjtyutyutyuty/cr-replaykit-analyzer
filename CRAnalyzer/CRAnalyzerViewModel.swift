import Foundation
import ReplayKit

@MainActor
final class AnalyzerViewModel: ObservableObject {
    @Published var isBroadcasting = false
    @Published var events: [AnalysisEvent] = []
    @Published var status = "Ready"

    private var offset: UInt64 = 0
    private var timer: Timer?

    func startPolling() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.consumeEvents() }
        }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    func presentBroadcastPicker() {
        status = "Choose CR Analyzer in the broadcast picker"
        NotificationCenter.default.post(name: .showBroadcastPicker, object: nil)
    }

    func consumeEvents() {
        let result = SharedStore.readEvents(after: offset)
        guard !result.events.isEmpty else { return }
        offset = result.offset
        events.append(contentsOf: result.events)
        events = Array(events.suffix(100))
        if let latest = events.last {
            status = latest.value
        }
    }

    deinit { timer?.invalidate() }
}

extension Notification.Name {
    static let showBroadcastPicker = Notification.Name("CRAnalyzer.showBroadcastPicker")
}
