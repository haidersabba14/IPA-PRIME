# Free Apple ID Signing — IPA PRIME

## Product decision

IPA PRIME will offer a **Free Apple ID / Personal Team** path as a user-controlled signing workflow. It will not use a shared public certificate and will not collect Apple ID passwords, verification codes, recovery keys, or session cookies.

## Important platform boundary

A free Apple Developer Personal Team is not a reusable public signing certificate. It is tied to an individual Apple Account and Xcode's development workflow, has short-lived provisioning (commonly 7 days), device/app limits, and app capability restrictions. Apple does not provide a supported public API for a third-party website to sign arbitrary IPA files merely by receiving an Apple ID and password.

A Cloudflare Worker or Pages Function cannot run Xcode, codesign, or Apple's provisioning tools. The iOS IPA PRIME client also cannot sign arbitrary third-party apps or silently install them because iOS sandboxing and code-signing enforcement prevent that.

## Safe implementation design

1. The user chooses **Free Apple ID Signing** in IPA PRIME.
2. IPA PRIME explains the limitations and sends the user to a trusted, user-controlled Mac/Xcode workflow (or a supported on-device sideloading workflow).
3. Apple Account authentication happens only in Apple's own Xcode / approved client UI. IPA PRIME never proxies or stores Apple Account credentials.
4. The local helper performs only operations supported by the user's Personal Team, using the user's own development identity and registered device.
5. The helper returns signing metadata (team identifier, bundle identifier, profile expiry, signing result) to IPA PRIME. It must not upload private keys or Apple Account secrets.
6. IPA PRIME validates the resulting package metadata and clearly labels the result as Personal Team / development signing, not enterprise or public distribution.
7. Users are warned that provisioning expires and that re-signing may be required.

## Admin controls

- Enable or disable the Free Apple ID Signing guidance/workflow.
- Set maintenance status and user-facing instructions.
- View aggregate job status and non-sensitive diagnostics.
- Never view Apple Account passwords, verification codes, private keys, or signing sessions.
- Do not provide an admin override that impersonates a user's Apple Account.

## Acceptance criteria

- No Apple Account password, 2FA code, recovery key, or session cookie is accepted by IPA PRIME forms or APIs.
- No shared certificate is advertised as a free Apple ID certificate.
- The UI explains Personal Team expiry, device limits, capability restrictions, and the need for a compatible local signing environment.
- A signing job is marked successful only after the local tool reports success and the output package passes signature/provisioning validation.
- The feature remains labelled **Guided / Local workflow** until a real helper and end-to-end tests exist.

## Current status

This document records the supported design. It does not claim that a signing engine, Mac helper, or end-to-end signing flow has been implemented or tested.
