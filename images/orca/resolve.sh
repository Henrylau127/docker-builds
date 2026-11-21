#!/usr/bin/env bash
set -euo pipefail

asset() {
    local repo="$1" name="$2"
    curl -fsSL --retry 3 "https://api.github.com/repos/$repo/releases/latest" |
        jq -er --arg name "$name" '
            .tag_name as $tag |
            .assets[] | select(.name == $name) |
            [$tag, (.digest | sub("^sha256:"; ""))] | @tsv'
}

orca=$(asset stablyai/orca orca-server-linux-x64.tar.gz)
omp=$(asset can1357/oh-my-pi omp-linux-x64)
IFS=$'\t' read -r orca_tag orca_sha <<<"$orca"
IFS=$'\t' read -r omp_tag omp_sha <<<"$omp"

codex=$(curl -fsSL --retry 3 'https://registry.npmjs.org/@openai%2fcodex/latest' | jq -er .version)
installer=$(curl -fsSL --retry 3 'https://cursor.com/install')
cursor=$(sed -nE 's@.*https://downloads\.cursor\.com/lab/([0-9]{4}\.[0-9]{2}\.[0-9]{2}-[0-9a-f]+)/.*@\1@p' <<<"$installer" | sort -u)
base=$(docker buildx imagetools inspect docker.io/library/node:24-bookworm-slim | awk '$1 == "Digest:" && !seen++ {print $2}')

[[ "$orca_tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ && "$omp_tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ "$orca_sha" =~ ^[0-9a-f]{64}$ && "$omp_sha" =~ ^[0-9a-f]{64}$ ]]
[[ "$codex" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$cursor" =~ ^[0-9]{4}\.[0-9]{2}\.[0-9]{2}-[0-9a-f]+$ ]]
[[ "$base" =~ ^sha256:[0-9a-f]{64}$ ]]

printf 'NODE_IMAGE=docker.io/library/node:24-bookworm-slim@%s\n' "$base"
printf 'ORCA_TAG=%s\nORCA_SHA256=%s\nOMP_TAG=%s\nOMP_SHA256=%s\nCODEX_VERSION=%s\nCURSOR_VERSION=%s\n' \
    "$orca_tag" "$orca_sha" "$omp_tag" "$omp_sha" "$codex" "$cursor"
