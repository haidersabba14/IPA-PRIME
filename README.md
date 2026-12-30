# IPA PRIME

Public website: https://ipa-prime.pages.dev

A black-and-electric-blue iOS app library with a private management panel, Cloudflare Pages Functions API, and Cloudflare R2 file storage.

## Features
- Responsive public catalog with search and category filters.
- Private admin upload endpoint for IPA files.
- App metadata editing, hide/show, and deletion.
- R2-backed IPA storage and JSON catalog.
- Optional iOS Install action for an HTTPS manifest URL.
- Designed to scale beyond 1,000 catalog entries; capacity depends on storage and bandwidth limits.

## Cloudflare Pages
The repository is connected to the Cloudflare Pages project `ipa-prime`.
- Production branch: `main`
- Build command: none
- Output directory: `public`
- Functions: `functions/`

## Required setup to enable uploads
1. Create an R2 bucket named `ipa-prime-apps`.
2. Bind it to Pages Functions as `APPS_BUCKET`.
3. Add `ADMIN_TOKEN` as a Pages Secret (never commit it).
4. Redeploy after changing bindings/secrets.

## Admin API
- `GET /api/apps` — public visible catalog.
- `GET /api/admin/apps` — private complete catalog.
- `POST /api/admin/apps` — upload an IPA and metadata.
- `PATCH /api/admin/apps/:id` — edit metadata or visibility.
- `DELETE /api/admin/apps/:id` — remove app and stored IPA.
- `GET /download/apps/:id.ipa` — download an uploaded IPA.

## Signing

### Free Apple ID / Personal Team
IPA PRIME's selected direction is a user-controlled **Free Apple ID Signing** workflow. A Personal Team is not a shared public certificate: it is tied to the user's Apple Account and is subject to short provisioning periods (commonly 7 days), device/app limits, and capability restrictions.

Apple Account passwords, 2FA codes, recovery keys, private keys, and session cookies must never be submitted to IPA PRIME or stored by its backend. Cloudflare Workers cannot run Xcode or Apple's signing tools, and an iOS app cannot sign arbitrary third-party apps itself. The supported design is a guided local workflow using the user's own trusted Mac/Xcode or a supported on-device sideloading tool.

See [Free Apple ID Signing design](docs/FREE-APPLE-ID-SIGNING.md). This is a design specification, not a claim that an end-to-end signing engine is already implemented.

### General security
This public repository must never contain P12 files, provisioning profiles, private keys, signing passwords, Apple Account credentials, or 2FA codes. Only sign and distribute apps you own or are authorized to handle. Enterprise distribution is not a method for unrestricted public distribution.

## Upload limit
The current upload endpoint is configured for IPA files up to 90 MB. Larger files need a multipart/direct-to-R2 upload flow.
