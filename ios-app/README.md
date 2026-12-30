# IPA PRIME for iOS

Native SwiftUI iPhone and iPad catalog client.

## Features
- Live public catalog from the IPA PRIME API.
- Search across app names, descriptions, and categories.
- Dynamic category filters.
- App details with version and file size.
- Download links for catalog IPA files.
- Favorites stored locally on the device.
- Recently opened apps stored locally on the device.
- Pull-to-refresh and manual refresh.
- Optional HTTPS manifest installation link for already-signed apps.
- Black and electric-blue appearance.

## Build an unsigned IPA

The GitHub Actions workflow builds for a generic iOS device with code signing disabled, packages the app bundle into an IPA archive, and uploads it as an Actions artifact named IPA-PRIME-unsigned.

Local build requirements: macOS, Xcode 15+, and XcodeGen.

```sh
cd ios-app
brew install xcodegen
xcodegen generate
xcodebuild -project HAIDERIPA.xcodeproj -scheme HAIDERIPA -destination "generic/platform=iOS" -configuration Release -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
```

The automated workflow first runs the repository API and storefront tests on Ubuntu, then builds the unsigned iOS IPA on macOS. The IPA is published as the GitHub Actions artifact IPA-PRIME-unsigned when the build succeeds.

## Explicit product boundary

IPA PRIME does **not** sign applications. There is no P12 selection, certificate vault, Apple ID login, provisioning-profile manager, signing queue, or signature bypass in the product. The companion app itself is packaged unsigned.

An unsigned IPA cannot be installed directly as a normal iOS app. iOS still enforces Apple's signing, provisioning, trust, and distribution requirements. The optional manifest link is only a hand-off for apps that are already correctly signed and provisioned.

The app reads https://ipa-prime.pages.dev/api/apps, which returns an object containing an apps array. No demo apps are fabricated when the API is unavailable.
