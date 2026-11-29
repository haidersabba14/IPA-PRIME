# IPA PRIME

Public website: https://ipa-prime.pages.dev

A black-and-white iOS app library with a private management panel, Cloudflare Pages Functions API, and Cloudflare R2 file storage.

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
1. Open Cloudflare Dashboard → R2 Object Storage and enable R2 for the account.
2. Create a bucket named exactly `ipa-prime-apps`.
3. In Cloudflare Pages → `ipa-prime` → Settings → Functions → R2 bucket bindings, add binding name `APPS_BUCKET` and select `ipa-prime-apps`.
4. In Pages → Settings → Environment variables, add `ADMIN_TOKEN` as a **Secret** (not plain text). Use a long, unique random value. Never commit it to GitHub.
5. Trigger a new Pages deployment after changing bindings/secrets.

The API routes are:
- `GET /api/apps` — public visible catalog.
- `GET /api/admin/apps` — private complete catalog.
- `POST /api/admin/apps` — upload an IPA and metadata.
- `PATCH /api/admin/apps/:id` — edit metadata or visibility.
- `DELETE /api/admin/apps/:id` — remove app and stored IPA.
- `GET /download/apps/:id.ipa` — download an uploaded IPA.

## Admin panel
Open the website, select **ADMIN**, enter the Worker/Pages secret value `ADMIN_TOKEN`, then use Upload App or Load Manage List. The token is only sent in authenticated API requests and is not stored in the public repository.

## Signing and distribution
This repository does **not** contain a signing certificate, private key, provisioning profile, or signing password. Never commit P12 files, mobileprovision files, passwords, or signing keys to this public repository. Signing credentials must remain server-side in a separate secure signing workflow and only be used for apps you own or are authorized to sign and distribute.

An iOS Install action is shown only when you provide a valid HTTPS manifest URL. iOS installation remains subject to Apple's signing, provisioning, device, and distribution rules. Enterprise distribution is for eligible internal organizational use, not unrestricted public app distribution. For public releases, use an Apple-approved distribution route.

## Upload limit
The current upload endpoint is configured for IPA files up to 90 MB. Larger files should use a multipart/direct-to-R2 upload flow.

## Security
- R2 objects are served through Pages Functions; do not enable public bucket listing.
- Protect the admin token and rotate it if exposed.
- Only upload apps you own or are authorized to distribute.
