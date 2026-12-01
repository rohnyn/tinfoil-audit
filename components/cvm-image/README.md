# CVM image

- Repo: `tinfoilsh/cvmimage`
- Pinned: `platform-v0.1.15` @ `ba6affd593d6ef561b4cdf4765f7acf0f70247b0`
  (confirm against the version the router/model releases pin)
- Role: the shared confidential VM. Firmware boots this, and the CPU measures it.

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
