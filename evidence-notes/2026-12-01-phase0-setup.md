# 2026-12-01 — Phase 0 setup

## Repo

Created `tinfoil-audit` under `/Users/james/AI`. Raw artifacts go in `tmp/`
(gitignored). Only notes and hashes are committed.

## Scope

Inference API, holistic: Mac proxy app + `tinfoil-rs` + router/model enclaves +
raw evidence. One-time kick-the-tires review, not a repeatable client process.

## Versions recorded

- `tinfoil-proxy` main @ `5edb8823fdf4830478b487d7e4965cf531eb529e`,
  tag `v0.3.0-rc.8`, 2026-11-24.
- `tinfoil-go` v0.17.0-rc.11 (verifier used by the proxy).
- `encrypted-http-body-protocol` v0.6.0.
- `tinfoil-rs` v0.2.3 @ `2ff76e8`.
- Installed Mac app version: TBD.

## Network allowlist

`*.tinfoil.sh`, `github.com/tinfoilsh/*` (+ `api.github.com`,
`raw.githubusercontent.com` for those repos). Approved upstream trust sources:
`kdsintf.amd.com`, `tuf-repo-cdn.sigstore.dev` /
`github.com/sigstore/root-signing`, optional `rekor.sigstore.dev`.

## Next

Phase 1: complete the path map and capture the real network destinations.
