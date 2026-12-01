# CVM image

- Repo: `tinfoilsh/cvmimage`
- Role: the shared confidential VM. Firmware boots this, and the CPU measures it.

## Pinned versions in our path

Each enclave pins its own CVM version in `tinfoil-config.yml`. We have three:

| Hop | Version | Commit |
| - | - | - |
| Router | `v0.14.19` | `58d570cca75ed207edfd9a2a56f6846dd80de2bf` |
| Web search / doc upload / PII filter | `v0.14.15` | `eaa503d742d1613c9fb6bbc19895d781e164f8a6` |
| Deepseek model | `v0.14.17` | `1dd522d3c09f30585d0a577b9989309e4199c565` |
| Safeguard model | `v0.11.0` | `a4dbce07f5b0efbee1df678026db538eba66a613` |

These are different measured substrates. A check on one does not cover another.

## What it contains

- Kernel, initrd, root filesystem.
- Tinfoil runtime binaries: boot, PID 1, container manager, egress, shim,
  volume worker.
- NVIDIA modules and `nvattest`.
- Runtime policy: containerd, Docker, nftables, NVIDIA config.

## Source audit checklist

- [ ] Additive build: every shipped file is declared; no undeclared paths.
- [ ] Reproducible build: rebuild and match `vmlinuz`, `initrd`, `raw`,
      `roothash`.
- [ ] External inputs are hash-pinned in `nix/*.lock` and `nix/*.nix`.
- [ ] Boot checks config hash from the kernel command line.
- [ ] Boot verifies model weight dm-verity root before mounting.
- [ ] Boot verifies GPU attestation and aborts on failure.
- [ ] No shell, no SSH, no operator path; module loading disabled before
      workload start.
- [ ] Default-deny firewall; only declared ports and egress.
- [ ] Runtime policy disables inter-container communication and excess
      capabilities.
- [ ] Ephemeral disk; no writable partition.

## Status

Not started. Phase 3, priority 6.
