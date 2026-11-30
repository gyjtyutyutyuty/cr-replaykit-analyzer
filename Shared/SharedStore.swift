import Foundation

struct AnalysisEvent: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let kind: String
    let value: String
    let confidence: Double

    init(kind: String, value: String, confidence: Double = 0) {
        self.id = UUID()
        self.timestamp = Date()
        self.kind = kind
        self.value = value
        self.confidence = confidence
    }
}

enum SharedStore {
    static let appGroup = "group.com.jvztxn.cranalyzer"
    static let eventLog = "analysis-events.jsonl"
    static let statusFile = "capture-status.json"

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
    }

    static func append(_ event: AnalysisEvent) {
        guard let url = containerURL?.appendingPathComponent(eventLog),
              let data = try? JSONEncoder().encode(event) else { return }
        var line = data
        line.append(0x0A)
        if FileManager.default.fileExists(atPath: url.path) {
            guard let handle = try? FileHandle(forWritingTo: url) else { return }
            try? handle.seekToEnd()
            try? handle.write(contentsOf: line)
            try? handle.close()
        } else {
            try? line.write(to: url, options: .atomic)
        }
    }

    static func readEvents(after offset: UInt64) -> (events: [AnalysisEvent], offset: UInt64) {
        guard let url = containerURL?.appendingPathComponent(eventLog),
              let data = try? Data(contentsOf: url) else { return ([], offset) }
        let start = min(Int(offset), data.count)
        let slice = data[start...]
        let lines = slice.split(separator: 0x0A)
        let decoder = JSONDecoder()
        let events = lines.compactMap { try? decoder.decode(AnalysisEvent.self, from: Data($0)) }
        return (events, UInt64(data.count))
    }
}
