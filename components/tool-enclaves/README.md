# Tool enclaves

Tool services the router can call when a tool is used. They see query, document,
or fetched-page content, so they are in scope.

## Web search

- Repo: `tinfoilsh/confidential-websearch`
- Pinned: `v0.5.18` @ `9c500e4b90f46c6936c6633865fd76df9c99dc8f`

The search query, fetch URLs, and search arguments go to Exa. The exit is
one-hop anonymized: no account id, no device address.

Verify:
- [ ] What query and arguments are forwarded.
- [ ] Exact Exa endpoint and payload fields.
- [ ] ZDR claim is enforced by the request, not just the provider's promise.
- [ ] No query content in logs or metrics.
- [ ] Model-authored queries can encode conversation content. Confirm the
      boundary and decide if that is acceptable.

## PII filter (called by web search)

- Repo: `tinfoilsh/confidential-pii-cpu`
- Pinned: `v0.4.0` @ `05ca0ee19c9d06e62eb6463a000db9bef36391a2`
- Called by: the web search enclave (`PII_ENCLAVE`), not the router.

The router never dials this enclave. Web search redacts the outgoing query
before sending it to Exa. `ENABLE_PII_CHECK` defaults to true. If the PII check
errors, the search fails instead of sending the query.

Verify:
- [ ] Which spans are redacted, and which are missed.
- [ ] Fail-closed: a filter error never sends the raw query.
- [ ] Model used is `openai/privacy-filter` at the pinned commit.
- [ ] Redaction output is not logged with the original text.
- [ ] Timeouts and partial failures.

## Safeguard model (called by web search)

- Repo: `tinfoilsh/confidential-gpt-oss-safeguard-120b`
- Pinned: `v0.0.10` @ `37329e0beaba5e52017d884928406789e8557553`
- Called by: the web search enclave (`SAFEGUARD_MODEL`), for prompt-injection
  checks on fetched pages.

Verify:
- [ ] What fetched content is sent to it and what comes back.
- [ ] When checks run (all pages vs ranked subset).
- [ ] Failure behavior: does it fail open or closed?
- [ ] No page content logged or exported.

## Document upload

- Repo: `tinfoilsh/confidential-doc-upload`
- Pinned: `v0.0.40` @ `55da27b1ac0a6da3dd91313b07f015a970daaa42`

Documents are converted inside the enclave. Verify:
- [ ] Where uploaded bytes live and for how long.
- [ ] Any external conversion or storage call.
- [ ] Logging and error output.
- [ ] Persistence: none after the request.

## Status

Not started. Phase 3, priority 6. The web-search route matters only if we enable
web search.
