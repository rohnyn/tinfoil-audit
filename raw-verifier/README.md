# verify/ — our own raw verifier

Purpose: check Tinfoil's evidence without calling their SDK. Their code is a
cross-check, not the proof.

## Checks

1. Fetch `/.well-known/tinfoil-attestation` from the enclave.
2. Gunzip and parse the SEV-SNP report by field offsets; assert each field.
3. Guest policy: debug off, migration off, VMPL 0, no provisional firmware,
   minimum TCB.
4. Fetch VCEK for `chip_id` from AMD KDS directly. Verify report signature,
   then VCEK -> ASK -> ARK with ARK pinned by SPKI hash.
5. `report_data[0..32]` = TLS key hash; `report_data[32..64]` = HPKE key.
6. Open TLS with OpenSSL. Hash the leaf cert SPKI. Compare to `report_data[0..32]`.
7. Decode `.hatt.` SANs. Compare to `sha256(format + body)` of the exact
   attestation JSON we fetched.
8. Read release tag + digest from GitHub directly.
9. Fetch the Sigstore bundle from GitHub.
10. Verify DSSE signature, GitHub Actions identity, Rekor inclusion, Fulcio
    chain, trusted root.
11. Compare signed measurement to the enclave measurement.

## Upstream trust sources (approved)

- AMD KDS: `kdsintf.amd.com` (not `kds-proxy.tinfoil.sh`).
- Sigstore trusted root: `tuf-repo-cdn.sigstore.dev` or
  `github.com/sigstore/root-signing` (not Tinfoil's vendored copy).
- Rekor: `rekor.sigstore.dev` only if we verify inclusion ourselves.

## Language choice

TBD. Prefer Python for fast, readable checks with well-known crypto libs, or Go
reusing only upstream sigstore/sev libraries. We must not import Tinfoil's
verifier for the independent path.
