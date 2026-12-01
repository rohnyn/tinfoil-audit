# Tool enclaves

Two separate services the router can call when a tool is used. They see query
or document content, so they are in scope.

## Web search

- Repo: `tinfoilsh/confidential-websearch`
- Pinned: `v0.5.18` @ `9c500e4b90f46c6936c6633865fd76df9c99dc8f`

The search query, fetch URLs, and search arguments go to Exa. The exit is
one-hop anonymized: no account id, no device address. The service can mask PII
before the query leaves.

Verify:
- [ ] What query and arguments are forwarded.
- [ ] What masking runs, and what it misses.
- [ ] Exact Exa endpoint and payload fields.
- [ ] ZDR claim is enforced by the request, not just the provider's promise.
- [ ] No query content in logs or metrics.
- [ ] Model-authored queries can encode conversation content. Confirm the
      boundary and decide if that is acceptable.

## Document upload

- Repo: `tinfoilsh/confidential-doc-upload`
- Pinned: `v0.0.40` @ `55da27b1ac0a6da3dd91313b07f015a970daaa42`

Documents are converted inside the enclave. Verify:
- [ ] Where uploaded bytes live and for how long.
- [ ] Any external conversion or storage call.
- [ ] Logging and error output.
- [ ] Persistence: none after the request.

## Status

Not started. Phase 3, priority 6.
