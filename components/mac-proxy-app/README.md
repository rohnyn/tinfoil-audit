# Mac Tinfoil Proxy app

Source: `tinfoilsh/tinfoil-proxy`, Apache-2.0, tag `v0.2.9` @
`07dedede9e0b3529bc58b184e0f996ef3a8d937d` (published 2026-10-27). This is the
latest stable and what is installed. `main` is `v0.3.0-rc.8` and differs.

## Installed artifacts

| Artifact | Version / hash | Match |
| - | - | - |
| `/Applications/Tinfoil Proxy.app` | `0.2.9`, bundle `sh.tinfoil.proxy` | signed by Tinfoil, Inc (`8KSH668LZT`) |
| app-embedded binary (universal) | `v0.2.9`, rev `07dedede`, sha256 `7e9e0ee9…` | not yet matched to a published asset (F-010) |
| `/usr/local/bin/tinfoil-proxy` (arm64) | `v0.2.9`, rev `07dedede`, sha256 `6b526fe3…` | matches v0.2.9 `darwin-arm64` in `SHA256SUMS` (F-009) |

Verifier: `tinfoil-go v0.16.2`. EHBP: `v0.4.1`. Toolchain: `go1.27.3`.
The installed CLI has no `--version` flag; version is read from embedded build
info (`vcs.revision`).

It is two pieces:

- a single Go binary (repo root) that runs the verified local proxy;
- an optional Electron menu-bar app in `app/` that runs the same binary.

## What it does (from source)

- Listens on `127.0.0.1:3301` by default. Local hop is plain HTTP, no auth.
  `--bind` to a non-loopback address is allowed with a warning.
- Exposes an OpenAI-compatible endpoint at `/v1`, forwards to a verified router
  enclave. Default repo: `tinfoilsh/confidential-model-router`.
- Default transport is TLS, pinned to the attested key. `--transport ehbp`
  seals request/response bodies and leaves headers (including API key) visible.
- `sealed_response_guard.go`: in EHBP mode, a response to a sealed request that
  the enclave did not seal gets withheld and replaced with a proxy-written
  error. Bodyless requests/responses are not sealed and pass through.
- `GET /verification-document` returns a `verificationSummary`: enclave, repo,
  project, release tag, release digest, platform, TLS key fingerprint,
  verified-at, expiry. Served by the local proxy.
- Verification comes from `tinfoil-go/verify` v0.17.0-rc.11 (V3 beta). It
  reports `FreshnessExpiresAt`, `CodeTag`, `CodeDigest`, `Config`.
- Handshake mode (`--handshake`) lets the app wait for a `go` line on stdin.

## Trust/supply-chain notes

- `install.sh` checks the downloaded binary against the SHA-256 from the GitHub
  release API, fetched via Tinfoil's GitHub proxy. Integrity only, no signature.
  Provenance check is manual (`gh attestation verify`).
- Desktop updates authenticate the release's Sigstore attestation. But the
  README says the first release containing the updater was installed by the
  previous version without verification.
- Release is currently an RC (`v0.3.0-rc.8`). Record the installed app's real
  version.

## Source audit checklist

- [ ] Host header validation and DNS-rebinding protection (`--disable-host-check`
      off by default).
- [ ] Redirect handling: no following to another host.
- [ ] Verification failure is fail-closed; request is never forwarded.
- [ ] `/verification-document` reflects the live verified state.
- [ ] Headers added or stripped before forwarding; API key path.
- [ ] Logging: what is logged at each `--verbose`/`--trace` level.
- [ ] Handshake/IPC with the Electron app; no insecure local socket.
- [ ] Updater: signature check, trust root, rollback protection, first-run gap.
- [ ] Install script: integrity vs provenance.
- [ ] App telemetry and network destinations.

## Tests to run (Phase 5/6)

1. Record installed app version + embedded binary hash; compare its source
   commit to the one audited.
2. Network capture: list every destination and payload shape.
3. Fail-closed: wrong host, missing attestation, stale attestation, bad
   measurement. Confirm the request is never forwarded.
4. EHBP on vs off: capture headers; confirm API key visibility difference.
5. `/verification-document`: confirm it matches our raw result; try to fake it
   from a second local process.
6. Updater: confirm signature check, trust root, and rollback protection.
7. Non-loopback bind: confirm the warning and the exposure.
8. Local hop: confirm no auth and what a local process can do with the port.
