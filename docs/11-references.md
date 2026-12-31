# 11 — Normative and technical references

Architecture consultation on 2026-12-31. Language sources and target documentation were consulted on that date; the standards below guide future implementation. The review must pin editions, commits/hashes, and applicable sections before freezing a contract.

- [Blood — repository](https://github.com/anomalyco/blood), [v0.0.28 targets](https://github.com/anomalyco/blood/blob/v0.0.28/docs/targets.md), [dev targets](https://github.com/anomalyco/blood/blob/dev/docs/targets.md).
- [Issue #8832 — systems/freestanding](https://github.com/anomalyco/blood/issues/8832), proposal opened on 2026-12-27; in the backlog when consulted.
- [Blood compiler workflow](https://github.com/anomalyco/blood/blob/dev/docs/compiler-workflow.md), [license](https://github.com/anomalyco/blood/blob/dev/LICENSE).
- [Milo — repository and README](https://github.com/melkyfb/milo), existing local-first prototype. Do not interpret synthetic diagnostics as a complete agent.
- [UEFI 2.11 — Boot Services](https://uefi.org/specs/UEFI/2.11/07_Services_Boot_Services.html); [ACPI/UEFI](https://uefi.org/specifications).
- [Intel SDM](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html), [x86-64 psABI](https://gitlab.com/x86-psABIs/x86-64-ABI).
- [VirtIO 1.2](https://docs.oasis-open.org/virtio/virtio/v1.2/virtio-v1.2.html), [NVMe](https://nvmexpress.org/specifications/), [USB](https://www.usb.org/documents).
- [QEMU — invocation](https://www.qemu.org/docs/master/system/invocation.html), [disk images](https://www.qemu.org/docs/master/system/images).
- [PE/COFF](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format), [Unicode UAX #15](https://www.unicode.org/reports/tr15/).
- [MCP — specification](https://modelcontextprotocol.io/specification): candidate for integration contracts, with version and capabilities still to be validated.

None of these references implies security certification, bare-metal support, performance, or compatibility already demonstrated by HematoOS.
