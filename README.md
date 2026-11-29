# flagsmith-flag-debt

An [Agent Skill](https://agentskills.io/specification) that pays down feature-flag debt with the [Flagsmith CLI](https://github.com/Flagsmith/flagsmith-cli).

Point your coding agent at a repo and say "clean up our flag debt". The skill:

1. **Scans** every Flagsmith environment and the code, and prints one line per flag that is either **settled** (same state everywhere, no segment or identity overrides, untouched for N days, still in the code) or **orphan** (not referenced anywhere).
2. **Removes the dead branch** for settled flags, following constants that hold the flag name, and runs the tests.
3. **Opens a PR** with `gh`, after you say yes. The PR body carries the archive commands so reviewers see what happens after merge.
4. **Archives** the flags in Flagsmith (reversible), after you say yes again.

It never enables, disables or deletes a flag. Archiving is the only write.

Built for [Toggle Wars](https://www.wemakedevs.org/hackathons/flagsmith), the Flagsmith hackathon (Track 04 Agent Skills, Track 02 AI Agents).

**Demo video (1:52):** https://youtu.be/ZOSP6w6tC3k. The run in it is a real Claude Code session, transcripts in `run/`, numbers in [RUN.md](RUN.md): 14 agent turns, 3,093 output tokens, two human approvals.

## Install

```sh
brew install Flagsmith/tap/flagsmith   # or: curl -fsSL https://get.flagsmith.com | sh
flagsmith login                        # or export FLAGSMITH_API_KEY
cd your-repo && flagsmith init         # writes flagsmith.json (safe to commit)

# Claude Code
mkdir -p .claude/skills && cp -r /path/to/skills/flagsmith-flag-debt .claude/skills/
# any agent that follows the Agent Skills spec: same folder, same SKILL.md
```

Needs `jq`, `git`, `gh` and `rg` (or `grep`).

## Use

In your agent: *"clean up our flag debt"* or *"find and archive stale feature flags"*.

Or run the scripts yourself:

```sh
skills/flagsmith-flag-debt/scripts/scan.sh --days 30          # candidates only
skills/flagsmith-flag-debt/scripts/scan.sh --days 30 --all    # include keep rows
skills/flagsmith-flag-debt/scripts/refs.sh new_checkout       # file:line of every reference
skills/flagsmith-flag-debt/scripts/pr-body.sh new_checkout    # PR body
skills/flagsmith-flag-debt/scripts/archive.sh new_checkout    # archive, reversible
```

## Why the agent reads so little

Token count is what makes a skill cheap enough to run every week. `scan.sh` makes one `flagsmith api` call per environment, filters it with `jq` down to seven fields, greps once per flag, and prints only the flags that need attention. For the demo project (5 flags, 3 environments) the agent sees 3 lines instead of about 12 KB of JSON. See [RUN.md](RUN.md) for a recorded run with its token count.

## Demo app

`demo-app/` is a small Node service with four flags in code and five in Flagsmith:

| Flag | In Flagsmith | In code | Verdict |
|---|---|---|---|
| `new_checkout` | on in all 3 envs | yes | settled on: keep the two-step checkout |
| `holiday_theme` | off in all 3 envs | yes | settled off: keep the plain theme |
| `legacy_banner` | off everywhere | no | orphan: archive |
| `beta_search` | on in Development only | yes | keep |
| `fast_login` | on everywhere, 1 identity override | yes | keep |

```sh
cd demo-app && npm install && npm test
FLAGSMITH_ENVIRONMENT_KEY=<client key> npm start
```

The demo project was created on the day of the hackathon, so `quiet` is 0 days for every flag; the demo runs `scan.sh --days 0`.

## How Flagsmith is used

Everything goes through the CLI: `flagsmith config` for the project bound by `flagsmith.json`, `flagsmith environment list`, `flagsmith api /api/v1/projects/<id>/features/?environment=<id>` (the one endpoint that returns state, override counts and `last_modified_in_any_environment` in a single call), `flagsmith feature get` for the PR body, and `flagsmith feature update --archive` at the end.

## License

MIT
