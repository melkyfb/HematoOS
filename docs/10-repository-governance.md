# 10 — Estratégia de repositórios e governança

## Decisão: monorepo modular para HematoOS

No início as interfaces evoluem em conjunto. Um monorepo permite mudanças atômicas de contrato, compartilhamento de fixtures, rastreabilidade de ADRs, CI unificado e menor custo de coordenação dos agentes. Não significa compilar tudo em um único binário nem permitir dependências circulares.

```text
HematoOS/
  README.md
  docs/                       # especificação e ADRs (existente)
  contracts/                  # esquemas versionados (futuro)
  kernel/                     # arch/x64, mm, sched, ipc (futuro)
  boot/                       # UEFI loader, BootInfo (futuro)
  hal/                        # CPU, IRQ, relógio, MMIO (futuro)
  drivers/                    # pci, block, gpu, input, net, audio (futuro)
  fs/hemofs/                  # B-Tree, WAL, ferramentas de recovery (futuro)
  services/
    agent/ memory/ guard/ flow/ connect/ catalog/ display/ input/
  shell/ desktop/ sdk/ compat/
  platform/hosted/ platform/native/
  tests/ fixtures/ tools/ ci/ # sem dados pessoais (futuro)
```

A árvore acima é **planejada**. O commit inicial contém somente documentação.

## Repositórios que devem continuar independentes

- [Milo](https://github.com/melkyfb/milo): agente padrão e projeto local-first independente. Não importar cópia do código: referenciar releases/commits e contratos e contribuir no upstream do próprio Milo.
- Fork da toolchain Blood (nome a definir): histórico, issues, releases e ciclo upstream separados; HematoOS fixa a versão aprovada.
- Integrações/projetos de terceiro: dependências versionadas, não forks obrigatórios dentro do monorepo. Plugins podem mudar de ciclo quando a API estabilizar.

Só separar um módulo em outro repo quando tiver interface estável, manutenção/ciclo de lançamento realmente independente, necessidade de isolamento de permissões ou custo de CI comprovado. Até lá, multi-repo cria coordenação desnecessária.

## Política de engenharia

Dependências unidirecionais: contracts/core não dependem de UI; fronteiras de hardware em HAL; HemoGuard não depende do modelo; connectors e UI dependem do broker; kernel não depende de memória semântica. Testar cada workspace isoladamente. Commits pequenos com rastreabilidade RF/ADR, changelog de ABI/formatos, PRs com teste e revisão. Branch main documenta estado real; experimentos com gate e rollback.

Proibir inclusão de credenciais, dados privados, logs contendo PII, chaves de teste confundíveis com produção. Revisão de licenças e SBOM antes de distribuir código; licença autoral pendente. A declaração de projeto público não concede licença automaticamente.
