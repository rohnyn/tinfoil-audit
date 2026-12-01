# Build and supply chain

- Repo: `tinfoilsh/measure-image-action`
- Pinned: `v0.14.3` @ `0cd3f814c8bf35428103efa136005cc17310747a`
- Plus the release workflows in each component repo.

## Role

Connects source to the measurement the enclave attests to. If this is wrong,
attestation proves the wrong thing.

## Source audit checklist

- [ ] Release workflow: create release from the intended commit, build, put the
      exact image digest in the config, publish against the tag.
- [ ] Only required permissions; no mutable action references.
- [ ] No alternate publish path that could ship different bytes.
- [ ] Explicit contents: no recursive globbing that quietly adds packages.
- [ ] Attestation binds config bytes, image digest, runtime manifest, and
      platform evidence.
- [ ] Sigstore identity check: repo, tag/ref, workflow, builder.
- [ ] Tagged config contains no placeholder image reference.
- [ ] Release artifacts (`tinfoil.hash`, deployment JSON, bundle) are fetched
      and checked independently from GitHub, not via Tinfoil's proxy.
- [ ] Old releases cannot be substituted (rollback).

## Status

Not started. Phase 3, priority 8.
