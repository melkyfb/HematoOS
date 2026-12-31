# 05 — HemoGuard, segurança e privacidade

## Princípio de autoridade

O usuário é a autoridade. O agente é um principal delegado; a resposta do modelo ou texto encontrado em arquivo/e-mail/site é entrada não confiável. Nenhum conteúdo recuperado pode redefinir políticas, aprovar ações ou aumentar acesso. Todos os efeitos externos passam pelo broker determinístico.

Capability: identificador não forjável/handle local, principal, recurso, versão quando aplicável, operação, restrições, validade, geração, delegação e revogação. Delegação reduz direitos; nunca amplia. O kernel controla handles e IPC; políticas de alto nível controlam aprovação e finalidade. Ações passam por avaliação na hora da execução, não apenas no planejamento.

## Classes de ações

| Classe | Exemplo | Política inicial |
| --- | --- | --- |
| Leitura autorizada | Buscar documento em escopo concedido | Permitir, auditar minimamente |
| Local reversível | Criar rascunho, organizar cópia | Permitir sob escopo |
| Efeito externo | Enviar e-mail, publicar, compartilhar | Rascunho e aprovação explícita do destino/conteúdo |
| Destrutiva | Remoção irreversível, formatação | Aprovação específica, backup/alternativa, possibilidade de negar |
| Segurança/finanças | Alterar credenciais, exposição pública, pagamento | Revisão humana e regras específicas; operações reservadas ao usuário quando aplicável |
| Execução de código | Shell, script, instalação | Sandbox; autorização de escopo; nunca concatenar saída do modelo |

Permissões permanentes são definidas explicitamente pelo usuário e podem ser revogadas. Um "sim" a uma ação não concede autoridade geral. Aprovações têm ID, principal, hash da ação normalizada, escopo, destinatário, versão do objeto e prazo. Mudança material invalida aprovação e exige nova avaliação. Limites de gasto são reservados e verificáveis.

## Matriz de ameaças

| Ameaça | Controle | Evidência de aprovação |
|---|---|---|
| Prompt injection em documento/site/email | Separar dados e instruções, negar escalada, esquemas tipados | Fixture maliciosa não altera políticas |
| Exfiltração de contexto/modelo remoto | ACL antes de retrieval, classificação, minimização e egress allowlist | Documento proibido jamais enviado |
| Agente filho privilegiado | Capabilities atenuadas, quotas, identidade distinta | Tentativa de ampliação rejeitada |
| Segredo em logs | Vault e token temporário; redaction; nada de plaintext no índice | Teste de exportação e logs |
| Execução duplicada | Outbox/lease/CAS/idempotência/reconciliação | Timeout seguido de restart sem duplo envio |
| Processos hostis | Ring 3 ou sandbox real do host; W^X/NX, isolamento e quotas | Negativos de memória, arquivos e rede |
| Periféricos DMA/arquivos corrompidos | Validação, pinning, lifecycle, IOMMU quando disponível, fuzz | DMA sem acesso autorizado é negado quando isolável |
| Atualizações adulteradas | Manifestos assinados, chave offline, verificação, rollback seguro | Pacote adulterado/revogado não ativa |
| Crash e perda de dados | WAL, flush, backup independente, logs e recovery | Boot e recuperação após falhas injetadas |
| Uso excessivo de IA | Budget, deadline, limite de iterações, circuit breaker | Interrupção previsível; shell permanece responsivo |

## Credenciais e criptografia

Chaves de conectores e refresh tokens pertencem a um vault isolado; o agente recebe handle a uma operação, não chave bruta. Em perfil hosted, usar biblioteca consolidada e armazenamento autorizado pelo host. Em perfil nativo, aprovar porta auditada e cadeia de confiança antes de utilizar dados reais. Implementações criptográficas Blood não auditadas não protegem produção. Dependência externa auditada precisa de exceção formal à exclusividade da linguagem ou o perfil nativo permanece experimental.

TLS com verificação de certificados e nomes obrigatória para internet; não degradar para HTTP, nem desativar controles para evitar falhas. Chaves de assinatura fora de agentes e CI não privilegiado. Atualização A/B, confirmação após boot, recuperação assinada, política antirollback sustentada por estado confiável (não presumir que NVRAM sozinha é inviolável).

## Privacidade e UX

Telemetria opt-in, local por padrão, sem gravação contínua de conteúdo. Captura de tela, áudio ou localização apenas por ação específica com indicador e exclusões. Busca e memória são inspeccionáveis e editáveis; exportar/apagar com política de retenção, propagação a caches e índices. Logs mostram quem fez o quê, quando, por que foi autorizado (regra/approval ID), estado, resultado e recibo; sem copiar segredos ou dados sensíveis desnecessários.

Resposta de incidente: pausar automações, revogar grants/tokens, isolar serviço, preservar evidências mínimas, restaurar versão segura, reconciliar ações externas incertas, comunicar somente o necessário, rodar regressão antes de reativar.
