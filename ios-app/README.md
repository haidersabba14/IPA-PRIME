# IPA PRIME for iOS

Native SwiftUI iPhone and iPad app foundation. The interface includes:
- Ready Apps catalog connected to the existing IPA-PRIME catalog API.
- Search and manifest-based iOS installation action.
- IPA, P12, and provisioning profile file selection.
- Certificate area and security notices.
- Black and electric blue appearance.

## Build

Requirements: macOS, Xcode 15+, and XcodeGen.

```sh
cd ios-app
brew install xcodegen
xcodegen generate
open HAIDERIPA.xcodeproj
```

The GitHub Actions workflow builds the iOS Simulator target for compile validation. It does **not** produce an installable device IPA.

## Signing limitations

Selecting a P12 and provisioning profile inside an iOS app does not grant the app permission to sign arbitrary applications or install other apps silently. The current app is a UI/client foundation only. A separate trusted signing service or a Mac-based signing workflow is required to sign IPAs. Configure credentials only as protected GitHub Actions secrets or in a properly secured signing service; never commit P12 files, private keys, provisioning profiles, or passwords.

For OTA installation, the IPA must already be correctly signed and provisioned for the target distribution method. The manifest must use valid HTTPS URLs and match the app metadata. iOS still enforces Apple's distribution and device eligibility rules.

## Catalog

The app reads `https://ipa-prime.pages.dev/api/apps`, which returns an object containing an `apps` array. The catalog only shows apps that the server exposes. It does not fabricate demo apps or promise that unsigned files can be installed.
