# 2026-12-01 — Phase 0 pinned clones

## Goal

Put every in-path source repo on disk at a pinned commit, so all later review is
reproducible.

## Method

`scripts/clone-repos.sh` clones into `repos/` (gitignored) and fails if HEAD
does not equal the pinned commit.

## Result

| Clone | HEAD | Exact tag |
| - | - | - |
| tinfoil-proxy | `07dedede9e0b3529bc58b184e0f996ef3a8d937d` | `v0.2.9` |
| tinfoil-go | `03e8fc1399cc1fc5241a4514bf6b849f67baa286` | `v0.16.2` |
| tinfoil-rs | `2ff76e82fc13ae195551c52b232f15d72e6d4821` | `v0.2.3` |
| confidential-model-router | `fe157415bba3089a7bd28a3acfe2518423e3b853` | `v0.0.180` |
| cvmimage (router) | `58d570cca75ed207edfd9a2a56f6846dd80de2bf` | `v0.14.19` |
| cvmimage (tools) | `eaa503d742d1613c9fb6bbc19895d781e164f8a6` | `v0.14.15` |
| cvmimage (model) | `1dd522d3c09f30585d0a577b9989309e4199c565` | `v0.14.17` |
| cvmimage (safeguard) | `a4dbce07f5b0efbee1df678026db538eba66a613` | `v0.11.0` |
| edk2 | `95e474dc3ec369b171db493e4a8323ec0864ad70` | `v0.0.5` |
| encrypted-http-body-protocol | `6de58891fd9166508047ec3f88e5cc4796d9932b` | `v0.4.1` |
| measure-image-action | `0cd3f814c8bf35428103efa136005cc17310747a` | `v0.14.3` |
| confidential-websearch | `9c500e4b90f46c6936c6633865fd76df9c99dc8f` | `v0.5.18` |
| confidential-doc-upload | `55da27b1ac0a6da3dd91313b07f015a970daaa42` | `v0.0.40` |
| confidential-deepseek-v4-1-flash | `e86525bcefa2eded51b41d24fe242ad5b916e4e3` | `v0.0.10+b200` |
| confidential-pii-cpu | `05ca0ee19c9d06e62eb6463a000db9bef36391a2` | `v0.4.0` |
| confidential-gpt-oss-safeguard-120b | `37329e0beaba5e52017d884928406789e8557553` | `v0.0.10` |

Note: the edk2 tag ref points at an annotated tag object (`c3c54b74`); the
commit is `95e474dc`. The script pins the commit.

## Verify

```sh
cd repos && for d in */; do
  printf '%-38s %s  %s\n' "${d%/}" \
    "$(git -C "$d" rev-parse HEAD)" \
    "$(git -C "$d" describe --tags --exact-match 2>/dev/null || echo '(no exact tag)')"
done
```

## Open

- Tool enclaves are in scope. Only called if we enable tools.
- Model: `deepseek-v4-1-flash` (repo `confidential-deepseek-v4-1-flash`
  `v0.0.10+b200`).
- Four CVM versions are in the path and all are pinned above.
