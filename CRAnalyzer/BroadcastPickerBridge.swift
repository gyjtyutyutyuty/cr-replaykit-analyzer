import UIKit
import ReplayKit

final class BroadcastPickerBridge: NSObject {
    static let shared = BroadcastPickerBridge()

    private override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(show), name: .showBroadcastPicker, object: nil)
    }

    @objc private func show() {
        guard let controller = topViewController() else { return }
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
        picker.preferredExtension = "com.jvztxn.cranalyzer.broadcast"
        controller.view.addSubview(picker)
        picker.broadcastPickerButton.sendActions(for: .touchUpInside)
        picker.removeFromSuperview()
    }

    private func topViewController() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
              let root = scene.keyWindow?.rootViewController else { return nil }
        var current = root
        while let presented = current.presentedViewController { current = presented }
        return current
    }
}
