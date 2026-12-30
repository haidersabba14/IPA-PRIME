# IPA PRIME

Public website: https://ipa-prime.pages.dev

IPA PRIME is an unsigned IPA catalog and download library. It includes a responsive storefront, an iOS companion app, and a private admin panel backed by Cloudflare Pages Functions and R2.

## Current features

### Website
- Search by app name, description, category, and version.
- Category filters and sorting.
- App detail sheet with version, description, size, and download.
- Favorites stored locally in the browser.
- Responsive black and electric-blue design.
- Installable PWA manifest, app icon, and offline storefront shell.
- Admin token login for the current browser session.
- Upload IPA files with app metadata.
- Edit app name, version, category, and description.
- Hide/show apps without deleting them.
- Delete apps and their stored IPA object.
- Optional HTTPS installation manifest link when one is provided.

### iOS app
- Live catalog loading from the public API.
- Search and category filters.
- Favorites stored on the device.
- App detail sheet and IPA download links.
- Optional manifest installation link.
- Pull-to-refresh and manual refresh.
- Built and packaged as an **unsigned IPA** by GitHub Actions.

### Backend
- Cloudflare Pages Functions API.
- R2-backed IPA object storage and JSON catalog.
- Public catalog filters hidden entries.
- Admin API protected by the ADMIN_TOKEN secret.
- Current upload limit: 90 MB.

## Explicitly out of scope
**IPA PRIME does not sign applications.** There is no P12 upload, certificate vault, Apple ID login, signing engine, signing queue, or signature bypass. The iOS build artifact is unsigned. Downloading an IPA does not make it directly installable; iOS installation still requires a valid Apple-supported signing and distribution path outside IPA PRIME.

## Cloudflare Pages setup
- Production branch: main
- Build command: none
- Output directory: public
- Functions directory: functions/

Required configuration:
1. Create an R2 bucket named ipa-prime-apps.
2. Bind it to Pages Functions as APPS_BUCKET.
3. Add ADMIN_TOKEN as a Pages Secret. Never commit it.
4. Redeploy after changing bindings or secrets.

## Local checks

Run the automated API and storefront smoke tests with Node.js 20 or newer:

```sh
npm test
```

The GitHub Actions workflow runs these tests before the unsigned iOS build.

## API
- GET /api/apps — public visible catalog.
- GET /api/admin/apps — private complete catalog.
- POST /api/admin/apps — upload an IPA and metadata.
- PATCH /api/admin/apps/:id — edit metadata or visibility.
- DELETE /api/admin/apps/:id — remove an app and its IPA.
- GET /download/apps/:id.ipa — download an uploaded IPA.

Only upload apps you own or are authorized to distribute. Do not store signing secrets, Apple Account credentials, private keys, or certificates in this repository.
