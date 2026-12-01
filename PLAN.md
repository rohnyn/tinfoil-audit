# Tinfoil Audit — Inference API Holistic Verification

Status: plan complete, repo initialized. No audit phases started.
Owner: James
Started: 2026-12-01

## 1. Purpose

Decide, on evidence we produce ourselves, whether Tinfoil's inference API is
safe for sensitive, highly confidential tasks.

This is a one-time, deep, "kick the tires" exercise. We are not building a
repeatable onboarding or upgrade process. We want to know how the architecture
really behaves, where it can fail, and what we are trusting.

We verify the whole path, from our machine to the hardware chip:

```
Mac proxy app -> local Go proxy -> Go verifier
  -> TLS pinned connection -> router enclave (confidential-model-router)
  -> verified hop -> model enclave -> model server -> model weights
  -> GPU (confidential computing) -> CPU (AMD SEV-SNP)
```

At each hop we ask the same questions: what code runs here, who measured it,
what does it see, and what does it send out.

## 2. What "independent" means here

We do not take their SDK's word for anything. We fetch raw material and check
it ourselves:

- the enclave attestation document,
- the AMD SEV-SNP report and certificate chain,
- the TLS certificate and its SAN bindings,
- the Sigstore bundle and Rekor entry,
- the release metadata.

We then compare our result to what the Go verifier, the Mac app, and the Rust
client conclude. If all agree, that is strong evidence. If they disagree, that
is a finding.

We also read every hop's source. Their code tells us what to test; it is not
the proof.

## 3. Everything we must verify

Each row is a hop in the path. Hardware silicon is the end of the chain we can
check; we verify the evidence up to the vendor root, not the silicon itself.

| Hop | Repository | Pinned ref | We verify |
| - | - | - | - |
| Mac app (UI) | `tinfoilsh/tinfoil-proxy` `app/` | `v0.2.9` `07dedede` | updater, key handling, IPC, what it displays, logging, auto-update |
| Local Go proxy | `tinfoilsh/tinfoil-proxy` | `v0.2.9` `07dedede` | request handling, host checks, pinning, verification summary, fail-closed |
| Go verifier | `tinfoilsh/tinfoil-go` | `v0.16.2` `03e8fc13` | attestation, Sigstore, TLS pin, measurement, freshness |
| Rust client | `tinfoilsh/tinfoil-rs` | `v0.2.3` `2ff76e8` | same checks, as an independent client |
| Router enclave | `tinfoilsh/confidential-model-router` | `v0.0.180` `fe15741` | prompt decryption, routing map, downstream verification, billing/usage text, logging, egress |
| Model enclave | `tinfoilsh/confidential-deepseek-v4-1-flash` | `v0.0.10+b200` `e86525bc` | config, image, server code, weights pin, GPU config, logging |
| Model weights | `tinfoilsh/modelwrap` volume, pinned by the model config | per config | dm-verity root, weight provenance |
| Tool enclaves | `tinfoilsh/confidential-websearch`, `tinfoilsh/confidential-doc-upload` | `v0.5.18` `9c500e4b`, `v0.0.40` `55da27b1` | query/doc content, external provider exits |
| PII filter (web search) | `tinfoilsh/confidential-pii-cpu` | `v0.4.0` `05ca0ee1` | redacts outgoing query before it reaches Exa; fail-closed on error |
| Safeguard model (web search) | `tinfoilsh/confidential-gpt-oss-safeguard-120b` | `v0.0.10` `37329e0b` | prompt-injection checks on fetched pages |
| Transport | `tinfoilsh/encrypted-http-body-protocol` | `v0.4.1` `6de58891` | EHBP framing, per-chunk auth, replay, truncation |
| CVM image (router) | `tinfoilsh/cvmimage` | `v0.14.19` `58d570cc` | kernel, initrd, rootfs, runtime policy, no shell, firewall, boot checks |
| CVM image (tools) | `tinfoilsh/cvmimage` | `v0.14.15` `eaa503d7` | same, for web search, doc upload, and PII filter |
| CVM image (model) | `tinfoilsh/cvmimage` | `v0.14.17` `1dd522d3` | same, for the deepseek enclave |
| CVM image (safeguard) | `tinfoilsh/cvmimage` | `v0.11.0` `a4dbce07` | same, for the safeguard model |
| Firmware | `tinfoilsh/edk2` | `v0.0.5` `95e474dc` | OVMF measured, pinned build |
| Build pipeline | `tinfoilsh/measure-image-action` + per-repo workflows | `v0.14.3` `0cd3f814` | config to measurement, explicit contents, Sigstore identity |
| Hardware | AMD + NVIDIA (vendor roots) | n/a | SEV-SNP report, VCEK chain, GPU CC attestation chain |

The selected model is `deepseek-v4-1-flash`, served by
`confidential-deepseek-v4-1-flash`. The router maps each model name to a repo;
different models are different repos and releases with their own config, image,
weights, and GPU settings. Some repos serve several models.

Tool enclaves and their external exits are in scope. We verify them before
enabling tools.

## 4. Ground rules

- **Network allowlist.** `*.tinfoil.sh`; `github.com/tinfoilsh/*` plus
  `api.github.com` and `raw.githubusercontent.com` for those repos. Approved
  upstream trust sources: `kdsintf.amd.com`,
  `tuf-repo-cdn.sigstore.dev` / `github.com/sigstore/root-signing`, and
  optional `rekor.sigstore.dev`. Anything else needs a yes first.
- **No third-party audits.** We produce our own. We do not rely on or search
  for other people's assessments.
- **Evidence discipline.** Every claim links a raw artifact to the check we ran
  and its result. Raw artifacts stay in `artifacts/` (gitignored). Only notes
  and hashes are committed.
- **Retraceable.** Every step is a script or a copy-paste command with pinned
  inputs. A follower should get the same hashes.
- **Fail loud.** A test that can't tell pass from fail is a failed test.
- **Assume compromise for tests.** Success means it failed at the right layer.

## 5. Retraceability (for a later writeup)

Every `evidence/` entry has the same shape:

1. Goal.
2. Inputs: URL, commit SHA, artifact SHA-256.
3. Exact commands, or a script path.
4. Raw output and its SHA-256.
5. What we concluded, and which finding IDs it supports.

Supporting rules:

- Pin by commit SHA, never by mutable tag or branch.
- Clones live in `repos/` (gitignored), created by `scripts/clone-repos.sh`.
- Scripts print the commit and hashes they use.
- Prefer a script over a manual step so anyone can rerun it.
- Committed files never contain raw secrets or large blobs.

## 6. Repo layout

```
tinfoil-audit/
  README.md
  PLAN.md
  docs/
    architecture.md        # path map and trust edges
    threat-model.md        # adversaries, scope, our additions
    findings.md            # running findings log
    decision.md            # final verdict and residual risks
  components/              # one folder per hop in the path
    README.md              # index of hops
    mac-proxy-app/
    tinfoil-go-verifier/
    tinfoil-rs-client/
    model-router/
    model-enclave/
    cvm-image/
    firmware/
    transport-ehbp/
    build-supply-chain/
    hardware/
  raw-verifier/            # our own from-scratch evidence checks
  evidence/                # committed, retraceable notes and hashes
  scripts/                 # reproducible clone and check scripts
  repos/                   # gitignored: pinned source clones
  artifacts/               # gitignored: raw captures, certs, bundles
```

`repos/` and `artifacts/` are gitignored on purpose: source clones are
reproducible from pinned SHAs, and raw captures are large and may be sensitive.

## 7. Phases

### Phase 0 — Setup, target pinning, clones (setup done)

- Create repo, `.gitignore`, `repos/`, `artifacts/`.
- Record the exact target: model id, release tag/digest, client versions, date.
- Clone every in-path repo at a pinned commit with `scripts/clone-repos.sh`.
- Verify the installed app and CLI hashes against the release artifacts.

Deliverable: repo scaffold, pinned clones, installed-app evidence note.

Gate: every hop has a named repo and commit.

### Phase 1 — Map the path and network destinations (half day)

- Draw the data path end to end with the components above.
- Record what plaintext each hop can see.
- List every trust edge and its evidence.
- Capture the real destinations the app and clients contact, and compare to the
  spec's "closed set" claim.

Deliverable: updated `docs/architecture.md`, capture note in `evidence/`.

Gate: we can point at every place plaintext exists and every trust assumption.

### Phase 2 — Raw verification, no Tinfoil SDK (2–3 days)

Build `raw-verifier/` and run it against the live inference endpoint.

Hardware:
1. Fetch `/.well-known/tinfoil-attestation`.
2. Gunzip and parse the SEV-SNP report by field offsets; assert each field.
3. Guest policy: debug off, migration off, VMPL 0, no provisional firmware,
   minimum TCB.
4. Fetch VCEK for `chip_id` from AMD KDS directly. Verify report signature,
   then VCEK -> ASK -> ARK, ARK pinned by SPKI hash.
5. `report_data[0..32]` = TLS key hash; `[32..64]` = HPKE key.

Transport:
6. Open TLS with OpenSSL. Hash the leaf cert SPKI. Compare to `report_data[0..32]`.
7. Decode `.hatt.` SANs. Compare to `sha256(format + body)` of the exact JSON.

Supply chain:
8. Read release tag and digest from GitHub directly.
9. Fetch the Sigstore bundle from GitHub.
10. Verify DSSE signature, GitHub Actions identity, Rekor inclusion, Fulcio
    chain, trusted root.
11. Compare signed measurement to the enclave measurement.

Deliverable: verifier code, result sheet with pass/fail and raw values.

Gate: every check passes, and we can explain why the network, a proxy, or
Tinfoil's control plane cannot fake it.

### Phase 3 — Source audit of every hop (4–6 days)

Read the pinned source for each component. For each, answer: what code runs,
what does it see, what does it send out, and does it fail closed.

Priority order:

1. **Go verifier** (`tinfoil-go` v0.16.2): the checks that gate our data.
   Confirm no skip, no fallback to unverified, no TOCTOU between verify and
   connect. Cross-read `tinfoil-rs`.
2. **Local proxy** (v0.2.9): host checks, redirects, pinning, headers, logging,
   verification summary, fail-closed on verify error.
3. **Mac app** (v0.2.9 `app/`): updater, key handling, IPC, what it shows,
   auto-update trust chain, any telemetry.
4. **Router** (`confidential-model-router` v0.0.180): prompt decryption, the
   compiled model-to-repo map, downstream attestation checks, billing/usage
   record construction, logging, and every egress. This is the hop that sees
   plaintext, so it gets the most attention.
5. **Model enclave**: config, container image, server code, request logging,
   weight verification, GPU config.
6. **Tool enclaves** (`confidential-websearch`, `confidential-doc-upload`):
   query and document handling, the external provider exit (Exa, context.dev),
   ZDR claims, and what is masked before it leaves.
7. **CVM image and firmware**: kernel, initrd, rootfs, runtime policy, no
   shell, no operator access, firewall, boot-time config and weight checks.
8. **Transport** (EHBP): framing, chunk auth, replay, truncation.
9. **Build pipeline**: config to measurement, explicit contents, Sigstore
   identity, mutable references, artifact substitution.

Deliverable: `components/<hop>/README.md` for each, with findings.

Gate: every protective claim maps to code we read or a test we ran.

### Phase 4 — Cross-check the implementations (1–2 days)

- Run the Rust client and capture `ground_truth`.
- Observe the Mac app's verification document.
- Compare all three to our raw result.
- List every divergence and resolve it.

Gate: no unexplained divergence between raw, Go, Rust, and app results.

### Phase 5 — Runtime chain and fault injection (2–3 days)

- Verify the router. Read `.well-known/tinfoil-proxy` over the verified
  connection. Confirm the admitted model set, releases, measurements, keys,
  and errors.
- Independently verify one model release offline from public artifacts.
- Run the fault-injection matrix:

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

Gate: every case fails closed at the right layer, or becomes a finding.

### Phase 6 — Behavior and data-boundary tests (2 days)

- Canary strings: send unique values, watch what appears client-side, in proxy
  logs, and on the wire.
- If tools are enabled: capture the web search exit to Exa and the document
  upload path. Confirm only the intended query or document leaves, with no
  account identity.
- Confirm no plaintext persistence, prompt cache in memory only.
- Confirm GPU CC mode and the measured config's stance on GPU links.
- Confirm the access limits: no shell, no operator path, ephemeral disk.

Gate: every protected-data claim maps to code or a test.

### Phase 7 — Findings and decision (1 day)

- Rank findings by severity and type: architecture risk, implementation bug,
  process gap.
- List residual risks: AMD hardware/firmware, GPU vendor, side channels,
  Tinfoil ops, their internal review quality.
- Decide: use / use with conditions / do not use.
- Write conditions: pin measurement, restrict tools, no persistent volumes,
  log ground truth.

Deliverable: `docs/decision.md`.

## 8. What we cannot prove

- AMD's SEV-SNP and firmware are correct.
- No side-channel or physical attack.
- Nvidia GPU CC is correct, and what the measured GPU config allows across
  GPU links.
- Tinfoil's internal operations cannot be malicious outside the attestation.
- The quality of Tinfoil's own release review.

These are residual risks, not findings, unless evidence worsens them.
