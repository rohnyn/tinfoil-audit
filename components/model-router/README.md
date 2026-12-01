# Model router

- Repo: `tinfoilsh/confidential-model-router`
- Pinned: `v0.0.180` @ `fe157415bba3089a7bd28a3acfe2518423e3b853`
- Role: first enclave the client verifies. Decrypts prompts, routes to model
  enclaves, does billing and tool work.

## Why this hop matters most

It sees plaintext. The client verifies only this enclave; trust in every model
enclave flows through the router's released code. A bug here breaks the whole
promise.

## What it sees

- Full prompt and response bodies.
- API key and account identity.
- Model name, routing, token counts.

## Source audit checklist

- [ ] Prompt handling: where body bytes live, for how long, what gets logged.
- [ ] Model-to-repo map is compiled into the binary and covered by the
      measurement. Confirm no runtime override.
- [ ] Downstream verification: hardware quote, Sigstore bundle, measurement
      compare, TLS key pin, freshness. Confirm order and fail-closed.
- [ ] Re-verification on key change and periodic re-check; stop on expiry.
- [ ] Billing/usage records: exact fields. Confirm no prompt or response text.
- [ ] Every egress destination and its payload. Compare to the spec's closed
      set.
- [ ] Error paths do not echo prompt content.
- [ ] Tool enclaves (web search, docs) are only reached when enabled.
- [ ] `.well-known/tinfoil-proxy` manifest reflects the verified set.

## Status

Not started. Phase 3, priority 4 (highest attention).
