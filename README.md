# Tinfoil Audit

Our own verification of Tinfoil's inference API, from our machine to the
hardware chip.

Goal: decide, on evidence we produce, whether this is safe for sensitive,
highly confidential tasks. This is a deep one-time "kick the tires" review, not
a repeatable client onboarding process.

## What we verify

Every hop in the path:

```
Mac proxy app -> local Go proxy -> Go verifier -> TLS pinned connection
  -> router enclave -> model enclave -> model server -> weights
  -> GPU (CC) -> CPU (AMD SEV-SNP)
```

See `PLAN.md` section 3 for the repository and commit behind each hop.

## Rules

- We produce our own verification. Their code is a cross-check, not the proof.
- Raw artifacts go in `artifacts/` (gitignored). Only notes and hashes are
  committed.
- Source clones go in `repos/` (gitignored), pinned by commit SHA.
- Every evidence note is retraceable: inputs, commands, outputs, hashes.
- Fail loud. A test that can't tell pass from fail is a failed test.

## Network allowlist

- `*.tinfoil.sh`
- `github.com/tinfoilsh/*`, `api.github.com`, `raw.githubusercontent.com` for
  those repos
- Approved upstream trust sources:
  - AMD KDS: `kdsintf.amd.com`
  - Sigstore: `tuf-repo-cdn.sigstore.dev`, `github.com/sigstore/root-signing`
  - Rekor (optional): `rekor.sigstore.dev`

Anything else needs a yes first.

## Layout

- `PLAN.md` — the audit plan and phases
- `docs/` — architecture, threat model, findings, decision
- `components/` — one folder per hop, with source-audit notes
- `raw-verifier/` — our own from-scratch evidence checks
- `evidence/` — committed, retraceable notes and hashes
- `scripts/` — reproducible clone and check scripts
- `repos/` — gitignored pinned source clones
- `artifacts/` — gitignored raw captures

## Start here

```sh
./scripts/clone-repos.sh   # populate repos/ at pinned commits
```
