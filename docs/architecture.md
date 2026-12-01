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
| Mac proxy app | **v0.2.9**, commit `07dedede9e0b3529bc58b184e0f996ef3a8d937d` | latest stable release, 2026-10-27; Electron app in `tinfoil-proxy/app` |
| `tinfoil-proxy` source | tag `v0.2.9` @ `07dedede` | this is what to audit, **not** `main` |
| `tinfoil-go` (verifier) | `v0.16.2` | verifier used by the installed proxy |
| EHBP lib | `v0.4.1` | installed proxy |
| Go toolchain | `go1.27.3` | from embedded build info |

Note: `main` is at `5edb882` / `v0.3.0-rc.8` and has flags the installed build
lacks (`--transport`, `--config`, `--handshake`). Do not audit `main` as if it
were what we run.

Selected inference target: model `deepseek-v4-1-flash` served by
`confidential-deepseek-v4-1-flash` `v0.0.10+b200`. Tool enclaves in scope.
The path uses three CVM versions (see `components/cvm-image/README.md`).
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

- ~~Does the Mac app run the same pinned source version we audited?~~ Resolved:
  v0.2.9 @ `07dedede`, verifier `tinfoil-go v0.16.2`.
- Does the proxy use the attestation bundle proxy (one-shot) or individual
  proxies? Which does `tinfoil-go` call?
- What exactly does `/verification-document` prove, and can a local process
  fake it?
- Is the router's freshness check (7-day witness) active in this build?
