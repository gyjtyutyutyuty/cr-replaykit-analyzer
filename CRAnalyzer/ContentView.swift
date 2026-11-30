import SwiftUI
import ReplayKit

struct ContentView: View {
    @StateObject private var model = AnalyzerViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    statusCard
                    controlCard
                    eventList
                }
                .padding()
            }
            .navigationTitle("CR Analyzer")
            .background(Color(.systemGroupedBackground))
            .onAppear {
                model.startPolling()
            }
            .onDisappear { model.stopPolling() }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(model.isBroadcasting ? "Analyzing screen" : "Ready to analyze", systemImage: model.isBroadcasting ? "dot.radiowaves.left.and.right" : "waveform")
                .font(.headline)
            Text(model.status)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack {
                metric("Events", value: "\(model.events.count)")
                Spacer()
                metric("Mode", value: "ReplayKit")
            }
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private var controlCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Live capture").font(.headline)
#if UNIVERSAL_SIGNING
            Text("This installable build contains the app GUI only. Use the ReplayKit build with a signer that supports app extensions for live capture.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
#else
            Text("Start a broadcast and select CR Analyzer. Analysis runs from captured video; the app never reads Clash Royale memory or draws over another app.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack {
                ReplayKitPicker()
                    .frame(width: 44, height: 44)
                Text("Tap the broadcast button, then choose CR Analyzer")
                    .font(.subheadline.weight(.medium))
            }
#endif
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private var eventList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Analysis feed").font(.headline)
            if model.events.isEmpty {
                Text("No events yet. Start a broadcast to validate the capture pipeline.")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(model.events.reversed()) { event in
                    HStack {
                        Image(systemName: icon(for: event.kind))
                            .foregroundStyle(.blue)
                        VStack(alignment: .leading) {
                            Text(event.value).font(.body)
                            Text(event.timestamp, style: .time)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if event.confidence > 0 {
                            Text("\(Int(event.confidence * 100))%")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                    Divider()
                }
            }
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private func metric(_ title: String, value: String) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.headline)
        }
    }

    private func icon(for kind: String) -> String {
        switch kind {
        case "frame": return "rectangle.inset.filled"
        case "card": return "rectangle.portrait"
        case "capture": return "video"
        default: return "circle.dotted"
        }
    }
}
