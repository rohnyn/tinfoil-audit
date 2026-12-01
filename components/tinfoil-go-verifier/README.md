# tinfoil-go verifier

- Repo: `tinfoilsh/tinfoil-go`
- Pinned: `v0.16.2` @ `03e8fc1399cc1fc5241a4514bf6b849f67baa286`
- Used by: the local Go proxy in the Mac app (v0.2.9)

## Role

Gates our data. It fetches the release evidence, fetches the enclave
attestation, verifies both, compares measurements, and pins TLS. If it is
wrong, nothing downstream matters.

## What it sees

- The release metadata and Sigstore bundle.
- The enclave attestation document.
- The TLS certificate and its SANs.
- Our API key in request headers (after verification).

## Source audit checklist

- [ ] Attestation chain: AMD report signature, VCEK -> ASK -> ARK, pinned root.
- [ ] Guest policy: debug, migration, VMPL, provisional firmware, TCB minimums.
- [ ] Sigstore: DSSE, GitHub identity, Rekor inclusion, Fulcio, trust root.
- [ ] Measurement comparison cannot be skipped.
- [ ] TLS SPKI pin matches `report_data`; `.hpke.` and `.hatt.` SAN checks.
- [ ] Freshness: max age, witness handling, expiry.
- [ ] No fallback to an unverified connection on error.
- [ ] No TOCTOU between verify and connect.
- [ ] Proxy material (attestation bundle proxy, GitHub proxy, KDS proxy) cannot
      change the outcome.
- [ ] Release pinning: tag/digest support and defaults.

## Status

Not started. Phase 3, priority 1.
