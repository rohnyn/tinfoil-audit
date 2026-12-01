#!/usr/bin/env bash
# Clone every in-path repo at a pinned commit.
# Clones go to repos/ (gitignored). Pinned by SHA, never by tag.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPOS="$ROOT/repos"
mkdir -p "$REPOS"

clone_at() {
  local name="$1" url="$2" sha="$3"
  if [ ! -d "$REPOS/$name/.git" ]; then
    git clone --quiet --filter=blob:none "$url" "$REPOS/$name"
  fi
  git -C "$REPOS/$name" fetch --quiet --tags origin
  local target
  target="$(git -C "$REPOS/$name" rev-parse --verify "$sha^{commit}")"
  git -C "$REPOS/$name" checkout --quiet "$target"
  local head
  head="$(git -C "$REPOS/$name" rev-parse HEAD)"
  if [ "$head" != "$target" ]; then
    echo "MISMATCH $name: wanted $target got $head" >&2
    exit 1
  fi
  printf '%-38s %s\n' "$name" "$head"
}

echo "Cloning pinned sources into $REPOS"
clone_at tinfoil-proxy                    https://github.com/tinfoilsh/tinfoil-proxy                    07dedede9e0b3529bc58b184e0f996ef3a8d937d
clone_at tinfoil-go                       https://github.com/tinfoilsh/tinfoil-go                       03e8fc1399cc1fc5241a4514bf6b849f67baa286
clone_at tinfoil-rs                       https://github.com/tinfoilsh/tinfoil-rs                       2ff76e82fc13ae195551c52b232f15d72e6d4821
clone_at confidential-model-router        https://github.com/tinfoilsh/confidential-model-router        fe157415bba3089a7bd28a3acfe2518423e3b853
clone_at cvmimage-0.11.0                  https://github.com/tinfoilsh/cvmimage                         a4dbce07f5b0efbee1df678026db538eba66a613
clone_at cvmimage-0.14.15                 https://github.com/tinfoilsh/cvmimage                         eaa503d742d1613c9fb6bbc19895d781e164f8a6
clone_at cvmimage-0.14.17                 https://github.com/tinfoilsh/cvmimage                         1dd522d3c09f30585d0a577b9989309e4199c565
clone_at cvmimage-0.14.19                 https://github.com/tinfoilsh/cvmimage                         58d570cca75ed207edfd9a2a56f6846dd80de2bf
clone_at edk2                             https://github.com/tinfoilsh/edk2                             95e474dc3ec369b171db493e4a8323ec0864ad70
clone_at encrypted-http-body-protocol     https://github.com/tinfoilsh/encrypted-http-body-protocol     6de58891fd9166508047ec3f88e5cc4796d9932b
clone_at measure-image-action             https://github.com/tinfoilsh/measure-image-action             0cd3f814c8bf35428103efa136005cc17310747a
clone_at confidential-websearch           https://github.com/tinfoilsh/confidential-websearch           9c500e4b90f46c6936c6633865fd76df9c99dc8f
clone_at confidential-doc-upload          https://github.com/tinfoilsh/confidential-doc-upload          55da27b1ac0a6da3dd91313b07f015a970daaa42
clone_at confidential-deepseek-v4-1-flash https://github.com/tinfoilsh/confidential-deepseek-v4-1-flash e86525bcefa2eded51b41d24fe242ad5b916e4e3
clone_at confidential-pii-cpu             https://github.com/tinfoilsh/confidential-pii-cpu             05ca0ee19c9d06e62eb6463a000db9bef36391a2
clone_at confidential-gpt-oss-safeguard-120b https://github.com/tinfoilsh/confidential-gpt-oss-safeguard-120b 37329e0beaba5e52017d884928406789e8557553

echo "Done. All in-path repos are pinned."
