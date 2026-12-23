## Agent skills

### Issue tracker

Issues are tracked in GitHub Issues (kud3n013/archrepo) via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Skills

Load `.cursor/skills/archrepo-packaging/SKILL.md` before adding, changing, or debugging a package. `.agents/skills/archrepo-packaging` and `.claude/skills/archrepo-packaging` are symlinks to that directory. Long-form rules stay in `templates/NEW_PACKAGE_PROMPT_TEMPLATE.md`.
