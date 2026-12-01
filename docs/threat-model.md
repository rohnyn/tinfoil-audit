# Threat model

Status: draft. Adversaries from Tinfoil's stated model plus our own additions.

## Assets

- Prompt and completion content.
- Uploaded files and tool payloads.
- API credentials.
- Any keys we supply (not planned for inference API).

## Adversaries

| Adversary | Can | Cannot (claimed) | How we test |
| - | - | - | - |
| Tinfoil control plane | Stop/refuse service; see account and usage metadata; serve cached evidence | Read enclave memory or plaintext | Independent raw verification; rollback tests |
| Cloud host / hypervisor | Stop, observe metadata, change disk sectors, replay traffic | Read encrypted memory; forge hardware report | Replay/MITM tests; code review of boot |
| Network attacker | Observe encrypted traffic, drop, replay, redirect | Read or alter protected traffic | Fault injection |
| Compromised proxy app | Read local plain HTTP hop; hold API key | Bypass enclave verification if it fails closed | Proxy audit + fail-closed tests |
| Malicious/compromised release | Run code that exports data | Change measurement without changing release evidence | Config/code review; egress canary |
| Tinfoil build machine | Inject code | Change the signed Sigstore measurement silently | Reproducible build check |

## Out of scope

- AMD SEV-SNP and firmware correctness.
- Physical and side-channel attacks.
- NVIDIA GPU CC correctness and GPU-link exposure.
- Tinfoil's internal review quality.

These become residual risks in `decision.md` unless evidence shows they are
worse than stated.

## Our own additions

- A local process on the Mac could talk to the plain-HTTP proxy port and use
  our session. Loopback-only bind limits this but does not remove it.
- The desktop updater path is a separate trust chain from inference.
- The first release containing the updater is installed without verification
  (per the proxy README). We must record whether the installed app predates
  that and how it got there.
