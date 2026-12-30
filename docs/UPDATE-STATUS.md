# IPA PRIME — Update Status

Updated in branch: mega-update-10000

## Implemented in source
- [x] Preserved the existing repository and isolated changes from main.
- [x] Updated web storefront to the IPA PRIME black/electric-blue identity.
- [x] Added installable PWA manifest, app icon, and offline shell caching for the storefront and last successful public catalog response.
- [x] Added browser search across app name, description, category, and version.
- [x] Added category filters and sorting (newest, name, category).
- [x] Added app detail dialog with metadata and available actions.
- [x] Added browser favorites using local browser storage.
- [x] Added admin upload form for IPA and app metadata.
- [x] Added admin edit, hide/show, and delete controls using existing protected API endpoints.
- [x] Kept admin token in the current page session only; it is not written to local storage.
- [x] Rebuilt the iOS companion UI around the live catalog, search, categories, favorites, app details, download links, and refresh.
- [x] Updated iOS API models for downloadUrl, installUrl, icon, and size.
- [x] Kept the iOS GitHub Actions build configured to package an unsigned IPA.
- [x] Updated README and roadmap to state that signing is outside IPA PRIME's scope; removed the superseded Free Apple ID signing specification.

## Explicit product scope
- IPA PRIME does not sign IPA files.
- No Apple ID, P12, provisioning-profile, certificate-vault, or signing-engine workflow is included.
- Downloading an IPA does not bypass Apple's signing and installation requirements.

## Existing infrastructure (not re-certified by this update)
- [ ] Cloudflare Pages deployment and R2 binding are live and working.
- [ ] Admin upload/edit/hide/delete end-to-end against the production R2 bucket.
- [ ] IPA download and optional manifest install on a real provisioned device.
- [ ] GitHub Actions unsigned iOS build completes successfully.

## Still planned / not implemented
- [ ] User accounts, email login, recovery, roles, and per-user sessions.
- [ ] Database-backed audit log and advanced admin dashboard.
- [ ] Malware scanning, rate limiting, and comprehensive security tests.
- [ ] Push notifications and device registration.
- [ ] Full backup/restore, analytics, and release history.
- [ ] Large-file multipart/direct-to-R2 uploads beyond the current 90 MB limit.

## Verification notes
Source changes have been committed to the feature branch. A successful GitHub Actions build and live Cloudflare deployment have not yet been observed. Do not describe the project as production-ready until those checks pass.
