# Model enclave

- Selected model id: `deepseek-v4-1-flash`
- Repo: `tinfoilsh/confidential-deepseek-v4-1-flash`
- Pinned: `v0.0.10+b200` @ `e86525bcefa2eded51b41d24fe242ad5b916e4e3` (2026-10-28)
- Role: runs the model server and weights. Sees the prompt.

The router maps each model name to a repo. Different models are different repos
and releases, each with its own config, image, weights, and GPU settings. Some
repos serve several models. Auditing one model does not cover another.

Examples from `repos/confidential-model-router/config.yml`:

| Model id | Repo |
| - | - |
| `gpt-oss-120b` | `confidential-gpt-oss-120b` |
| `glm-5-3` | `confidential-glm5-3-nvfp4` |
| `deepseek-v4-1-flash` | `confidential-deepseek-v4-1-flash` |
| `nomic-embed-text` | `confidential-small-models` |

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
