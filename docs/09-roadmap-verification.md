# 09 — Roadmap, testes e aceitação

Dois trilhos desenvolvem evidências independentes. O runtime hosted valida produto; o nativo valida autonomia de kernel. Não há datas ou alegações de desempenho antes das provas.

| Gate | Entregável | Evidência de parada/aprovação |
|---|---|---|
| H0 | Contratos, schemas, política de ferramentas, fixtures | Exemplos positivos/negativos e revisão humana |
| H1 | Milo offline: captura/retrieval/contexto + fonte | Busca localizada, versões temporais, ACL e exclusão |
| H2 | Supervisor e tarefas persistentes | Reinício, cancelamento, leases, quotas, idempotência |
| H3 | Ferramentas locais e HemoShell | Experiência conversacional, preview e ações reversíveis |
| H4 | Um conector real sob autorização | Rascunho, aprovação vinculada, envio/recibo e resultado incerto |
| H5 | Desktop global + model gateway + sync opcional | Interação, acessibilidade, controle, offline e segurança |
| G0.1 | Toolchain freestanding | PE/ELF, intrínsecos/ABI e inspeção binária |
| G0.2 | UEFI + kernel mínimo | Serial após ExitBootServices, sem host runtime |
| G1 | PMM/VMM/IRQ/timer/panic | Memória isolada e exceções controladas |
| G2 | Ring 3 + scheduler/IPC + shell RAM | Dois processos isolados, crash de app sem crash kernel |
| G3A | VirtIO-blk + HemoFS em imagem | WAL e crash recovery, formato experimental |
| G3B | Shell persistente | Criar/copiar/ler após reboot e fsck |
| G4 | VirtIO-gpu + input + compositor | Duas janelas independentes |
| G5 | Rede virtual, SDK, updates, HemoAgent nativo | Portabilidade de contratos e políticas |
| G6 | SMP, hardware selecionado e HemoCompat | Matriz pública de suporte; auditoria antes de produção |

## Primeiro MVP útil

Hemo Runtime Linux: conversa e terminal, Milo offline, memória contextual de documentos sintéticos, tarefas persistentes, permissões, ações locais com evidência e conector simulado. Somente depois conector real aprovado. MVP native: terminal, multitarefa e HemoFS em QEMU; não apresentar como SO de uso diário.

## Aceitação por requisitos

RF01–07/09–10/14–15: H0–H5. RF08: G3; RF11: G0–G2; RF12: G5; RF13: G6. Os testes de domínio devem rodar nos dois perfis, com os mesmos fixtures e versões de contratos.

| Cenário | Critério |
|---|---|
| Referência temporal | “documento de ontem” retorna version_id, data, fonte e timezone corretos |
| Ambiguidade | Solicita escolha; sem envio/alteração prematura |
| Acesso negado | Artefato e embedding privados de outro principal não chegam ao modelo |
| Aprovação | Alterar contato/arquivo após aprovação bloqueia execução |
| Restart/timeout | Reconciliar transação, não repetir efeito externo |
| Delegação | Especialista não aumenta capabilities |
| Offline | Conversa/arquivo lexical/tarefas locais continuam disponíveis |
| WAL | Cortar cada operação, recuperar último commit consistente |
| Kernel | 100 boots propostos; 10 mil alloc/free propostos; testes de isolamento e falhas |
| Padrão de build | Commit/compilador/dep hash fixos; artefatos identificáveis e reproduzíveis |

Metas quantitativas são propostas e serão medidas, não resultados já executados. Fuzzar formatos ELF/PE/GPT/ACPI/USB/HemoFS, parsers e mensagens; model check scheduler/IPC/WAL; testes property-based, fixtures adversariais, integração QEMU e fault injection. Validação de outputs de IA, qualidade de retrieval, latência, energia e custo reportadas por cenário e ambiente.

## Regras para desenvolvimento assistido por agentes

- Primeiro contrato + teste reproduzível; depois implementação; depois verificação real.
- Alterações de ABI, formato disk, políticas, cryptography e efeitos externos exigem ADR e revisão humana.
- Branch pequena por tarefa; commits revisáveis; testes não são removidos para passar.
- Sem dados pessoais, segredos, downloads desconhecidos, imagem de disco real, deploy externo ou custos sem autorização.
- CI fixa versões, executa check/lint/test/build, inspeção de binários e gates aplicáveis; artefatos com hash, build ID e log.
- Gate não aprovado = protótipo não promovido; não marcar etapa concluída por código gerado.
