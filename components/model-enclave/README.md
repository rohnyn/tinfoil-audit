# Model enclave

- Repo: TBD (`tinfoilsh/confidential-<model>`), chosen in Phase 0
- Pinned: release tag/digest TBD
- Role: runs the model server and weights. Sees the prompt.

## What it sees

- Full prompt and response bodies.
- Model state and prompt cache.

## Source audit checklist

- [ ] `tinfoil-config.yml`: CVM version, image digest, weights commitment,
      resources, GPU settings.
- [ ] Container image is digest-pinned and built by the named workflow.
- [ ] Model server code: request/response logging, metrics, error output.
- [ ] Weights: dm-verity root matches the config; `modelwrap` provenance.
- [ ] GPU config: CC mode on; what the config allows across GPU links.
- [ ] Prompt cache: memory only, scoped, never persisted or exported.
- [ ] Egress: none beyond the router, unless a tool is enabled.

## Status

Blocked on model choice. Phase 3, priority 5.
