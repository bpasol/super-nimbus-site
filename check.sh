#!/usr/bin/env bash
# Pre-publish checks for the Super Nimbus site.
#
#   ./check.sh            errors only (use while editing)
#   ./check.sh --submit   also fails on the placeholder support address
#
# Run from the repo root.
set -uo pipefail

cd "$(dirname "$0")"

submit=0
[[ ${1:-} == "--submit" ]] && submit=1

fail=0
err() { printf '  FAIL  %s\n' "$1"; fail=1; }
ok()  { printf '  ok    %s\n' "$1"; }

PLACEHOLDER_EMAIL='support@supernimbus.app'
pages=(index.html privacy/index.html support/index.html)

echo "Required files"
for f in "${pages[@]}" .nojekyll assets/style.css assets/mark.svg; do
  if [[ -f $f ]]; then ok "$f"; else err "$f is missing"; fi
done

# Content checks would produce noise for files that do not exist yet.
if [[ $fail -ne 0 ]]; then
  echo
  echo "Scaffolding incomplete — stopping before content checks."
  exit 1
fi

echo
echo "Per-page head requirements"
for p in "${pages[@]}"; do
  for needle in 'name="viewport"' 'name="description"' '<title>' 'rel="icon"' 'assets/style.css'; do
    grep -qF "$needle" "$p" || err "$p is missing $needle"
  done
  grep -qF '<html lang="en">' "$p" || err "$p is missing <html lang=\"en\">"
done
[[ $fail -eq 0 ]] && ok "all pages declare title, description, viewport, favicon, stylesheet, lang"

echo
echo "Links stay relative (the site is served under the /super-nimbus-site/ prefix)"
absolute=$(grep -rnE 'href="/[^/]' --include='*.html' . || true)
if [[ -n $absolute ]]; then
  err "root-absolute href will 404 under the path prefix:"
  printf '%s\n' "$absolute" | sed 's/^/          /'
else
  ok "no root-absolute hrefs"
fi

echo
echo "Cross-links present"
grep -qF '../privacy/' support/index.html || err "support page does not link to the privacy policy"
grep -qF 'privacy/' index.html || err "landing page does not link to the privacy policy"
grep -qF 'support/' index.html || err "landing page does not link to support"
[[ $fail -eq 0 ]] && ok "landing → both pages, support → privacy"

echo
echo "No editorial notes leaked into published pages"
leak=$(grep -rniE 'replace with your real|TBD|FIXME' --include='*.html' . || true)
if [[ -n $leak ]]; then
  err "editorial text is visible to users and App Review:"
  printf '%s\n' "$leak" | sed 's/^/          /'
else
  ok "no editorial notes in HTML"
fi

echo
echo "Policy covers every data-touching feature"
for topic in Camera Photos Tracking; do
  grep -qF ">$topic<" privacy/index.html || err "privacy policy has no $topic section"
done
[[ $fail -eq 0 ]] && ok "camera, photos and tracking all disclosed"

echo
if grep -rqF "$PLACEHOLDER_EMAIL" --include='*.html' .; then
  if [[ $submit -eq 1 ]]; then
    err "BLOCKER: still using the placeholder address $PLACEHOLDER_EMAIL"
  else
    printf '  TODO  placeholder address %s is still in use — replace before submitting\n' "$PLACEHOLDER_EMAIL"
  fi
fi

echo
if [[ $fail -eq 0 ]]; then
  echo "All checks passed."
else
  echo "Checks failed."
fi
exit $fail
