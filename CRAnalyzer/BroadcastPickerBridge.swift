import SwiftUI
import ReplayKit

struct ReplayKitPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        picker.preferredExtension = "com.jvztxn.cranalyzer.broadcast"
        picker.showsMicrophoneButton = false
        return picker
    }

    func updateUIView(_ picker: RPSystemBroadcastPickerView, context: Context) {
        picker.preferredExtension = "com.jvztxn.cranalyzer.broadcast"
        picker.showsMicrophoneButton = false
    }
}
