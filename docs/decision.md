# Decision

Status: pending. Fill in after Phases 2–7.

## Verdict

TBD: use / use with conditions / do not use.

## Conditions (if use)

- Pin an exact measurement or release, not "latest".
- Confirm the installed proxy app matches an audited source commit.
- Choose transport: TLS pinning, or EHBP only when TLS interception forces it.
- Restrict to inference-only features unless tools/web search are assessed.
- No persistent volumes unless encrypted under our key.
- Log `ground_truth` / verification document on every connect.

## Residual risks

- AMD SEV-SNP, firmware, and TSME correctness.
- Physical and side-channel attacks.
- NVIDIA GPU CC and GPU-link exposure.
- Tinfoil operations: stop/refuse, metadata, disk rollback.
- Tinfoil's internal release review quality.
- V3 verification is beta.

## Evidence

Link to `evidence-notes/` entries and the findings IDs behind each choice.
