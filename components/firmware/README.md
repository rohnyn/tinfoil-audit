# Firmware (OVMF / edk2)

- Repo: `tinfoilsh/edk2`
- Pinned: `v0.0.5` @ `c3c54b74c71a7ea068eb488a4a5383cd77fc870d`
- Role: first code to run in the confidential VM. Measured into the report.

## Source audit checklist

- [ ] Build is pinned and reproducible.
- [ ] The binary the release publishes matches the measured firmware.
- [ ] The firmware build is attested with Sigstore.
- [ ] What the firmware reads from the host, and what it refuses.
- [ ] Measurement covers the firmware version we verify.

## Status

Not started. Phase 3, priority 6.
