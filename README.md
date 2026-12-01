# Epistetechnician/renovate-config

Shared Renovate preset (`default.json`) and self-hosted runner (`.github/workflows/renovate-self-hosted.yml`) for Epistetechnician public and private repositories.

## Policy Highlights
- `minimumReleaseAge: "7 days"` with `internalChecksFilter: "strict"` (supply-chain quarantine)
- `osvVulnerabilityAlerts: true` (immediate security PRs bypassing the 7-day hold)
- `helpers:pinGitHubActionDigests` + `docker:pinDigests`
- `automerge: false` so every PR still passes CI and `abzu-guard`
- Grouped minor/patch updates for Cargo, Python, Node, and GitHub Actions

## Setup (One-Time)
1. Create a fine-grained PAT (or GitHub App token) with `Contents: Read & Write`, `Pull requests: Read & Write`, `Issues: Read & Write`, `Workflows: Read & Write` on the target repositories.
2. Add it as repository secret `RENOVATE_TOKEN` on `Epistetechnician/renovate-config`.
3. Test with Actions -> **Self-Hosted Renovate Runner** -> `dry_run: lookup`.
