# 02 — Arquitetura geral e fronteiras de confiança

## Arquitetura lógica

```mermaid
flowchart TB
  U["Usuário"] --> UI["HemoDesktop / HemoShell"]
  UI --> S["HemoAgent: supervisor / Milo ou provedor alternativo"]
  S --> M["HemoMemory: busca autorizada"]
  S --> F["HemoFlow: tarefas e eventos"]
  S --> G["HemoGuard: broker de execução"]
  F --> G
  G --> C["HemoConnect / ferramentas / apps"]
  M --> FS["HemoFS / catálogo"]
  C --> FS
  G --> A["Auditoria e recibos"]
  S --> P["Gateway de modelos"]
  C --> K["ABI / IPC / chamadas de sistema"]
  FS --> K
  K --> H["HemoKernel / HAL / hardware"]
```

Os agentes não chamam instruções privilegiadas. Modelos produzem dados de planejamento, nunca credenciais ou autoridade. O broker valida ações com regras não probabilísticas. O contexto enviado ao modelo é classificado e minimizado conforme a política. Modelos locais e remotos são intercambiáveis.

## Duas plataformas, um domínio

| Perfil | Objetivo | Host |
|---|---|---|
| Hemo Runtime (hosted) | Validar experiência, memória, ferramentas e execução | Linux + sandbox de processos/serviços |
| HematoOS Native | SO independente e serviços próprios | kernel Blood freestanding + UEFI/QEMU |

A plataforma hosted **não é** HematoOS nativo. O domínio (intenções, tarefas, políticas, objetos) deve depender de contratos de serviço; os adaptadores de armazenamento, processo, rede, relógio e UI mudam por perfil. Não emular isolamento de kernel com simples flags no código. No hosted, usar isolamento efetivamente aplicado pelo sistema hospedeiro. No nativo, capabilities e IPC devem ser aplicadas pelo kernel.

## Modelo de responsabilidade

| Camada | Confiança | Regra |
|---|---|---|
| Firmware, CPU, compilador, kernel | TCB de execução | Auditoria, testes binários; sem inferência |
| Serviços de segurança e persistência | TCB de política/estado | Interfaces mínimas, erros tipados |
| Runtime de agentes | Não confiável para escalonar privilégios | Direito mínimo; sem acesso direto a segredo |
| LLM, conteúdo, conectores remotos | Entradas não confiáveis | Validação de esquemas, aprovação, sandbox |
| UI | Interação humana | Exibe escopo; aprovação vinculada à ação |

TCB = base computacional confiável. Ownership e effects Blood ajudam a revisar contratos, mas não comprovam isolamento físico ou ausência de falhas do compilador.

## Modelo lógico de classes/objetos

```mermaid
classDiagram
  class Principal {
    +id
    +kind
    +trust_level
  }
  class Agent {
    +agent_id
    +policy_id
    +state
  }
  class Task {
    +task_id
    +status
    +budget
    +deadline
    +revision
  }
  class Artifact {
    +object_id
    +version
    +content_hash
    +volume_id
  }
  class Capability {
    +scope
    +rights
    +expires_at
    +generation
  }
  class Action {
    +action_id
    +tool_id
    +payload_hash
    +idempotency_key
  }
  class Receipt {
    +status
    +external_reference
    +verified_at
  }
  Principal "1" --> "*" Agent
  Agent "1" --> "*" Task
  Task "1" --> "*" Action
  Action "*" --> "*" Artifact
  Principal "1" --> "*" Capability
  Action "1" --> "0..1" Receipt
```

Exemplo puramente sintético: tarefa T42 possui ação A1 localizando objeto F7/v3 e ação A2 enviando o mesmo objeto a um contato autorizado. Capability C9 cobre leitura de F7/v3. A aprovação de A2 não transfere direitos a outra versão ou destinatário.

## Interfaces essenciais (propostas)

- ObjectStore.resolve / openVersion / copy / write / list / deleteRecoverable.
- ContextIndex.search(principal, scope, query, limit) → referências autorizadas.
- TaskStore.create / transition(expectedRevision) / cancel / recover.
- ToolRegistry.describe / validate / dryRun / invoke / reconcile.
- PolicyBroker.evaluate(principal, task, action) → Deny | Allow | NeedsApproval.
- ApprovalStore.issue / approve / consume / revoke.
- ModelGateway.infer(policy, minimizedContext, schema) → proposta tipada.
- EventBus.publish / subscribe / acknowledge / replayByCursor.
- Audit.append / inspect / redact / export.
- Kernel ABI: handles e buffers versionados; ponteiros de usuário nunca confiáveis.

As estruturas acima são contratos conceituais, não assinaturas implementadas. Tipos de erro, formato binário, quotas e semântica de cancelamento devem ser formalizados antes de congelar a ABI.
