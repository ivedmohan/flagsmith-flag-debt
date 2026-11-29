---
name: flagsmith-flag-debt
description: Pay down feature-flag debt with the Flagsmith CLI. Finds flags that have settled (same state in every environment, no overrides, untouched for weeks) or are no longer referenced in the code, removes the dead branch from the code, opens a PR, and archives the flags in Flagsmith. Stops for a human before the PR and before the archive. Use when asked to clean up, remove, retire or archive stale, old, dead or unused feature flags, or to reduce flag debt.
license: MIT
compatibility: Requires the Flagsmith CLI (`flagsmith`, v2+) logged in or FLAGSMITH_API_KEY set, `jq`, `git`, `gh` (for the PR) and `rg` or `grep`.
metadata:
  author: Ved Mohan
  version: "0.1.0"
---

# Flagsmith flag debt

Goal: leave the repo with fewer flags and the Flagsmith project with fewer live features, without changing what any user sees.

Rules that never bend:
- Never enable, disable or change the value of a flag. This skill only removes code and archives features.
- Archiving is reversible (`flagsmith feature update <name> --unarchive`). Deleting is not. Never delete.
- Ask the human before opening the PR and again before archiving. One question each, with the list.
- Read script output, not raw JSON. The scripts already filter with `--jq`; do not run `flagsmith ... --json` yourself unless a script fails.

## 1. Scan

```sh
scripts/scan.sh [--days 30] [--repo .]
```

One Flagsmith API call per environment, one grep per flag. Prints one line per candidate, nothing for a healthy flag:

```
new_checkout   settled  on   envs=3  age=120d  quiet=45d  refs=2
legacy_banner  orphan   -    envs=3  age=300d  quiet=200d refs=0
```

Verdicts:

- `orphan`: zero references in the repo. Archive candidate, no code change needed.
- `settled`: same enabled state in every environment, no segment or identity overrides, not changed for `--days` days, still referenced. Code cleanup candidate.
- `keep`: everything else. Ignore.

Only `orphan` and `settled` lines are printed (`--all` adds `keep` rows with the reason). If nothing prints, say "no flag debt" and stop. `quiet` counts days since the flag last changed in any environment; a brand-new project needs `--days 0`.

## 2. Remove the dead branch (settled flags only)

For each settled flag, `scripts/refs.sh <flag>` prints `file:line: code` for every reference. For each one:

- If the flag is enabled everywhere, keep the "on" branch and delete the "off" branch and the flag lookup.
- If disabled everywhere, keep the "off" branch and delete the "on" branch and the lookup.
- Remove imports, constants and tests that only existed for the flag. Read `references/removal-patterns.md` once, before the first edit.

Run the project's tests. If they fail, revert that flag's edits and report it as `keep`.

## 3. Open the PR (ask first)

Show the human the flags, the files touched, and the test result. Wait for a yes. Then:

```sh
git checkout -b chore/flag-debt-$(date +%Y%m%d)
git commit -am "Remove settled feature flags: <names>"
gh pr create --fill --body "$(scripts/pr-body.sh <names>)"
```

Put the archive commands in the PR body so a reviewer sees what happens after merge.

## 4. Archive (ask again)

After the PR is merged, or when the human says to go ahead:

```sh
scripts/archive.sh <name> [<name> ...]
```

It archives each feature and prints one line per feature. Orphans can be archived without a PR, but still ask first.

## 5. Report

End with one line per flag: `name: archived` / `name: PR #n open, archive after merge` / `name: kept (reason)`.
