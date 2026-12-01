#!/bin/bash
# Usage: recover.sh <tag> [skip-repo] [skip-docker]
set -euo pipefail
tag=$1; shift
args=(-f "ref=$tag")
for s in "$@"; do args+=(-f "$s=true"); done
gh workflow run create_release.yml --repo ClickHouse/ClickHouse --ref master "${args[@]}"
sleep 10
gh run list --repo ClickHouse/ClickHouse --workflow create_release.yml --event workflow_dispatch --limit 1 --json url --jq '.[0].url'
