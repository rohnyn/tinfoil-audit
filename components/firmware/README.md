# Firmware (OVMF / edk2)

- Repo: `tinfoilsh/edk2`
- Pinned: `v0.0.5` @ `95e474dc3ec369b171db493e4a8323ec0864ad70`
- Role: first code to run in the confidential VM. Measured into the report.

## Source audit checklist

- [ ] Build is pinned and reproducible.
- [ ] The binary the release publishes matches the measured firmware.
- [ ] The firmware build is attested with Sigstore.
- [ ] What the firmware reads from the host, and what it refuses.
- [ ] Measurement covers the firmware version we verify.

## Status

Not started. Phase 3, priority 6.
