# IPA PRIME — Update Status

Updated in branch: `mega-update-10000`

## Completed in source
- [x] Existing repository preserved; work remains isolated from `main`.
- [x] iOS branding updated to IPA PRIME and electric-blue accents.
- [x] Catalog install URL model aligned with API field `installUrl`.
- [x] Storefront identity refreshed.
- [x] MEGA UPDATE 10,000 roadmap added.
- [x] Free Apple ID / Personal Team signing architecture documented with explicit Apple platform boundaries and credential safety rules.

## Free Apple ID Signing — current state
- [x] Product direction selected: user-controlled Free Apple ID / Personal Team workflow.
- [x] Security boundary documented: never collect Apple Account credentials, 2FA codes, private keys, or session cookies.
- [x] Personal Team limitations documented.
- [ ] Guided UI in web and iOS clients.
- [ ] Local Mac/Xcode helper.
- [ ] Signature and provisioning validation.
- [ ] End-to-end tests on a real provisioned device.

## Existing but not re-certified by this update
- [ ] Cloudflare deployment and R2 binding.
- [ ] Admin upload, edit, hide, and delete end-to-end.
- [ ] IPA download and manifest installation on a provisioned device.

## Not implemented
- [ ] Cryptographic IPA signing engine.
- [ ] Secure signing job orchestration.
- [ ] User registration, email login, recovery, roles, and 2FA.
- [ ] Full admin dashboard and audit log.
- [ ] Malware scanning, rate limiting, and comprehensive security tests.
- [ ] Push notifications and device registration.
- [ ] Full backup/restore and analytics suite.

## Test evidence
The documentation update is committed to the feature branch. No GitHub Actions build result or live Cloudflare deployment test has been observed for this change. Do not treat the project as production-ready until real signing and deployment checks pass.
