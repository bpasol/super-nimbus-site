# Super Nimbus — public site

Privacy Policy and Support pages for the Super Nimbus iPhone app. These are the
two URLs App Store Connect requires. The app itself lives in a private repo.

- Privacy Policy: https://bpasol.github.io/super-nimbus-site/privacy/
- Support: https://bpasol.github.io/super-nimbus-site/support/

## Before submitting to the App Store

1. **Replace the placeholder support address.** Both `privacy/index.html` and
   `support/index.html` link to `support@supernimbus.app`, which does not
   receive mail. Swap it for a real address in both files.
2. Run `./check.sh --submit`. It exits non-zero while the placeholder is still
   in use, and also verifies links, page metadata, and that the policy covers
   camera, photos, and tracking.
3. Push. Pages redeploys in about a minute; confirm both URLs return 200.

## Editing

Plain static HTML, no build step. Pages serves `main` at the root, and
`.nojekyll` keeps Jekyll out of the way.

- `assets/style.css` — design tokens mirror `DesignSystem.swift` in the app repo,
  including light and dark via `prefers-color-scheme`.
- Internal links must stay **relative** (`../privacy/`). This is a project site
  served under the `/super-nimbus-site/` prefix, so `/privacy/` would 404.
- Preview locally with `python3 -m http.server`, then run `./check.sh`.

**If you change what data the app touches** — storage, camera, photos,
analytics, networking, third-party SDKs — update `privacy/index.html` in the
same change. This page is the only copy of the published policy text.
