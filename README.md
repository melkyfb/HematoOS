# HematoOS

**Um sistema operacional nativo para agentes de inteligência artificial.**

O computador administra os recursos. A pessoa administra seus objetivos.

O HematoOS propõe uma experiência em que o usuário descreve o que deseja realizar, em vez de precisar dominar a localização de arquivos, a organização de aplicativos ou os detalhes de cada ferramenta. O sistema interpreta intenções, reúne contexto autorizado, apresenta resultados e executa ações controladas.

> **Status: especificação arquitetural v0.2 (31/12/2026).** Projeto em fase de pesquisa. Não há kernel, sistema instalável ou runtime de agentes implementado neste repositório. A viabilidade bare-metal da linguagem Blood ainda precisa ser demonstrada.

## O que torna o HematoOS diferente

- **Agent-native:** agentes persistentes, tarefas, intenções, políticas e eventos são objetos de primeira classe, além dos processos tradicionais.
- **Conversacional:** pedir "abra a versão final do documento de ontem" é tão natural quanto abrir uma pasta. A interface visual continua disponível para inspeção e controle.
- **Milo por padrão:** o agente pessoal [Milo](https://github.com/melkyfb/milo) será o primeiro agente principal, substituível via contrato aberto.
- **Contextual e local-first:** a memória identifica objetos, projetos, versões e relações sem exigir que o usuário memorize caminhos. Toda informação recuperada respeita o acesso original.
- **Autonomia controlada:** o agente planeja; um executor determinístico verifica permissões, escopo, consequências e aprovações antes de agir.
- **Independente:** o objetivo de longo prazo é um kernel e serviços próprios em Blood; o primeiro protótipo agent-native poderá rodar sobre Linux sem ser apresentado como um SO independente.
- **Interfaces abertas:** SDK, contratos de ferramentas e formatos explícitos; compatibilidade estrangeira vem depois da experiência nativa.

## Componentes propostos

| Componente | Responsabilidade |
| --- | --- |
| HemoKernel | CPU, memória, isolamento, scheduler, IPC, drivers e recursos |
| HemoFS | Volumes nomeados, arquivos, B-Tree e journaling WAL |
| HemoShell | Terminal, linguagem natural, tradução semântica de comandos Windows/Linux |
| HemoAgent | Supervisor, contrato de agente substituível, Milo por padrão, especialistas e tarefas duráveis |
| HemoMemory | Contexto, histórico, índice semântico, proveniência e busca |
| HemoGuard | Capabilities, políticas, aprovação, auditoria e controle de execução |
| HemoFlow | Eventos, agendamentos, filas, workflows e retentativas |
| HemoConnect | Adaptadores de ferramentas e serviços externos |
| HemoCompat | Compatibilidade seletiva de código-fonte e binários estrangeiros |
| HemoDesktop | Interface visual nativa, chat, atividade, compositor e acessibilidade |

## Ler a especificação

1. [Visão, requisitos e experiência](docs/01-vision.md)
2. [Arquitetura geral e fronteiras](docs/02-architecture.md)
3. [Agentes, intenções e execução durável](docs/03-agents.md)
4. [Memória, contexto e HemoFS](docs/04-memory-filesystem.md)
5. [HemoGuard: segurança e privacidade](docs/05-security.md)
6. [HemoShell, ferramentas e interfaces](docs/06-shell-connect-desktop.md)
7. [Kernel, boot, toolchain e hardware](docs/07-kernel-platform.md)
8. [HemoCompat, SDK e instalação](docs/08-sdk-compatibility.md)
9. [Roadmap, testes e critérios de aceitação](docs/09-roadmap-verification.md)
10. [Estratégia de repositórios e contribuições](docs/10-repository-governance.md)
11. [Decisões arquiteturais (ADRs)](docs/adr/README.md)
12. [Referências normativas e técnicas](docs/11-references.md)

## Estratégia inicial: monorepo

Um monorepo documental define contratos únicos entre kernel, serviços, runtime, interface e SDK. O código será organizado em módulos e workspaces independentes quando a implementação começar. O fork do compilador Blood deverá morar num repositório separado, referenciado por commit fixo, para preservar histórico e contribuições upstream.

Não há comandos de build ou instalação neste momento: os gates documentados precisam ser aprovados antes de iniciar a implementação.

**Licença do código autoral:** decisão pendente do mantenedor; o fato de o repositório ser público não concede automaticamente licença de redistribuição. A licença MIT do upstream Blood não determina a licença do HematoOS.
