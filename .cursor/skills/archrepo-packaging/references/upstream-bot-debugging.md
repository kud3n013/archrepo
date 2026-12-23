# Debugging a missed auto-update (upstream bot)

Pipeline: `upstream-watch.yml` (scheduled/dispatched, long-running, sweeps every ~5 min) runs `.github/scripts/upstream-watch.sh` -> per package `check-upstream.sh packages/<pkg>` -> one `gh workflow run build.yml -f package='<new pkgs>' -f check_upstream=true` -> build.yml bumps, builds, merges a `bump/<pkg>` PR.

## Procedure (stop at the first stage that fails)
1. State: `git fetch; git status -sb`, `grep -E '^pkgver|^pkgrel' packages/<pkg>/PKGBUILD`, `cat packages/<pkg>/upstream.json`, `pacman -Si <pkg>` (what the repo actually serves).
2. Upstream: `gh release list -R <o>/<r> -L 5` and the asset names of the newest one (`gh release view <tag> -R <o>/<r> --json assets --jq '.assets[].name'`). Custom checks (e.g. `katlendar-prerelease`) require a specific asset name: no asset means the check fails, not that there's no update.
3. Did the bot see it? `gh run list --workflow upstream-watch.yml -L 5`, then `gh run view <id> --log | grep -i <pkg>`. Look for `new upstream A -> B`, check failures, or the deferral line "A build.yml run is queued or in progress; ... wait for the next sweep".
4. Deferral repeating for hours = something in build.yml looks active: `gh run list --workflow build.yml -L 10` and `--status queued` / `in_progress`. Builds take minutes, so a run queued/in progress for hours with `gh run view <id> --json jobs` -> `[]` is a GitHub ghost run that blocks **every** package, not just this one; say so and count the backlog from the deferral line.
5. Open bump PR for that version (`gh pr list --head bump/<pkg>`): the build ran and failed; the watcher retries only after RETRY_HOURS of PR inactivity. Read the PR's build log.

## Ghost build runs
- Supervised sessions only: try `gh run cancel <id>`, then `gh api -X POST repos/<o>/<r>/actions/runs/<id>/force-cancel`, then `gh api -X DELETE .../runs/<id>`. A job-less ghost can refuse all three (409 / 403). Unattended runs report the stuck run and do not cancel or dispatch workflows.
- The durable fix is in `upstream-watch.sh` `build_active()`: ignore runs whose `createdAt` is older than `STALE_HOURS` (default 12; jobs time out at 6h, so such a run can't be a real build) and print a `::warning::` naming them. Check whether that guard is already there before adding it.
- Verify locally without dispatching: `DRY_RUN=1 PACKAGES=<pkg> GITHUB_TOKEN=$(gh auth token) bash .github/scripts/upstream-watch.sh` — expect the stale-run warning plus `DRY_RUN: would run: gh workflow run build.yml ...`.
- A watcher run already in progress keeps the script it checked out; a pushed fix takes effect on the next watcher run. Supervised sessions only: a manual `gh workflow run build.yml -f package='<pkg>' -f check_upstream=true` for an immediate update, and only after asking. Unattended runs never dispatch workflows, merge, or push to `main`; they open a `fix/<pkg>-<version>` PR and stop.
