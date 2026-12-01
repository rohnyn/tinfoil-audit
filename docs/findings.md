# Findings log

Severity: Critical / High / Medium / Low / Info / Open-question.
Every finding needs: what, evidence, impact, status.
Source review alone is marked "source review, untested."

| ID | Severity | Finding | Evidence | Status |
| - | - | - | - | - |
| F-001 | Info | Mac proxy delegates verification to `tinfoil-go v0.17.0-rc.11`, a V3 verifier. V3 is labeled beta by Tinfoil. | `go.mod`, `verification_summary.go` (`FreshnessExpiresAt`, `Config`) | source review |
| F-002 | Medium | Desktop updater note: "The first release that contains the updater is installed by the previous version without verification; subsequent updates are verified." If our installed app came from that path, its provenance is weaker. | `tinfoil-proxy/README.md` | source review, untested |
| F-003 | Info | `install.sh` verifies the downloaded binary only by SHA-256 from the GitHub release API, fetched through Tinfoil's GitHub proxy. That is integrity, not a signature. Provenance check is manual (`gh attestation verify`). | `tinfoil-proxy/README.md` | source review |
| F-004 | Info | Default transport pins TLS to the attested key. `--transport ehbp` seals only bodies; headers including the API key are visible to an interceptor. Bodyless requests/responses are not sealed. | `README.md`, `sealed_response_guard.go` | source review |
| F-005 | Info | Local client-to-proxy hop is plain HTTP with no auth. Default bind is loopback. Non-loopback bind prints a warning but is allowed. | `main.go` | source review |
| F-006 | Open | `/verification-document` is served by the local proxy. Need to confirm it reflects live verified state and cannot be faked by another local process. | `proxy.go`, `verification_summary.go` | untested |
| F-007 | Open | Which build is the installed Mac app? Need version + embedded binary hash to anchor the audit to what we actually run. | installed app | untested |

Add rows as Phases 2–7 run.
