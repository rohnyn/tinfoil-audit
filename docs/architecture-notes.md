# Architecture notes — Inference API

Status: initial map from docs, spec, and source read. Not yet tested live.

## Data path

```
Mac Tinfoil Proxy app
  (Electron UI + local Go proxy, TLS pinning by default)
        |
        | plain HTTP on 127.0.0.1:3301 (local, no auth)
        v
confidential-model-router enclave  (inference.tinfoil.sh)
        |
        | verified, encrypted hop (router verifies model attestation)
        v
model enclave  (e.g. confidential-<model>)
```

The router is the first enclave the client verifies. It decrypts request
bodies, does routing, billing, and tool work, then re-verifies and forwards to a
model enclave. So the router is in the TCB and sees plaintext.

## Components and versions (recorded 2026-12-01)

| Component | Version / id | Notes |
| - | - | - |
| Mac proxy app | installed version: TBD | Electron app in `tinfoil-proxy/app`, runs the Go binary |
| `tinfoil-proxy` source | `main` @ `5edb8823fdf4830478b487d7e4965cf531eb529e`, tag `v0.3.0-rc.8` | 2026-11-24 |
| `tinfoil-go` (verifier) | `v0.17.0-rc.11` | V3 verifier: exposes `Config()`, `CodeTag()`, `CodeDigest()`, `FreshnessExpiresAt()` |
| EHBP lib | `v0.6.0` | used only in `--transport ehbp` |
| `tinfoil-rs` | `v0.2.3` @ `2ff76e8` | local checkout at `/Users/james/AI/tinfoil-rs` |
| Model under test | TBD | record model id + release tag/digest |
| Enclave host | `/well-known/tinfoil-proxy` will name admitted set | TBD |

## Trust edges

| Edge | Verified by | Evidence |
| - | - | - |
| Proxy app -> router enclave | `tinfoil-go/verify` in the proxy | AMD report + Sigstore release + TLS key pin |
| Router -> model enclave | router's released code | router verifies hardware + Sigstore + measurement, per docs |
| Release -> measurement | GitHub Actions + Sigstore + Rekor | signed in-toto statement |
| Measurement -> source | reproducible build | `cvmimage` Nix build; per-repo builds TBD |

## Network destinations to confirm

From the spec's "closed set" claim and source:

- `atc.tinfoil.sh` — router discovery
- `inference.tinfoil.sh` — router enclave
- `github-proxy.tinfoil.sh` — release + bundle cache
- `kds-proxy.tinfoil.sh` — AMD VCEK cache
- model enclave hosts — from router manifest
- Tinfoil backend — usage/billing egress from router
- updater endpoints — app auto-update

Phase 1 task: capture the real list from the running app and compare.

## Open questions

- Does the Mac app run the same pinned source version we audited, or a different
  build? Record the installed app version and its embedded binary hash.
- Does the proxy use the attestation bundle proxy (one-shot) or individual
  proxies? Which does `tinfoil-go` call?
- What exactly does `/verification-document` prove, and can a local process
  fake it?
- Is the router's freshness check (7-day witness) active in this build?
