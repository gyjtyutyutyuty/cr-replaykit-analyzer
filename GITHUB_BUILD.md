# GitHub macOS build

Every push to `main` and every manual workflow dispatch runs `.github/workflows/build-ipa.yml` on a macOS 14 GitHub-hosted runner.

The workflow installs XcodeGen, generates the Xcode project, builds without Apple code signing, packages `CRAnalyzer.app` plus the ReplayKit extension into an unsigned IPA, and uploads:

`CRAnalyzer-unsigned-ipa/CRAnalyzer-unsigned.ipa`

Download the artifact from the completed GitHub Actions run and sign it with eSign. The signing setup must preserve `group.com.jvztxn.cranalyzer`; otherwise the app and broadcast extension cannot share their event log.

The workflow intentionally does not contain certificates, provisioning profiles, Apple IDs, or signing secrets.
