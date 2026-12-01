# Tinfoil Audit — Inference API Holistic Verification

Status: DRAFT for review. Nothing has been executed yet.
Owner: James
Created: 2026-12-01

## 1. Purpose

Decide, on evidence we produce ourselves, whether Tinfoil's inference API is
safe for sensitive, highly confidential tasks.

This is a one-time, deep, "kick the tires" exercise. We are not building a
repeatable onboarding or upgrade process for clients. We want to know how the
architecture really behaves, where it can fail, and what we are trusting.

We verify the whole path, not just one SDK:

- the Mac Tinfoil Proxy app (what we actually run),
- our Rust client (`tinfoil-rs`),
- the inference API itself (`inference.tinfoil.sh` and the model enclaves
  behind it),
- and the raw cryptographic evidence, checked without relying on their code.

## 2. What "independent" means here

We do not take their SDK's word for anything. We fetch the raw material and
check it ourselves:

- the enclave attestation document,
- the AMD SEV-SNP report and certificate chain,
- the TLS certificate and its SAN bindings,
- the Sigstore bundle and Rekor entry,
- the release metadata.

We then compare our result to what the Rust client and the proxy app conclude.
If all three agree, that is strong evidence. If they disagree, that is a
finding.

We also read their source as a cross-check, not as the authority. Their code can
tell us what to test; it cannot be the proof.

## 3. Components under test

| Component | What it is | Why it matters |
| - | - | - |
| Mac Tinfoil Proxy app | Our actual client. Local app that forwards inference traffic through a verified connection. | It holds our API key and is the last hop we control. Its verification, fail-closed behavior, updates, and logging are in scope. |
| `inference.tinfoil.sh` | The confidential model router enclave. | The client verifies this enclave directly. It decrypts request bodies, then re-verifies and forwards to model enclaves. It is in the trusted computing base. |
| Model enclaves | Per-model enclaves behind the router. | They see the plaintext prompt. The client does not verify them directly; the router does. We check that chain. |
| `tinfoil-rs` | Our Rust client. | We may use it, or use it only as a cross-check. Its verifier logic is in scope. |
| `cvmimage` | The shared confidential VM image. | Kernel, initrd, runtime, and policy for every enclave. It is the substrate TCB. |
| Release + build pipeline | GitHub Actions, Sigstore, `tinfoil-config.yml`. | Connects source to the measurement the enclave attests to. |

## 4. Ground rules

- **Network allowlist.** Only `*.tinfoil.sh` and `github.com/tinfoilsh/*`
  unless explicitly approved. See open questions on AMD and Sigstore roots.
- **No third-party audits.** We do not rely on or search for other people's
  assessments. We produce our own.
- **Evidence discipline.** Every claim links to a raw artifact plus the check
  we ran on it. Raw artifacts go in a gitignored `tmp/` folder. Only notes and
  hashes get committed.
- **Fail loud.** A test that can't distinguish pass from fail is a failed test.
- **Assume compromise for tests.** We try to make verification fail. Success
  means it failed correctly and at the right layer.

## 5. Repo layout

```
tinfoil-audit/
  README.md                 # what this is, scope, rules
  PLAN.md                   # this plan
  docs/
    architecture-notes.md   # data path, trust edges, component map
    threat-model.md         # adversaries, what each can/can't do
    findings.md             # running findings log, severity ranked
    decision.md             # final verdict and residual risks
  verify/
    README.md               # our own verifier design
    (code added during Phase 2)
  proxy/
    README.md               # Mac proxy app notes, captures, tests
  evidence-notes/           # committed summaries + hashes only
  tmp/                      # gitignored raw artifacts (replaces /tmp)
  .gitignore                # tmp/, certs, bundles, dumps
```

## 6. Phases

### Phase 0 — Setup and target pinning (half day)

- Create repo, `.gitignore`, `tmp/`.
- Record the exact target: model id, release tag and/or digest, Rust client
  version, Mac proxy app version, date.
- Write the network allowlist into `README.md`.
- Define the evidence naming scheme: `tmp/<utc>-<host>-<artifact>`.

Deliverable: repo scaffold, target recorded.

Gate: we know exactly what we are testing.

### Phase 1 — Map the path and the trust edges (half day)

- Draw the inference data path end to end: proxy app -> router enclave -> model
  enclave, plus any usage/billing egress.
- For each hop, record what plaintext that hop can see.
- List every trust edge and the evidence that supports it.
- Enumerate all network destinations each client touches. Compare to the spec's
  "closed set" claim.

Deliverable: `docs/architecture-notes.md`, `docs/threat-model.md`.

Gate: we can point at every place plaintext exists and every trust assumption.

### Phase 2 — Raw verification, no Tinfoil SDK (2–3 days)

Build our own verifier and run it against the live inference endpoint.

Attestation (hardware):
1. Fetch `/.well-known/tinfoil-attestation` from the enclave.
2. Gunzip and parse the SEV-SNP report by field offsets. Assert each field.
3. Check guest policy: debug off, migration off, VMPL 0, no provisional
   firmware, minimum TCB.
4. Fetch VCEK for the report's `chip_id`, verify report signature, then VCEK ->
   ASK -> ARK chain, with the ARK pinned by SPKI hash.
5. Extract `report_data`: bytes 0–31 = TLS key hash, 32–63 = HPKE key.

Transport binding:
6. Open TLS to the host with OpenSSL. Get the leaf cert. Hash its SPKI. Compare
   to `report_data[0..32]`.
7. Decode `.hatt.` SANs. Compare to `sha256(format + body)` of the exact
   attestation JSON we fetched.

Supply chain:
8. Read the release tag and digest straight from GitHub.
9. Fetch the Sigstore bundle from GitHub.
10. Verify DSSE signature, GitHub Actions identity (repo + tag + workflow),
    Rekor inclusion, Fulcio chain, and trust root.
11. Compare the signed measurement to the enclave measurement from step 3.

Deliverable: `verify/` tool, plus a result sheet showing each check pass/fail
with the raw values.

Gate: every check passes, and we can explain why each check cannot be faked by
the network, a proxy, or Tinfoil's control plane.

### Phase 3 — Cross-check the three implementations (1–2 days)

- Run the Rust client. Capture `ground_truth` and the verification document.
- Observe what the Mac proxy app reports and does.
- Compare all three to our raw result.
- Read the Rust verifier and the proxy verifier for logic gaps; confirm each
  check has a negative test.
- Cross-read the Go/JS verifier source for logic differences.

Deliverable: comparison table, list of divergences.

Gate: no unexplained divergence between raw, Rust, and proxy results.

### Phase 4 — Mac proxy app audit (2 days)

- Locate source repo. Review verification flow, fail-closed behavior, update
  mechanism, key handling, logging, and what it sends in headers.
- Network capture on the Mac: list every destination and payload shape.
- Test bad paths: wrong host, missing attestation, stale attestation, bad
  measurement. Confirm it refuses to send the request.
- Confirm whether EHBP is on, and what the proxy can see.
- Check the updater: signature, trust root, rollback protection.

Deliverable: `proxy/README.md` with findings and captures.

Gate: we know exactly what the proxy app verifies and what it leaks.

### Phase 5 — Router chain and model enclaves (2 days)

- Verify the router release, read its compiled model-to-repo map.
- Over a verified connection, fetch `.well-known/tinfoil-proxy`. Confirm the
  admitted set, releases, measurements, TLS keys, and errors.
- Independently verify one model release offline from its public release
  artifacts.
- Confirm the router re-verifies on key change and stops routing on expiry.

Deliverable: chain evidence sheet.

Gate: we can show the router only forwards to enclaves that match a pinned
release, and we can name the release for the model that served us.

### Phase 6 — Fault injection (2–3 days)

Run each case and record the result and the layer that caught it.

| Case | Expected |
| - | - |
| Replayed attestation from a real enclave, served by a relay | Fail |
| TLS cert with a different key but valid chain | Fail |
| Altered `.hatt.` SAN | Fail |
| Wrong measurement / wrong repo | Fail |
| Stale or rollback release served by a proxy | Fail, or explain why not |
| Expired cert | Fail |
| Unknown attestation format | Fail |
| Missing HPKE key in proxy mode | Fail closed |
| Redirect to another host | Rejected |
| Truncated EHBP response body | Rejected |

Deliverable: `docs/findings.md` rows for each case.

Gate: every case fails closed at the right layer, or becomes a finding.

### Phase 7 — Data boundary and TCB review (2–3 days)

- Read the release code that touches prompt text: request handling, logging,
  metrics, usage records, egress, web search, document tools.
- Confirm the data-boundary claims in the running code, not the docs.
- Canary test: send unique strings; check what appears client-side, in proxy
  logs, and on the wire.
- Review `cvmimage` build inputs and runtime policy; confirm no shell, no
  operator access, read-only root, default-deny firewall.
- Review model weight pinning (dm-verity) and the GPU CC config for the model.
- Confirm persistence claims: no plaintext on disk, prompt cache in memory only.

Deliverable: TCB and data-boundary findings.

Gate: every protected-data claim maps to code we read or a test we ran.

### Phase 8 — Findings and decision (1 day)

- Rank findings by severity. Separate "architecture risk" from "implementation
  bug" from "process gap."
- List residual risks we accept: AMD hardware and firmware, GPU vendor,
  physical side channels, Tinfoil ops (stop/refuse/metadata), their internal
  review quality.
- Decide: use for sensitive tasks, with conditions; or do not use.
- Write the conditions: pin measurement, restrict tools, no persistent
  volumes, log ground truth.

Deliverable: `docs/decision.md`.

Gate: a written verdict with evidence links.

## 7. Open questions and allowlist gaps

Truly independent hardware and supply-chain verification needs a few sources
outside the current allowlist. Without them we end up trusting Tinfoil's cached
copies.

1. **AMD KDS** (`kdsintf.amd.com`): to fetch VCEK and the root chain directly
   instead of through `kds-proxy.tinfoil.sh`. Approve?
2. **Sigstore public root** (`tuf-repo-cdn.sigstore.dev` or the
   `sigstore/root-signing` GitHub repo): to get the trust root from Sigstore
   instead of Tinfoil's vendored copy. Approve?
3. **Rekor** (`rekor.sigstore.dev`): only needed if we want to query inclusion
   ourselves rather than use the bundle's proof. Approve?
4. **Mac proxy app source repo name**: need to confirm which `tinfoilsh` repo
   builds the app we installed.
5. **Commit raw evidence or keep in `tmp/`?** Recommendation: keep raw in
   `tmp/`, commit only notes and hashes. Confirm.

## 8. What we will not be able to prove

- AMD's SEV-SNP and firmware are correct.
- No side-channel or physical attack.
- Nvidia GPU confidential computing is correct, and what the measured GPU
  config allows across GPU links.
- Tinfoil's internal operations cannot be malicious within what the
  attestation does not cover.
- The quality of Tinfoil's own release review.

These go in the residual-risk section, not the findings section, unless we
find evidence they are worse than stated.
