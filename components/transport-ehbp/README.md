# Transport: EHBP

- Repo: `tinfoilsh/encrypted-http-body-protocol`
- Pinned: `v0.4.1` @ `6de58891fd9166508047ec3f88e5cc4796d9932b`
- Role: seals request and response bodies to the attested HPKE key. Optional in
  the installed build.

## Scope note

The installed v0.2.9 CLI has no `--transport` flag, so TLS pinning is the
primary mode. EHBP may still be used internally by `tinfoil-go`; confirm in
Phase 3. If we use a backend proxy later, EHBP becomes load-bearing.

## Source audit checklist

- [ ] Chunk framing and per-chunk AEAD auth.
- [ ] Receiver stops at the first invalid chunk.
- [ ] Partial-body behavior: caller must read to completion before acting.
- [ ] No authenticated end marker; trailing-chunk removal is undetectable. What
      does that mean for us?
- [ ] Replay is not prevented. What does that mean for us?
- [ ] No forward secrecy. Accept or mitigate.
- [ ] Headers, method, path, timing, size, status stay visible. API key is in
      headers.
- [ ] Client accepts a response only after a chunk authenticates; redirects are
      rejected; unauthenticated errors are withheld.

## Status

Not started. Phase 3, priority 7.
