# IPA PRIME — Update Status

Updated branch: mega-update-10000  
Production branch: main (not changed by this work)

## Implemented in source

### Website and PWA
- [x] Black/electric-blue responsive storefront.
- [x] Search, category filters, sorting, app detail dialog, and app count.
- [x] Browser favorites and recently opened history stored locally.
- [x] Share and copy app download links.
- [x] Automatic public catalog refresh every 30 seconds while the page is visible.
- [x] Arabic/English language toggle with RTL/LTR layout.
- [x] Opt-in browser alerts for newly published apps while the site is active and permission is granted. This is not background push delivery.
- [x] PWA manifest, SVG app icon, service worker, offline shell, and cached last successful public catalog response.
- [x] iPhone Safari Add to Home Screen guidance and supported-browser install prompt.

### Admin and API
- [x] Existing admin-token protection retained; token is held in the current page session only and is not persisted to local storage.
- [x] IPA upload with metadata.
- [x] Server checks for .ipa extension, ZIP file signature, supported category, HTTPS manifest URL, non-empty file, and 90 MB maximum.
- [x] Metadata editing including name, category, version, icon, description, and optional manifest URL.
- [x] Hide/show and delete app actions.
- [x] Admin app-list filtering and catalog JSON export.
- [x] Cleanup of the uploaded R2 object when catalog persistence fails.
- [x] Additional validation for malformed JSON, empty app names, and unsupported categories.
- [x] Security headers and Content Security Policy.

### iOS companion
- [x] SwiftUI live catalog client.
- [x] Search, dynamic categories, favorites, recently opened history, app details, downloads, and refresh.
- [x] Arabic/English toggle and RTL/LTR layout.
- [x] GitHub Actions workflow configured to build and package an unsigned device IPA.

### Tests and CI
- [x] Node test suite for public catalog filtering, missing storage, admin authorization, invalid and valid IPA uploads, metadata updates, deletion, storefront JavaScript syntax, and PWA manifest.
- [x] CI configured with an Ubuntu test job followed by a macOS unsigned iOS build job.
- [x] Website JavaScript syntax checked successfully in the development workflow.
- [x] Cloudflare Function source syntax checked successfully.
- [x] The first automated run executed 9 tests: 8 passed and 1 failed because PATCH category validation was missing in that tested commit.
- [x] The missing PATCH validation was added afterward; a direct handler check confirmed invalid category returns 400 and a valid metadata update returns 200.
- [ ] A fresh full CI run after that fix is not yet confirmed.

## Explicit product scope
- IPA PRIME does not sign IPA files.
- No Apple ID, P12, provisioning-profile, certificate-vault, or signing-engine workflow is included.
- Downloading an IPA does not bypass Apple's signing, provisioning, compatibility, trust, or installation requirements.

## Not implemented / planned
- [ ] User registration/login, email verification, password recovery, roles, session management, and 2FA.
- [ ] Database-backed audit logs and a multi-user admin dashboard.
- [ ] Malware scanning and full archive/content inspection. ZIP signature validation is not malware detection.
- [ ] Rate limiting and abuse monitoring.
- [ ] True background push notifications and device registration.
- [ ] Full backup/restore, analytics, reports, and release history.
- [ ] Large-file multipart/direct-to-R2 uploads beyond the current 90 MB limit.
- [ ] Durable concurrency control for simultaneous catalog writes.
- [ ] Pagination and scalable server-side search.
- [ ] Real-device testing across iPhone/iPad and desktop browsers.

## External setup and release gates
- Cloudflare Pages production deployment must be checked.
- R2 binding APPS_BUCKET and Pages secret ADMIN_TOKEN must exist and be verified.
- Production upload/edit/hide/delete/download flows must be tested against the real R2 bucket.
- GitHub Actions must pass and publish the IPA-PRIME-unsigned artifact.
- The iOS artifact is intentionally unsigned and is not directly installable without a separate Apple-compliant signing/distribution method.

Do not call this production-ready until the fresh CI run, artifact inspection, Cloudflare deployment checks, and real-device checks pass.
