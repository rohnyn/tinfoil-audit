# Components

One folder per hop in the inference path. Each holds the source-audit notes for
that hop: pinned ref, what it sees, what it sends, and where it can fail.

Path order:

1. [`mac-proxy-app/`](mac-proxy-app/) — Mac Tinfoil Proxy app (Electron + local Go proxy)
2. [`tinfoil-go-verifier/`](tinfoil-go-verifier/) — verifier the proxy uses
3. [`tinfoil-rs-client/`](tinfoil-rs-client/) — our alternate Rust client
4. [`model-router/`](model-router/) — `confidential-model-router` enclave
5. [`model-enclave/`](model-enclave/) — the model enclave and server
6. [`transport-ehbp/`](transport-ehbp/) — EHBP body sealing
7. [`cvm-image/`](cvm-image/) — shared confidential VM image
8. [`firmware/`](firmware/) — OVMF / edk2
9. [`build-supply-chain/`](build-supply-chain/) — build and attest pipeline
10. [`hardware/`](hardware/) — AMD SEV-SNP and NVIDIA GPU CC evidence

The router is the hop that sees plaintext, so it gets the most attention.
