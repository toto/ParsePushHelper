# Parse Push Helper

Parse Push Helper is a macOS + iOS app for composing and sending push notifications through a Parse Server backend.

Requires iOS 27, iPadOS 27 or macOS 27, and Xcode 27.

## Features (current)
- Manage multiple Parse Server configurations
- Secure API key storage in Keychain
- Compose flow stub with message, targeting, and delivery options

## Project Structure
- `Sources/App`: App UI (SwiftUI)
- `Sources/Core`: Models and data storage
- `Sources/SharedUI`: Reusable UI components
- `Resources`: Assets and localization
- `Tests`: Unit, snapshot, and UI tests

## Getting Started
1. Open `ParsePush.xcodeproj` in Xcode.
2. Select the `ParsePush` scheme.
3. Run on an iOS Simulator or **My Mac**.

## Tooling & Automation
- Dependencies: Swift Package Manager (resolved by Xcode).
- Automation: `fastlane` (see `fastlane/`).
- Build: `xcodebuild -scheme ParsePush -destination 'platform=iOS Simulator,name=iPhone Air' build`
- Test (iOS): `xcodebuild test -scheme ParsePush -destination 'platform=iOS Simulator,name=iPhone Air'`
- Test (macOS): `xcodebuild test -scheme ParsePush -destination 'platform=macOS,arch=arm64'`

## Notes
- API keys are stored in the Keychain and are not persisted in user defaults.
- The compose flow is a placeholder and will be expanded with real sending logic.
