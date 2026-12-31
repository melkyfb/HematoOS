# 01 — Visão, requisitos e experiência

## Problema

Computadores tradicionais expõem detalhes de implementação ao usuário: caminhos, tipos de arquivos, configurações, permissões, aplicativos e manutenção. Em muitas tarefas, a pessoa sabe o resultado desejado, mas precisa decidir manualmente como navegar entre ferramentas. A proposta do HematoOS é inverter essa relação.

A unidade da experiência é a intenção, não o caminho do arquivo. O armazenamento continua real, explícito e inspecionável; a interface apresenta objetos pelo contexto e permite o acesso convencional a pastas quando necessário.

## Persona inicial

Um usuário individual em estação de trabalho, interessado em produtividade, desenvolvimento e organização pessoal. Ambiente inicialmente local, com conectores opt-in; multiusuário e equipes são evoluções explícitas, não permissões implícitas.

## Jornada: uma ação externa completa

1. Usuário: "Envie para Ana a proposta que finalizamos ontem."
2. HemoMemory procura artefatos autorizados dentro da janela temporal local e identifica documentos, versões e projetos com evidências.
3. Se houver dois candidatos plausíveis ou contatos homônimos, HemoAgent solicita uma escolha. Não adivinha ou expõe dados desnecessários.
4. HemoAgent constrói plano tipado: selecionar versão imutável, validar destinatário, preparar rascunho, solicitar aprovação, enviar.
5. HemoGuard apresenta destinatário exato, assunto, texto, arquivo e versão, permissões e efeito externo.
6. Após aprovação vinculada a esses dados, HemoConnect executa a ação com o menor privilégio possível.
7. O sistema registra recibo, estado e evidências. Se o resultado do envio for incerto, não repete às cegas.
8. HemoDesktop mostra resultado verificável e histórico. O usuário não precisou saber onde o arquivo estava.

Este cenário é requisito de aceitação, não funcionalidade já disponível.

## Princípios

- Objetivo → plano → autorização → execução → verificação → registro.
- Conversa é interface de entrada/contexto, não fonte automática de autoridade.
- Acesso a documentos é determinado por capabilities e ACLs, nunca por semelhança vetorial.
- Identidades e permissões persistem independentemente do modelo de IA.
- Usuário pode cancelar, pausar, inspecionar, exportar e revogar.
- Sem modelo ou internet, manutenção, arquivos, shell, busca lexical e ações locais básicas continuam operáveis.
- Não promover a troca de kernel como condição para validar a experiência.
- Estado é mantido localmente por padrão; sincronização criptografada é opção futura, não telemetria obrigatória.
- Não coletar capturas de tela contínuas, teclado, credenciais, câmera, microfone ou localização por padrão.

## Requisitos funcionais

| ID | Requisito | Aceitação resumida |
|---|---|---|
| RF01 | Conversa e comandos estruturados | Resolução de intenção com saída tipada |
| RF02 | Objetos semânticos e busca contextual | Consultar versão, data, projeto e origem |
| RF03 | Agentes persistentes | Identidade, estado, orçamento, tarefas retomáveis |
| RF04 | Especialistas delegados | Direitos nunca excedem os do agente pai |
| RF05 | Execução segura local/externa | Política e aprovação |
| RF06 | Tarefas assíncronas e agendadas | Restart, timeout, cancelamento, idempotência |
| RF07 | Interface global visual | Chat, atividade, resultados, arquivo e controle |
| RF08 | HemoFS e volumes nomeados | Persistência e recuperação verificáveis |
| RF09 | HemoShell e aliases semânticos | Comandos reconhecidos sem execução por concatenação |
| RF10 | Modelos substituíveis | Local, remoto, roteamento com privacidade e orçamento |
| RF11 | Kernel nativo | Boot independente, memória e isolamento |
| RF12 | SDK/tarefas/apps | APIs e manifestos versionados |
| RF13 | Compatibilidade seletiva | Matriz publicada por aplicativo/versão |
| RF14 | Governança de dados | Exportação, deleção, retenção, revogação |
| RF15 | Auditoria e recuperação | Evidências de ações e reconciliação |

## Requisitos não funcionais

| ID | Critério |
|---|---|
| RN01 | Kernel determinístico sem dependência de LLM |
| RN02 | Código de produção autoral em Blood; exceções normativas explicitadas |
| RN03 | Sem acesso implícito a rede, arquivos, dispositivos ou chaves |
| RN04 | Operações com efeito externo têm pré-condições, limites e recibos |
| RN05 | Dados persistentes com integridade e recuperação contra interrupção |
| RN06 | Interfaces versionadas e builds reproduzíveis a partir de ferramentas fixadas |
| RN07 | Métricas por gate: latência, custo, sucesso, falsos positivos, recuperação |
| RN08 | Acessibilidade, teclado, texto alternativo, contraste e feedback de foco |
| RN09 | Sem execução de modelo online sem consentimento e política aplicável |
| RN10 | Modo degradado: modelo indisponível não impede controle humano |

## Não objetivos do MVP

Compatibilidade ampla Win32/POSIX; driver universal de GPU; autopublicação sem controle; gerenciamento autônomo destrutivo; telemetria invasiva; treinamento de LLM próprio; substituição de um SO de trabalho real; redes/criptografia experimentais usadas para dados reais.
