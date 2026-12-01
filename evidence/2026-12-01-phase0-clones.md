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
| cvmimage | `ba6affd593d6ef561b4cdf4765f7acf0f70247b0` | `platform-v0.1.15` |
| edk2 | `95e474dc3ec369b171db493e4a8323ec0864ad70` | `v0.0.5` |
| encrypted-http-body-protocol | `6de58891fd9166508047ec3f88e5cc4796d9932b` | `v0.4.1` |
| measure-image-action | `0cd3f814c8bf35428103efa136005cc17310747a` | `v0.14.3` |
| confidential-websearch | `9c500e4b90f46c6936c6633865fd76df9c99dc8f` | `v0.5.18` |
| confidential-doc-upload | `55da27b1ac0a6da3dd91313b07f015a970daaa42` | `v0.0.40` |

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

- Model enclave repo and tag: chosen in Phase 0, once we pick the model.
- CVM ref: confirm against the config the router/model releases pin.
- Tool enclaves are now cloned and in scope. Only called if we enable tools.
