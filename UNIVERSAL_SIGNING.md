# Universal-signing IPA

`CRAnalyzer-universal.ipa` contains only `CRAnalyzer.app`. It has no nested Broadcast Upload Extension and no App Group entitlement, so eSign does not need to process plugins and ordinary iOS certificates can sign the app.

This build is an installable GUI shell. Live analysis of Clash Royale is disabled because iOS requires the ReplayKit Broadcast Upload Extension for cross-app screen capture. Use the full `CRAnalyzer-unsigned.ipa` build with a signer that supports extensions and App Groups when live ReplayKit analysis is required.

Build locally on macOS with:

```bash
./build-universal-ipa.sh
```
