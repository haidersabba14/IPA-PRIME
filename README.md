# IPA PRIME

Public production site: https://ipa-prime.pages.dev  
Development branch: mega-update-10000  
Development pull request: https://github.com/haidersabba14/IPA-PRIME/pull/1

IPA PRIME is an unsigned IPA catalog and download library. It contains a responsive website/PWA, a SwiftUI iOS companion, and a Cloudflare Pages Functions + R2 backend.

## Website and PWA
- Black and electric-blue responsive interface.
- Arabic/English language switch with RTL/LTR layout.
- Search across app name, description, category, and version.
- Category filters and sorting.
- App details, version, description, size, and download.
- Favorites and recently opened apps stored locally on the device/browser.
- Share and copy download links.
- Automatic public catalog refresh every 30 seconds while the page is visible.
- Optional browser notifications for new apps while the site is active and browser permission is granted. These are not background push notifications.
- Installable PWA manifest, SVG icon, service worker, offline shell, and cached last successful catalog response.
- iPhone Safari Add to Home Screen guidance.

## Admin tools
- Password-protected admin panel. The password is sent over HTTPS in a custom request header and is not persisted in local storage.
- Upload IPA files with app metadata.
- Edit app name, category, version, icon, description, and optional HTTPS manifest URL.
- Hide/show apps without deleting them.
- Delete apps and their stored IPA object.
- Filter the admin app list and export the catalog JSON as a backup.
- Current upload limit: 90 MB.
- Upload validation checks the .ipa extension, ZIP file signature, category, HTTPS manifest URL, and file size. ZIP signature validation is not malware scanning.

## iOS companion
- Native SwiftUI iPhone/iPad catalog client.
- Live catalog, search, categories, favorites, recent history, app details, IPA download links, and refresh.
- Arabic/English language switch with RTL/LTR layout.
- GitHub Actions is configured to build and package an unsigned iOS device IPA as an artifact named IPA-PRIME-unsigned.

## Backend
- Cloudflare Pages Functions API.
- R2-backed IPA object storage and JSON catalog.
- Public catalog hides apps marked invisible.
- Admin API protected by the ADMIN_PASSWORD secret.
- Security headers and Content Security Policy.
- Automated Node tests for public/admin API behavior, uploads, metadata edits, deletion, storefront JavaScript syntax, and the PWA manifest.

## Explicitly out of scope
**IPA PRIME does not sign applications.** There is no P12 upload, certificate vault, Apple ID login, signing engine, signing queue, or signature bypass. The iOS build artifact is unsigned. Downloading an IPA does not make it directly installable; iOS still enforces Apple's signing, provisioning, compatibility, trust, and distribution requirements.

## Cloudflare Pages setup
- Production branch: main
- Build command: none
- Output directory: public
- Functions directory: functions/

Required configuration:
1. Create an R2 bucket named ipa-prime-apps.
2. Bind it to Pages Functions as APPS_BUCKET.
3. Add ADMIN_PASSWORD as a Pages Secret with the value you chose (h67). Never commit it.
4. Redeploy after changing bindings or secrets.

## Local checks

Node.js 20 or newer:

```sh
npm test
```

CI is configured to run tests on Ubuntu before the macOS unsigned iOS build. The first observed CI run reported 8 passing tests and one failing metadata-validation test. The missing server-side PATCH category validation was then added and directly checked; a fresh full CI run after the fix is still pending.

## API
- GET /api/apps — public visible catalog.
- GET /api/admin/apps — private complete catalog.
- POST /api/admin/apps — upload an IPA and metadata.
- PATCH /api/admin/apps/:id — edit metadata or visibility.
- DELETE /api/admin/apps/:id — remove an app and its IPA.
- GET /download/apps/:id.ipa — download an uploaded IPA.

## Planned, not yet implemented
- User accounts, email verification/recovery, roles, sessions, and 2FA.
- Database-backed audit logs and multi-user admin permissions.
- Malware scanning, rate limiting, and abuse monitoring.
- True background push notifications and device registration.
- Full backup/restore, analytics, reports, and release history.
- Multipart/direct-to-R2 uploads, pagination, scalable search, and durable concurrent catalog updates.
- Production deployment checks and real-device compatibility testing.

Only upload apps you own or are authorized to distribute. Never store Apple Account credentials, private keys, P12 files, or production secrets in this repository.
