# 11 — Referências normativas e técnicas

Consulta da arquitetura em 31/12/2026. Fontes de linguagem e documentação de targets foram consultadas nessa data; as normas abaixo orientam a futura implementação. A revisão deve fixar edição, commit/hash e seções aplicáveis antes de congelar um contrato.

- [Blood — repositório](https://github.com/anomalyco/blood), [v0.0.28 targets](https://github.com/anomalyco/blood/blob/v0.0.28/docs/targets.md), [targets dev](https://github.com/anomalyco/blood/blob/dev/docs/targets.md).
- [Issue #8832 — systems/freestanding](https://github.com/anomalyco/blood/issues/8832), proposta aberta em 27/12/2026; backlog na consulta.
- [Blood compiler workflow](https://github.com/anomalyco/blood/blob/dev/docs/compiler-workflow.md), [licença](https://github.com/anomalyco/blood/blob/dev/LICENSE).
- [Milo — repositório e README](https://github.com/melkyfb/milo), protótipo local-first existente. Não interpretar diagnóstico sintético como agente completo.
- [UEFI 2.11 — Boot Services](https://uefi.org/specs/UEFI/2.11/07_Services_Boot_Services.html); [ACPI/UEFI](https://uefi.org/specifications).
- [Intel SDM](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html), [x86-64 psABI](https://gitlab.com/x86-psABIs/x86-64-ABI).
- [VirtIO 1.2](https://docs.oasis-open.org/virtio/virtio/v1.2/virtio-v1.2.html), [NVMe](https://nvmexpress.org/specifications/), [USB](https://www.usb.org/documents).
- [QEMU — invocation](https://www.qemu.org/docs/master/system/invocation.html), [disk images](https://www.qemu.org/docs/master/system/images).
- [PE/COFF](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format), [Unicode UAX #15](https://www.unicode.org/reports/tr15/).
- [MCP — especificação](https://modelcontextprotocol.io/specification): candidato para contratos de integração, versão e capacidades a validar.

Nenhuma destas referências implica certificação de segurança, suporte bare-metal, desempenho ou compatibilidade já demonstrados pelo HematoOS.
