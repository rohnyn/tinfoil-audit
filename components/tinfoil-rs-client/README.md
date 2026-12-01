# tinfoil-rs client

- Repo: `tinfoilsh/tinfoil-rs`
- Pinned: `v0.2.3` @ `2ff76e82fc13ae195551c52b232f15d72e6d4821`
- Role: our alternate client, used to cross-check the Go verifier

## Why audit it

Two independent implementations that agree is strong evidence. If Rust and Go
disagree, one is wrong. We already have a local checkout at
`/Users/james/AI/tinfoil-rs`; the pinned clone in `repos/` is the reference.

## Source audit checklist

- [ ] Same checks as the Go verifier (attestation, Sigstore, TLS, measurement).
- [ ] TLS pinning is origin-bound; redirects to other hosts are rejected.
- [ ] EHBP response auth: accept only after a chunk authenticates; reject
      redirects; withhold unauthenticated errors.
- [ ] Embedded AMD chain and Sigstore root match the upstream roots we fetch.
- [ ] Digest/tag pinning: what it supports (`with_measurement` vs release pin).
- [ ] Negative tests cover each check.

## Status

Not started. Phase 3, priority 1 (cross-read with Go).
