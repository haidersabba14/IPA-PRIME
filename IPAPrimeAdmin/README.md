# IPA PRIME Admin (iOS)

A companion iOS admin app for the IPA PRIME library.

## Current prototype features
- Connect to the IPA PRIME Worker API.
- Load the app catalog.
- Upload IPA files with metadata.
- Delete catalog entries.
- Save the admin API token in iOS Keychain.
- Security screen explains the certificate boundary.

## Build
This project uses XcodeGen. On macOS:
```sh
brew install xcodegen
xcodegen generate
open IPAPrimeAdmin.xcodeproj
```
Set a valid Apple signing team in Xcode to install on a device.

## Important
The app does not contain a P12 or provisioning profile. Certificate replacement is intentionally not implemented in the mobile client: signing credentials must remain server-side and be rotated through an authenticated, audited secret-management workflow. Do not put signing certificates or passwords in this public repository.

The Worker upload API currently accepts IPA files up to its configured request limit. Large IPA files should use an authenticated multipart/direct-to-R2 upload flow.
