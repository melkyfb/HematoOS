# 03 — Agentes, intenções e execução durável

## Identidade e ciclo de vida

O agente principal é persistente para um usuário. Especialistas são instanciados sob demanda com papel, capacidades e orçamento próprios (por exemplo, pesquisa, código, organização ou calendário). Não precisam ter acesso global. Agente não é processo: sua identidade e tarefas duram além de um processo, modelo ou sessão.

Cada agente possui ID, proprietário, papel, versão da configuração, ferramentas permitidas, fontes de memória, modelo preferido, limites de custo/tempo, fila e estado de pausa/revogação. Identidade do usuário, do agente, do serviço e do dispositivo são distintas.

## Milo como agente padrão e substituível

[Milo](https://github.com/melkyfb/milo) será o primeiro agente principal. O README consultado em 31/12/2026 mostra um protótipo early-stage local-first: diagnóstico sintético de armazenamento cifrado, rejeição de chave incorreta, busca textual/vetorial e recuperação de migração. O runtime usa Blood no desktop Linux e conserva helpers Rust/contratos de referência; integrações e Q&A de documentos são planejadas, não prontas. O HematoOS não deve usar dados pessoais nesse diagnóstico nem assumir funcionalidades futuras.

HemoAgent não será sinônimo de Milo. Definir **AgentProvider** com identidade, descrição de capacidades, ciclo start/pause/stop, propose(context_refs, objective, schema), advance(task_snapshot), cancel, event e health. O supervisor mantém task IDs, políticas, histórico e execução; o provedor entrega propostas tipadas. Interfaces de modelo (ModelGateway) e de agente (AgentProvider) são diferentes. Um agente pode rotear modelos por tarefa.

O usuário escolhe Milo, outro provedor instalado ou um agente externo compatível. Dots do ChatGPT e Muse são inspirações/candidatos de integração **condicional**: somente se existirem interfaces oficiais, autorização do usuário, condições de uso e contratos compatíveis. Não afirmar integração pronta, uso de assinatura de terceiros, acesso a contexto privado ou bypass de APIs. Um conector remoto recebe referências filtradas e dados mínimos, nunca controle do kernel ou credenciais brutas; chamadas a ferramentas passam pelo broker local. Se não houver API de agente, oferecer adaptação explícita por modelo/ferramentas documentadas, sem falsamente prometer o produto inteiro.

Troca de agente: pausar tarefas em curso ou manter executor anterior até estado seguro; revogar grants específicos, manter histórico portátil e IDs no host, selecionar fontes que o usuário autoriza ao novo agente. Tarefas incertas aguardam reconciliação. Nenhum agente pode herdar automaticamente a memória privada de outro provedor. Milo permanece projeto próprio em repositório independente, integrado por versões de contratos.

## Máquina de estados de tarefas

```mermaid
stateDiagram-v2
  [*] --> CREATED
  CREATED --> PLANNING
  PLANNING --> NEEDS_INPUT
  NEEDS_INPUT --> PLANNING
  PLANNING --> WAITING_APPROVAL
  WAITING_APPROVAL --> READY
  PLANNING --> READY
  READY --> RUNNING
  RUNNING --> VERIFYING
  VERIFYING --> SUCCEEDED
  VERIFYING --> UNKNOWN
  UNKNOWN --> VERIFYING
  RUNNING --> RETRY_WAIT
  RETRY_WAIT --> READY
  RUNNING --> FAILED
  READY --> CANCELLED
  WAITING_APPROVAL --> CANCELLED
  RUNNING --> CANCELLING
  CANCELLING --> CANCELLED
  CANCELLING --> UNKNOWN
```

Estado persistido com revisão monotônica, lease do executor, timestamps, deadline, tentativas e chave de idempotência. Transições por compare-and-set. Um worker morto perde lease; retomada não implica repetir ações externas incertas.

Tarefas finais exigem evidência. UNKNOWN não é sucesso nem fracasso: requer reconciliação através de ID do provedor ou verificação humana. Cancelar interrompe futuras ações; efeitos externos já concluídos precisam de compensação separada quando possível.

## Execução de intenção

```mermaid
sequenceDiagram
  actor U as Usuário
  participant A as HemoAgent
  participant M as HemoMemory
  participant G as HemoGuard
  participant C as HemoConnect
  U->>A: Pedido em linguagem natural
  A->>M: Buscar contexto autorizado
  M-->>A: Objetos + versões + evidências
  A->>G: Plano tipado com destinatário e efeito
  G-->>U: Prévia, escopo, confirmação
  U->>G: Aprovação vinculada
  G->>C: Executar com permission token temporário
  C-->>G: Recibo ou resultado incerto
  G-->>A: Estado registrado
  A-->>U: Resultado e evidência
```

Cada plano inclui objetivo, origem, passos, dependências, objetos/versões, parâmetros tipados, limites, riscos, aprovação requerida, idempotência, condições de parada e evidências. O modelo pode propor planos alternativos; o runtime não executa texto livre como shell.

## HemoFlow

Agenda local baseada em relógio monotônico para durações e horário civil + timezone IANA para eventos de calendário. Suporta eventos de conectores, filesystem e tarefas. Eventos têm ID, origem, categoria, timestamp, cursor e payload mínimo. Deduplicação e limites por usuário/fluxo. Entrega at-least-once; consumidor idempotente. Filas limitadas, backpressure, DLQ e replay auditado. Fluxos recorrentes têm dono, condição de término, limite de custo e botão de pausa.

Separar ações com efeito externo de outbox interno: persistir intenção e chave antes do envio; após resposta, reconciliar e guardar recibo. Se um serviço não oferece idempotência consultável, não tentar contato pela segunda vez automaticamente após timeout.

## Roteamento de modelos

Políticas selecionam execução local, GPU/NPU compatível ou remoto conforme sensibilidade, qualidade requerida, latência, disponibilidade e custo. Não pressupõe aceleração NPU universal. Orçamento por tarefa e dia; reserva antes de inferência; tratamento de falta de quota; fallback explícito e sem mudança silenciosa de fronteira de privacidade. Modelos locais são opcionais, recursos de execução nunca devem comprometer o shell e os serviços críticos.

A resposta pode conter saída incompleta, contraditória ou maliciosa. Validar JSON/esquemas e exigir fontes/referências para claims. Logs de auditoria guardam decisões, ações e resultados, não exigem armazenar raciocínio privado de modelos.

## Métricas e testes

Taxa de conclusão verificada, ações sem aprovação (meta zero), duplicatas externas (meta zero), recuperação após encerramento, tentativa de escalada por agente filho, resolução de ambiguidade, custo/latência por tarefa e capacidade de funcionar offline.
