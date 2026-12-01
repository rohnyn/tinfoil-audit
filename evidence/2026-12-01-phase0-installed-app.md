# 2026-12-01 — Installed app anchor

Anchoring the audit to the exact build we run.

## Result

- Installed app: **Tinfoil Proxy 0.2.9**.
- Source: tag `v0.2.9` @ `07dedede9e0b3529bc58b184e0f996ef3a8d937d`,
  published 2026-10-27. Latest stable release.
- Verifier: `tinfoil-go v0.16.2`. EHBP: `v0.4.1`. Built with `go1.27.3`.
- Both the app-embedded binary and the CLI report `v0.2.9` and
  `vcs.revision=07dedede…` from embedded Go build info.

## Hashes

```
/usr/local/bin/tinfoil-proxy
  6b526fe32244bcccfcfde3c5d181618b4b06b48498e649cd944cc9b64acf994b
  matches v0.2.9 SHA256SUMS: tinfoil-proxy-darwin-arm64

/Applications/Tinfoil Proxy.app/Contents/Resources/bin/tinfoil-proxy
  7e9e0ee9df741a6fcd69d9a6265095b0cbf4fe0894754d87dbed979cfe1526e6
  universal (x86_64 + arm64); not yet matched to a published asset

/Applications/Tinfoil Proxy.app/Contents/MacOS/Tinfoil Proxy
  3001f85400d99ea08026b89361ac5838142a1458d1e13714912adb0730b0d452
```

## Signature

`codesign`: `Developer ID Application: Tinfoil, Inc (8KSH668LZT)`,
CDHash `379e39d0…`, timestamp 2026-10-27.

## Why this matters

The first source read was `main` (v0.3.0-rc.8). That is wrong for this audit.
v0.2.9 lacks `--transport`, `--config`, and `--handshake`, and uses older
verifier and EHBP versions. All later phases must target v0.2.9.

## Follow-up

- Match the app-embedded binary to the v0.2.9 universal zip/dmg (F-010).
- Record whether the app got here via the unverified first-updater path (F-002).
