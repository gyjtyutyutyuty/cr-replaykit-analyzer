# CR ReplayKit Analyzer

Native iOS companion app scaffold for analyzing Clash Royale screen broadcasts with ReplayKit.

## Targets

- `CRAnalyzer`: SwiftUI GUI that starts/stops the system broadcast picker and displays analysis events.
- `CRAnalyzerBroadcast`: ReplayKit Broadcast Upload Extension that receives screen frames and writes lightweight analysis events into an App Group shared container.

## Xcode setup

1. Create an iOS App target named `CRAnalyzer` using SwiftUI.
2. Add a Broadcast Upload Extension named `CRAnalyzerBroadcast`.
3. Add the App Group `group.com.jvztxn.cranalyzer` to both targets. The fixed bundle IDs are `com.jvztxn.cranalyzer` and `com.jvztxn.cranalyzer.broadcast`.
4. Add `CRAnalyzer/Info.plist` values to the app target and `CRAnalyzerBroadcast/Info.plist` values to the extension target.
5. Set the extension's principal class to `BroadcastUploadHandler`.
6. Add all Swift files from the matching folders to their target.

The project intentionally does not read another app's memory, inject overlays, or intercept game traffic. The first milestone is a real ReplayKit capture path with a GUI event dashboard. Card recognition and arena geometry are isolated behind `FrameAnalyzer` so they can be improved without changing the app shell.

## Current behavior

- The app opens Apple's broadcast picker.
- The broadcast extension receives video sample buffers.
- The extension samples frames, records capture health, and writes newline-delimited events to the shared App Group file.
- The GUI polls and displays capture status and detected-event placeholders.

The placeholder analyzer is deliberate: reliable card recognition requires labeled gameplay frames and a Vision/Core ML model, which should be added after capture is validated on a real iPhone/iPad.

## eSign packaging

On a Mac with Xcode and XcodeGen installed, run `./build-unsigned-ipa.sh`. It creates `build/unsigned-ipa/CRAnalyzer-unsigned.ipa`, which can then be signed in eSign. The signing certificate and provisioning profile must permit the App Group entitlement; otherwise the app and ReplayKit extension cannot share the event log.
