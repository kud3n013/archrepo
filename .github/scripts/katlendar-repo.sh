#!/usr/bin/env bash
# Keeps a second database in the "packages" release that holds only Katlendar:
# katlendar.db, served as https://katlendar.date/arch/ (the [katlendar] repo).
#
# It follows archrepo.db with one difference: once it holds a stable release it
# no longer takes a beta, while [archrepo] keeps following every release. So
# it can point at an older package than archrepo.db does, and this script, not
# the publish job, removes Katlendar packages that neither database names.
#
# Usage: katlendar-repo.sh <archrepo.db.tar.gz> <signing key fingerprint>
# Needs gh (GH_TOKEN, GH_REPO) and the signing key in the keyring.
set -euo pipefail

ARCHREPO_DB=$(realpath "$1")
KEY=$2

# The katlendar entry of a database as <pkgver>-<pkgrel>, or nothing
version_in() {
  bsdtar -tf "$1" | sed -n 's|^katlendar-\([^-]*-[^-/]*\)/$|\1|p'
}
# Prereleases carry letters (0.1.0beta.12), stable releases don't
is_beta() {
  [[ "${1%-*}" =~ [a-z] ]]
}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

new=$(version_in "$ARCHREPO_DB")
if [ -z "$new" ]; then
  echo "archrepo.db has no katlendar package; katlendar.db is left as it is."
  exit 0
fi

# A release that has no katlendar.db is the first run. A failed download of one
# that does must stop here, or a beta could replace a stable release.
assets=$(gh release view packages --json assets --jq '.assets[].name')
published=""
if grep -qxF katlendar.db <<< "$assets"; then
  gh release download packages --pattern katlendar.db --output published.db
  published=$(version_in published.db)
fi

# An upload that broke off can leave the database beside an older signature
signed=false
if [ "$published" = "$new" ] && grep -qxF katlendar.db.sig <<< "$assets"; then
  gh release download packages --pattern katlendar.db.sig --output published.db.sig
  if gpg --batch --quiet --verify published.db.sig published.db 2>/dev/null; then
    signed=true
  fi
fi

keep=$published
if [ "$signed" = true ]; then
  echo "katlendar.db already holds ${new}."
elif [ -n "$published" ] && ! is_beta "$published" && is_beta "$new"; then
  echo "katlendar.db stays on the stable ${published}; ${new} is a beta."
else
  pkg="katlendar-${new}-x86_64.pkg.tar.zst"
  gh release download packages --pattern "$pkg" --pattern "${pkg}.sig"
  repo-add --sign --key "$KEY" katlendar.db.tar.gz "$pkg"

  # release assets cannot be symlinks
  for db in katlendar.db katlendar.files; do
    rm -f "$db" "${db}.sig"
    cp "${db}.tar.gz" "$db"
    cp "${db}.tar.gz.sig" "${db}.sig"
  done
  gh release upload packages --clobber katlendar.db katlendar.db.sig \
    katlendar.files katlendar.files.sig
  keep=$new
  echo "katlendar.db now holds ${new}."
fi

for asset in $(gh release view packages --json assets --jq '.assets[].name'); do
  [[ "$asset" =~ ^katlendar-([0-9][^-]*-[^-]+)-x86_64\.pkg\.tar\.zst(\.sig)?$ ]] || continue
  version=${BASH_REMATCH[1]}
  if [ "$version" != "$new" ] && [ "$version" != "$keep" ]; then
    echo "Removing release asset in neither database: $asset"
    gh release delete-asset packages "$asset" --yes
  fi
done
