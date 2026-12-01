# Tinfoil Audit

Our own verification of Tinfoil's inference API architecture.

Goal: decide, on evidence we produce, whether this is safe for sensitive,
highly confidential tasks. This is a deep one-time "kick the tires" review, not
a repeatable client onboarding process.

## Scope

- Mac Tinfoil Proxy app (`tinfoilsh/tinfoil-proxy`)
- Rust client (`tinfoil-rs`)
- Inference API: `inference.tinfoil.sh` (router enclave) and model enclaves
- Raw cryptographic evidence, checked without their SDK

## Rules

- We produce our own verification. Their code is a cross-check, not the proof.
- Raw artifacts go in `tmp/` (gitignored). Only notes and hashes are committed.
- Fail loud. A test that can't tell pass from fail is a failed test.
- Assume compromise for tests: success means it failed at the right layer.

## Network allowlist

- `*.tinfoil.sh`
- `github.com/tinfoilsh/*` and `api.github.com` / `raw.githubusercontent.com`
  for those repos
- Approved upstream trust sources for independent checks:
  - AMD KDS: `kdsintf.amd.com`
  - Sigstore: `tuf-repo-cdn.sigstore.dev`, `github.com/sigstore/root-signing`
  - Rekor (optional): `rekor.sigstore.dev`

Anything else needs a yes first.

## Layout

- `PLAN.md` — the audit plan and phases
- `docs/` — architecture notes, threat model, findings, decision
- `verify/` — our own raw verifier
- `proxy/` — Mac proxy app notes and captures
- `evidence-notes/` — committed summaries and hashes
- `tmp/` — gitignored raw artifacts
