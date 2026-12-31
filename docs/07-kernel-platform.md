# 07 — HemoKernel, boot, toolchain e hardware

## Gate de viabilidade obrigatório

Blood 0.0.28 suporta compilação hospedada e WebAssembly freestanding; a documentação de targets consultada não lista UEFI nem x86_64-unknown-none. A issue upstream #8832 propõe melhorias para sistemas/RT freestanding, ABI, memória volátil e controle de codegen. Está em backlog na consulta de 31/12/2026. Descrever como **bloqueio**, não funcionalidade entregue.

Fixar commit do compilador, Clang/LLVM, LLD, OVMF, QEMU, perfil de CPU, checksums e versão do SDK. O fork do compilador fica separado do monorepo; contribuições upstream sem alterar dependência silenciosamente.

### G0.1 — toolchain e ABI

Demonstrar targets PE32+ UEFI e ELF64 bare-metal, entrypoints próprios, controle de seções/linker script e relocations, layout alinhado de structs, chamadas Microsoft x64 e SysV ajustado ao kernel, ausência de red zone, política SIMD/FPU, intrínsecos privilegiados, volatile com largura exata, atomics/fences e MMIO. Runtime mínimo: cópia/zero de memória, panic sem heap, allocator explícito; libc, TLS de host, syscalls de Linux e unwinding hospedado não admitidos. Testar em modo otimizado, observar disassembly/imports/símbolos/relocations. Ferramentas e intrínsecos gerados não violam a meta de código autoral Blood.

### G0.2 — boot

```mermaid
flowchart TD
  F["UEFI / OVMF"] --> L["BOOTX64.EFI na ESP FAT32"]
  L --> B["Validação de ELF + BootInfo"]
  B --> E["GetMemoryMap / ExitBootServices"]
  E --> K["Entrada kernel: pilha e interrupções controladas"]
  K --> S["Serial / build ID / panic"]
  S --> M["GDT / IDT / PMM / VMM"]
  M --> I["Init + shell"]
```

BootInfo versionado: magic, size, memória/contagem/stride/versão, intervalos reservados, módulos, framebuffer físico + pitch/dimensões/formato, RSDP, entropy source se disponível. Verificar segmentos ELF, alinhamento, overflow, sobreposição, permissões e entrypoint; reservar stack, páginas do loader e kernel, init bundle. Obter último mapa e chave quando tudo estiver pronto, tratar retry conforme norma UEFI. Após sucesso nunca chamar Boot Services. GOP pode faltar; serial de emergência continua. ESP FAT32 para interoperabilidade, não HemoFS.

### CPU, memória e scheduler

Configurar GDT, TSS, IST para exceções críticas, IDT, frames normalizados, exceções e IRQ distintos, APIC/MADT, timer calibrado e monotonicidade. Inicialmente uma CPU; retornar por IRETQ, sem syscall rápido até contrato validado. Verificar CPUID NX/APIC/SMEP/SMAP/XSAVE; proibir SIMD inesperado enquanto contexto não estiver correto. PMM bitmap e páginas 4 KiB; reservar áreas UEFI/ACPI/MMIO/framebuffer e allocator; zerar frames de usuário. VMM quatro níveis inicialmente, endereços canônicos, espaço por processo, guard pages, W^X, NX, CR0.WP, TLB invalidação. Política OOM e fault recovery; não liberar frames fixados para DMA. Depois buddy, slab, COW, SMP, IPIs e shootdown.

Processo: ID+geração, credenciais, espaço, handles, threads; thread NEW/READY/RUNNING/BLOCKED/ZOMBIE/DEAD; scheduler round-robin proposto 5 ms; mudança de estado e fila atômicas. Context switch, CR3/RSP0, registros e flags. Wait queue usa condição sob lock, nenhuma alocação/bloqueio em IRQ salvo pool explícito. SMP posterior exige locks, ordenação, races e testes.

### Syscalls / IPC

ABI nativa versionada com args limitados, tamanho/versão/endianness/padding; copyin/copyout com page fault recuperável. Syscall IDs propostos: exit/yield/spawn/wait; vm_map/unmap/protect/shm; endpoint send/recv/reply/close; relógio/sleep/log. Não congelar IDs até validar. Handles index+generation, tipo, direitos, dono; transferência atômica atenuada; filas limitadas, backpressure, timeout, morte de peer e quotas. Shared memory explicitamente mapada, nunca ponteiro de kernel para usuário. Verificar acesso de outro processo, revogação, overflow, races.

### Drivers e hardware

Primeira plataforma: QEMU q35 + OVMF x86-64 versão fixada, 1 vCPU, 2 GiB RAM, serial, disco virtual descartável, rede desabilitada inicialmente. PCIe ACPI MCFG/ECAM, BARs, interrupções e bus mastering somente após validar e configurar DMA. Drivers têm estados descoberto, ligado, iniciado, suspenso, removido e falho; lifecycle pin/drain/revocation. DMA com alinhamento, máscara, direção/pinning, memória coerente, IOMMU quando disponível; sem IOMMU não presumir isolamento.

- Bloco: VirtIO-blk antes de NVMe/AHCI/USB. Read/write/flush com limites LBA e overflow; cache dirty/eviction, FUA/flush quando suportados; medir falhas simuladas. GPT CRC, setores 512/4096; nunca manipular disco desconhecido.
- Input: PS/2 inicial, scan codes make/break, layouts e repetição, fila; USB xHCI (rings, descriptors, hubs, limites) e HID posterior. Mouse, toque e hotplug seguem o driver lifecycle.
- Vídeo: GOP 2D com pitch/formato e backbuffer; VirtIO-gpu com recursos/scanout/fences; EDID/HDMI/DP e aceleração real posterior. Não prometer driver universal.
- Rede: VirtIO-net, Ethernet/ARP/IP/UDP/DHCP/DNS e TCP posteriormente; firewall default deny, RX/TX quotas. Wi-Fi/TLS auditado depois.
- Áudio: VirtIO-snd depois de IPC; mixer PCM user-space, underrun silêncio; Intel HDA hardware posterior; captura com autorização.
- Energia: RTC/ACPI, watchdog, térmica; shutdown após flush. Não comandar dispositivos desconhecidos por tentativa.

Hardware físico somente depois de gates de segurança e I/O. Imagem VM nunca usa disco real do host. Modo TCG reproduzível para CI; KVM opcional para desenvolvimento. Não oferecer instalação no laptop pessoal enquanto os gates de kernel e armazenamento não forem aprovados.
