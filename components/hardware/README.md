# Hardware

- CPU: AMD SEV-SNP (Genoa), verified through the AMD certificate chain.
- GPU: NVIDIA confidential computing, verified through `nvattest` and chained
  into the CPU report.

## What we can verify

- The SEV-SNP report is signed by a VCEK that chains to the AMD root we pin.
- The VCEK matches the report's `chip_id` and TCB.
- Guest policy: no debug, no migration, VMPL 0, committed firmware, minimum TCB.
- GPU attestation verifies and is linked into the CPU report.

## What we cannot verify

- AMD firmware and silicon are correct.
- No physical or side-channel attack.
- NVIDIA GPU CC is correct, and what the measured config allows across GPU
  links.

These are residual risks, listed in `docs/decision.md`.

## Evidence sources

- AMD KDS: `kdsintf.amd.com` (direct, not Tinfoil's proxy).
- Pinned AMD ARK SPKI fingerprint, checked against AMD's published root.
- GPU evidence: whatever `nvattest` produces inside the enclave, plus the
  vendor chain.

## Status

Not started. Phase 2 and 3.
