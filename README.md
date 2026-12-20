# NeonRun

A neon-style endless runner for iPhone, built with SwiftUI and SpriteKit.

## Build

Every push to `main` that changes the app or workflow starts a GitHub Actions build. You can also run it manually from **Actions → Build NeonRun IPA → Run workflow**.

The workflow uploads `NeonRun-unsigned.ipa` as an artifact.

## Important: signing

The generated IPA is **unsigned**. It is useful as a build artifact, but iOS will not install it directly on a normal iPhone. To install on a device, the app must be signed with an Apple Development or Distribution certificate and a matching provisioning profile. Configure those signing credentials securely in GitHub Actions before producing a device-installable IPA.

## Project

The Xcode project is generated from `project.yml` using XcodeGen on the GitHub-hosted macOS runner.
