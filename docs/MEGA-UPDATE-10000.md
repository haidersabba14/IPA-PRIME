# IPA PRIME — MEGA UPDATE 10,000

**Official product name:** IPA PRIME  
**Update type:** Incremental update to the existing repository.  
**Current branch:** `mega-update-10000`

This roadmap preserves the current Cloudflare Pages, Pages Functions, R2 catalog, and iOS app foundations. It does not claim that planned capabilities are already implemented.

## Engineering rules
- Preserve the existing catalog and R2 objects; schema changes must be backward-compatible.
- Never commit P12 files, private keys, provisioning profiles, passwords, admin tokens, or production secrets.
- Do not expose certificate material to browser JavaScript, public logs, or ordinary administrators.
- Require authorization and audit records for privileged operations.
- Use real signing tools in a protected signing environment; do not simulate signing.
- Respect Apple's signing, provisioning, device eligibility, and distribution requirements.
- Mark a capability complete only after automated or documented manual tests pass.

## Existing capabilities found during repository inspection
- Cloudflare Pages static storefront and Pages Functions.
- R2-backed IPA object storage and JSON catalog.
- Public catalog API with visibility filtering.
- Admin-token protected upload, metadata patch, hide/show, and delete endpoints.
- Search and category filtering in the storefront.
- Optional HTTPS manifest install link.
- iOS SwiftUI catalog/signing-file selection client foundation.
- Separate iOS admin companion foundation.

## Implemented in this update branch
- Unified the native client display branding to **IPA PRIME**.
- Changed the native client's accent color from gold to electric blue while retaining the dark appearance.
- Fixed the native catalog decoder to read the API's actual `installUrl` field rather than the unsupported `manifest_url` field.
- Updated iOS project display name and build artifact labels to IPA PRIME.
- Refreshed the storefront accent identity to black and electric blue.
- Added this phased roadmap and explicit capability status.

## Planned capabilities (not yet implemented)
### Phase A — Storefront and catalog hardening
- Server-side validation of category, metadata lengths, upload content type and IPA structure.
- Consistent catalog schema and backward-compatible migrations.
- Optimistic concurrency or durable database-backed catalog updates to avoid lost writes.
- Real-time or near-real-time catalog refresh with clear freshness behavior.
- Application icon and screenshot storage, release history, featured/popular sorting.
- Pagination and search at scale.
- Private admin authentication with per-user roles and revocable sessions, replacing the shared static token.
- Rate limits, CSRF strategy for browser admin, security headers, audit events, and abuse monitoring.
- Automated tests for public and admin API routes.

### Phase B — Identity and administration
- Email registration/login and password recovery through a selected identity provider.
- Role-based admin permissions, account suspension, sessions, 2FA, and audit trail.
- User profiles, favorites, notifications, download history, and support requests.
- Admin dashboard for users, applications, content, system status, and reports.

### Phase C — Certificate vault
- Server-side certificate metadata records and assignment policy.
- Encrypted secret storage using a managed secret service or envelope encryption with keys outside the repository.
- P12 parsing and validation in an isolated trusted environment.
- Expiration tracking and revocation checks where supported.
- No private key or password display in UI/logs.
- User consent and clear ownership/authorization controls.

### Phase D — Genuine IPA inspection and signing
- Isolated signing worker on a supported macOS environment with approved tooling.
- IPA archive inspection: bundle ID, display name, version, icon, size, entitlements, embedded profile.
- Certificate/profile matching and entitlement compatibility checks.
- Queue, progress, structured logs, cancellation, and cleanup.
- Signature verification after signing and downloadable signed artifact.
- Batch signing only after single-job integrity and resource controls pass.
- Local signing remains constrained by iOS platform limitations; selecting files inside a regular iOS app does not itself provide a signing engine.

### Phase E — Device and distribution management
- Device registration only after explicit consent and only through supported Apple workflows.
- Provisioning profile device-limit checks where the profile format exposes them.
- Approved distribution manifests and signed artifact delivery.
- No claims of bypassing Apple's installation or trust restrictions.

### Phase F — Reliability and analytics
- Health checks, performance/error monitoring, storage analytics, exportable reports.
- Backups, restore drills, retention policy, and disaster recovery.
- PWA manifest/service worker update flow and accessibility checks.
- iPhone, iPad, desktop Safari/Chromium responsive and compatibility tests.

## 10,000-feature architecture
The 10,000 target is a planning taxonomy, not 10,000 buttons. Use 100 domain modules × 100 capability definitions. Each capability must carry:
- stable ID and module ID;
- status: `implemented`, `in_progress`, `planned`, or `blocked`;
- dependencies and required external services;
- API/UI ownership;
- security classification;
- test evidence and release version.

Do not generate empty screens or fake controls to inflate the count. A capability stays planned until it has a real implementation and test evidence.

## Release gate
A phase may be called complete only after:
1. automated tests pass;
2. API authorization and negative cases are checked;
3. secrets and file access boundaries are reviewed;
4. existing catalog records and stored IPA objects remain readable;
5. deployment configuration is documented;
6. a human verifies the relevant iPhone/iPad/desktop experience.

## Known blockers and external setup
- Cloudflare R2 bucket binding `APPS_BUCKET` and Pages secret `ADMIN_TOKEN` must exist in the deployment environment.
- No signing certificate, provisioning profile, or macOS signing runner is configured in this repository.
- A genuine cloud signing service requires a protected macOS signing environment and carefully scoped credentials.
- Email authentication, push notifications, malware scanning, and managed key storage require provider selection/configuration.
- GitHub Actions can compile-check the iOS app, but an installable device IPA requires a valid Apple signing identity and provisioning profile.

## Current verification status
No end-to-end deployment or signing test is claimed by this document. The current branch's CI build and subsequent functional/security tests must be reviewed before release.
