# Registro de decisões arquiteturais

Status: **baseline de proposta v0.2**. Decisões de visão e nomenclatura refletem a direção definida; implementação, escolhas normativas e exceções ainda requerem evidência/revisão.

| ADR | Decisão | Status | Consequência |
|---|---|---|---|
| ADR-01 | Agent-native: intenção como interface primária | Direção definida | Desktop/terminal coexistem |
| ADR-02 | Kernel determinístico; IA isolada em serviços | Proposta recomendada | LLM não controla privilégios |
| ADR-03 | Produto hosted primeiro; kernel nativo em paralelo | Proposta recomendada | Validar valor antes de bare-metal |
| ADR-04 | HemoFS: volumes nomeados + B-Tree/WAL | Direção definida | Formato experimental e prova de crash |
| ADR-05 | HemoGuard: broker, capabilities e aprovações | Proposta recomendada | Modelo não é autoridade |
| ADR-06 | Monorepo modular; Milo e toolchain separados | Proposta recomendada | Contratos e CI compartilhados |
| ADR-07 | Milo agente principal substituível | Direção definida | Adapter contract e isolamento |
| ADR-08 | Blood autoral; crypto auditada é decisão explícita | Pendente de exceção | Native experimental até validação |
| ADR-09 | HemoCompat por subconjuntos, depois do MVP | Proposta recomendada | Matriz por programa |
| ADR-10 | Dados local-first com sincronização opt-in | Proposta recomendada | Privacidade e exportação |

Cada ADR implementada deve ganhar documento próprio com contexto, opções consideradas, decisão, impacto, requisitos, modelo de ameaça, testes, evidência, responsáveis, data e condição para reversão. Não alterar contrato congelado sem ADR adicional.
