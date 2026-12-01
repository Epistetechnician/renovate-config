#!/usr/bin/env bash
set -euo pipefail

# 1. Create and push Epistetechnician/renovate-config (idempotent)
if ! gh repo view Epistetechnician/renovate-config >/dev/null 2>&1; then
  gh repo create Epistetechnician/renovate-config --public \
    --description "Shared Renovate preset & self-hosted runner for Epistetechnician public and private repositories"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SCRIPT_DIR"
git remote remove origin 2>/dev/null || true
git remote add origin https://github.com/Epistetechnician/renovate-config.git
git push -u origin main

# 2. Open .github/renovate.json PRs across all 16 core public & private repos
REPOS=(
  "abzu"
  "playbox-private"
  "strata-hub"
  "tessera"
  "veriloop"
  "formasec"
  "patelshaan-lab"
  "playbox"
  "patelshaan"
  "hermes-agent"
  "hermes-playbox-plugin"
  "unkernel"
  "homebrew-playbox"
  "composed-zk-benchmark-os"
  "HyperIntel"
  "hyperAI"
)

RENOVATE_JSON='{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["github>Epistetechnician/renovate-config"]
}
'

WORK_ROOT="$(mktemp -d /tmp/renovate-rollout-XXXXXX)"
trap 'rm -rf "$WORK_ROOT"' EXIT

for repo in "${REPOS[@]}"; do
  echo "==> Epistetechnician/$repo"
  if gh api "repos/Epistetechnician/$repo/contents/.github/renovate.json" >/dev/null 2>&1 || \
     gh api "repos/Epistetechnician/$repo/contents/renovate.json" >/dev/null 2>&1; then
    echo "    already has renovate config; skipping"
    continue
  fi
  default_branch="$(gh repo view "Epistetechnician/$repo" --json defaultBranchRef --jq '.defaultBranchRef.name')"
  clone_dir="$WORK_ROOT/$repo"
  git clone --depth 1 --branch "$default_branch" "https://github.com/Epistetechnician/$repo.git" "$clone_dir" >/dev/null 2>&1
  (
    cd "$clone_dir"
    git checkout -b chore/enable-renovate
    mkdir -p .github
    printf '%s' "$RENOVATE_JSON" > .github/renovate.json
    git add .github/renovate.json
    git commit -m "chore: onboard repo to shared Epistetechnician Renovate preset"
    git push -u origin chore/enable-renovate
    gh pr create -R "Epistetechnician/$repo" \
      --base "$default_branch" \
      --head chore/enable-renovate \
      --title "chore: onboard to shared Renovate preset" \
      --body "Adds \`.github/renovate.json\` extending \`github>Epistetechnician/renovate-config\` (7-day release quarantine, OSV security alerts, digest-pinned Actions/Docker, \`automerge: false\`)."
  )
done

echo "Done. Next: add RENOVATE_TOKEN secret to Epistetechnician/renovate-config and dispatch renovate-self-hosted.yml."
