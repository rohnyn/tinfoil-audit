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
| F-007 | Info | Installed Mac app is **v0.2.9** @ `07dedede9e0b3529bc58b184e0f996ef3a8d937d`, released 2026-10-27. Both the app-embedded binary and `/usr/local/bin/tinfoil-proxy` report `v0.2.9` and `vcs.revision=07dedede…`. | `strings` build info; GitHub tag | resolved |
| F-008 | Medium | The audited `main` (v0.3.0-rc.8) is **not** what we run. Installed v0.2.9 lacks `--transport`, `--config`, `--handshake`, and uses `tinfoil-go v0.16.2` / EHBP v0.4.1 (main: v0.17.0-rc.11 / v0.6.0). Audit must target v0.2.9. | `go.mod` at `07dedede`; CLI `--help` | resolved scope, untested |
| F-009 | Info (positive) | `/usr/local/bin/tinfoil-proxy` SHA-256 `6b526fe3…` **matches** the official v0.2.9 `tinfoil-proxy-darwin-arm64` in `SHA256SUMS`. Links the installed CLI to the release. | local `shasum`; release `SHA256SUMS` | verified |
| F-010 | Open | The app-embedded universal binary (SHA-256 `7e9e0ee9…`) is not yet matched to a published artifact. Match it against `Tinfoil-Proxy-universal.zip` / `.dmg` from v0.2.9. | installed app | untested |
| F-011 | Info | The path spans **four** CVM versions: router `0.14.19`, tools `0.14.15`, deepseek `0.14.17`, safeguard `0.11.0`. Each is a separate measured substrate. Auditing one does not cover another. | each repo's `tinfoil-config.yml` | pinned |
| F-012 | Info | The deepseek config pins CVM `0.14.17`, 4 GPUs, a weights commitment (`mpk`), and an image digest for `ghcr.io/tinfoilsh/confidential-deepseek-v4-1-flash@sha256:b98ca8cc…`. This is the shape to review per model. | `repos/confidential-deepseek-v4-1-flash/tinfoil-config.yml` | source review |
| F-013 | Info | PII filter (`confidential-pii-cpu`) is called by the **web search enclave**, not the router. `ENABLE_PII_CHECK` defaults true; a filter error fails the search instead of sending the raw query. Only in the path if web search is used. | `confidential-model-router/toolruntime/profile.go`; `confidential-websearch/internal/config/config.go` | source review |
| F-014 | Info | Web search also calls the safeguard model (`confidential-gpt-oss-safeguard-120b`) to check fetched pages for prompt injection. Also only in the path if web search is used. | `confidential-websearch/cmd/websearch-mcp/main.go` | source review |
| F-015 | Open | Web search's config declares `networks: web` with `egress: open`. The enclave can reach any host, not only Exa. Verify the code restricts destinations and that egress is reviewed. | `repos/confidential-websearch/tinfoil-config.yml` | source review, untested |

Add rows as Phases 2–7 run.
