#!/usr/bin/env bash
set -euo pipefail

# upstream-watch.sh: one sweep of the upstream bot. Runs check-upstream.sh for
# every package in packages/ and dispatches a single build.yml run for the
# packages it marks as new (UPDATE_NEEDED=true, which also covers
# "rebuild_on": "kwin"). build.yml applies the update, builds the package and
# merges the bump through a pull request, as before.
#
# Must run where check-upstream.sh can: vercmp, and a current pacman sync
# database for the kwin check (the Arch container after pacman -Sy).
#
# build.yml runs share one concurrency group, where a new pending run replaces
# the previous pending one. So nothing is dispatched while a build.yml run is
# queued or in progress: its packages would be lost, or rebuilt for nothing.
# The next sweep dispatches whatever is still new.
#
# A package whose bump pull request for the same version is still open was
# already built once and did not merge (build failed, or the PKGBUILD change
# needs a review). It is retried only after RETRY_HOURS without activity on
# that pull request, so a persistent failure does not rebuild every sweep.
#
# Env:
#   DRY_RUN=1     report what would be dispatched, dispatch nothing
#   GH_REPO       owner/repo for gh (default: kud3n013/archrepo)
#   RETRY_HOURS   hours before a failed bump is retried (default: 6)
#   STALE_HOURS   build.yml runs older than this don't block dispatch (default: 12)
#   PACKAGES      space-separated package names to check (default: all)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}/../.."

DRY_RUN="${DRY_RUN:-0}"
GH_REPO="${GH_REPO:-kud3n013/archrepo}"
RETRY_HOURS="${RETRY_HOURS:-6}"
STALE_HOURS="${STALE_HOURS:-12}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if [ -n "${PACKAGES:-}" ]; then
  read -r -a ALL <<< "$PACKAGES"
else
  ALL=()
  for d in packages/*/; do
    [ -f "${d}PKGBUILD" ] && ALL+=("$(basename "$d")")
  done
fi

# Open bump pull requests: "<pkg> <updatedAt>" per line
if ! BUMP_PRS=$(gh api "repos/${GH_REPO}/pulls?state=open&per_page=100" \
    --jq '.[] | select(.head.ref | startswith("bump/")) | "\(.head.ref | ltrimstr("bump/")) \(.updated_at)"' 2>"$WORK/gh.err"); then
  echo "::warning::Could not list bump pull requests ($(head -c 200 "$WORK/gh.err")); the retry backoff does not apply"
  BUMP_PRS=""
fi

NEW=()
CHECK_FAILED=()
echo "### Upstream watch ($(date -u +%H:%M) UTC)" >> "$SUMMARY"
for pkg in "${ALL[@]}"; do
  if ! res=$("${SCRIPT_DIR}/check-upstream.sh" "packages/${pkg}" 2>"$WORK/err"); then
    echo "::warning::${pkg}: upstream check failed: $(head -c 300 "$WORK/err")"
    CHECK_FAILED+=("$pkg")
    continue
  fi
  [ "$(grep -oP '^UPDATE_NEEDED=\K.*' <<< "$res")" = "true" ] || continue
  current=$(grep -oP '^CURRENT=\K.*' <<< "$res")
  latest=$(grep -oP '^LATEST=\K.*' <<< "$res")
  extra=$(grep -oP '^EXTRA_INFO=\K.*' <<< "$res" || true)
  desc="${current} -> ${latest}${extra:+ (${extra})}"

  updated=$(awk -v p="$pkg" '$1 == p {print $2; exit}' <<< "$BUMP_PRS")
  if [ -n "$updated" ]; then
    # The bump branch's pkgver tells whether the open PR is for this version
    pr_ver=$(gh api "repos/${GH_REPO}/contents/packages/${pkg}/PKGBUILD?ref=bump/${pkg}" --jq '.content' 2>/dev/null \
      | base64 -d 2>/dev/null | grep -oP '^pkgver=\K.*' | tr -d '"'\' | head -1 || true)
    age_h=$(( ( $(date +%s) - $(date -d "$updated" +%s) ) / 3600 ))
    if [ "$pr_ver" = "$latest" ] && [ "$age_h" -lt "$RETRY_HOURS" ]; then
      echo "${pkg}: ${desc}, bump PR open (last activity ${age_h}h ago), retry after ${RETRY_HOURS}h"
      echo "- \`${pkg}\`: ${desc}, waiting on its open bump PR" >> "$SUMMARY"
      continue
    fi
  fi
  echo "${pkg}: new upstream ${desc}"
  echo "- \`${pkg}\`: ${desc}" >> "$SUMMARY"
  NEW+=("$pkg")
done

if [ ${#CHECK_FAILED[@]} -gt 0 ]; then
  echo "- check failed: ${CHECK_FAILED[*]}" >> "$SUMMARY"
fi

if [ ${#NEW[@]} -eq 0 ]; then
  echo "Nothing new."
  echo "Nothing new." >> "$SUMMARY"
  exit 0
fi

build_active() {
  local status n stale cutoff
  # GitHub sometimes leaves a run "queued" forever with no jobs, and it can be
  # neither cancelled nor deleted. Runs older than STALE_HOURS are ignored: a
  # real build is long finished by then (jobs time out after 6 hours).
  cutoff=$(date -u -d "-${STALE_HOURS} hours" +%Y-%m-%dT%H:%M:%SZ)
  for status in queued in_progress waiting pending requested; do
    if ! n=$(gh run list --repo "$GH_REPO" --workflow build.yml --status "$status" --json databaseId,createdAt \
        --jq "[.[] | select(.createdAt >= \"${cutoff}\")] | length" 2>"$WORK/gh.err"); then
      echo "::warning::Could not list ${status} build.yml runs ($(head -c 200 "$WORK/gh.err")); not dispatching"
      return 0
    fi
    stale=$(gh run list --repo "$GH_REPO" --workflow build.yml --status "$status" --json databaseId,createdAt \
        --jq "[.[] | select(.createdAt < \"${cutoff}\") | .databaseId] | join(\" \")" 2>/dev/null || true)
    [ -n "$stale" ] && echo "::warning::Ignoring stale ${status} build.yml run(s) older than ${STALE_HOURS}h: ${stale}"
    [ "${n:-0}" -gt 0 ] && return 0
  done
  return 1
}

if build_active; then
  echo "A build.yml run is queued or in progress; ${NEW[*]} wait for the next sweep."
  echo "Build in progress; dispatch deferred to the next sweep." >> "$SUMMARY"
  exit 0
fi

if [ "$DRY_RUN" = "1" ]; then
  echo "DRY_RUN: would run: gh workflow run build.yml -f package='${NEW[*]}' -f check_upstream=true"
  echo "Would dispatch (dry run): ${NEW[*]}" >> "$SUMMARY"
  exit 0
fi

gh workflow run build.yml --repo "$GH_REPO" -f "package=${NEW[*]}" -f check_upstream=true
echo "Dispatched build.yml for: ${NEW[*]}"
echo "**Dispatched build.yml** for: ${NEW[*]}" >> "$SUMMARY"
