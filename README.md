# IPA PRIME

Public website: https://ipa-prime.pages.dev

Cloudflare Pages project: `ipa-prime` (GitHub-connected, production branch `main`).

A black-and-white iOS app library with a private upload panel, Cloudflare Worker API, and Cloudflare R2 file storage.

## Features
- Responsive public catalog with search and category filters.
- Private admin upload endpoint for IPA files.
- R2-backed app storage and JSON catalog.
- Download endpoint for uploaded IPA files.
- Designed to scale beyond 1,000 catalog entries; capacity depends on your Cloudflare R2 plan and usage.

## Deploy

1. Create a Cloudflare R2 bucket named `ipa-prime-apps`.
2. Install Wrangler and authenticate with your Cloudflare account.
3. Set the admin token as a Worker secret (never commit it):
   ```sh
   npx wrangler secret put ADMIN_TOKEN
   ```
4. Deploy:
   ```sh
   npx wrangler deploy
   ```
5. Open the deployed Worker URL. The public catalog is served at `/`; app metadata is available at `/api/apps`.

## Upload apps
Open the Admin link in the site, enter the `ADMIN_TOKEN` secret, complete the app details, and select an IPA file. The token is used only for the upload request. Use a strong unique token and rotate it if exposed.

## Signing and distribution
This repository does **not** contain a signing certificate, private key, provisioning profile, or signing password. Never commit P12 files, mobileprovision files, passwords, or signing keys to this public repository. Add signing credentials only through an approved secure secret store and only for apps you own or are authorized to sign and distribute.

iOS installation is subject to Apple's signing, provisioning, and distribution rules. A public download link does not itself make an IPA installable. Enterprise distribution is for eligible internal organizational use, not unrestricted public app distribution. For public releases, use an Apple-approved distribution route.

## Security notes
- The admin API is protected by the `ADMIN_TOKEN` Worker secret.
- R2 objects are accessed through the Worker; do not enable public bucket listing.
- Add Cloudflare rate limiting / Turnstile and an upload review process before opening public uploads.
- Only upload apps you own or are authorized to distribute.
