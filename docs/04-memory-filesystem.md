# 04 — HemoMemory e HemoFS

## Separação entre arquivo e contexto

O arquivo existe independentemente do agente. HemoFS é fonte de verdade dos bytes e metadados de filesystem. HemoMemory é índice derivado de contexto e relações. A busca pode usar texto, embeddings e grafo, mas nunca substitui ACL, content hash ou identificação de versão.

Cada Artifact tem object_id estável, volume UUID, versão, caminho atual, hash, tipo, proprietário, ACL, origem, data, projeto opcional e política de retenção. Movimentações/renomes preservam identidade; cópia cria novo ID vinculado à origem. Versões arquivadas são explícitas (não presumir que todo overwrite guarda histórico infinito).

## Volumes nomeados

Exemplo: `vol://Sistema/Apps/Editor`, `vol://Pessoal/Documentos`, `vol://Trabalho/Projetos`.

O alias visível resolve para UUID de volume por sessão/principal. Não é URL de internet, não é identificador global de segurança e não concede acesso. Para referência durável, usar volume UUID + object_id + versão. Caminhos relativos respeitam raiz da capability e diretório atual. Não permitir escape via `..`, links, aliases, case-folding ou TOCTOU. Validar componente UTF-8 NFC, limite em bytes, sem NUL, / ou :; preservar case-sensitive inicialmente; fixar a versão Unicode conforme a especificação. HemoShell pode traduzir sintaxe estrangeira sem modificar semântica de segurança.

## HemoMemory: dados

- ArtifactRef, Version, Project, PersonRef, Event, ConversationRef, TaskRef, Source, AccessGrant, RetentionRule.
- Relações: criado-em, pertence-a, versão-de, mencionado-em, relacionado-a, enviado-em.
- Cada evidência guarda origem, instante, versão, confiança, classificação e permissão.
- Pesquisa híbrida: filtro ACL antes da recuperação, lexical + metadados + semântica, reranking; nenhum resultado de usuário/volume não autorizado.
- Resolver “ontem” pelo timezone do usuário, “última versão” por revisão confirmada, “aquele documento” por evidência. Perguntar quando houver ambiguidade relevante.
- Importação incremental, deduplicação por hash e ID; filtrar segredos e arquivos excluídos.
- Exclusão/revogação invalidam cache, índices vetoriais e resultados derivados. Proveniência e referências de auditoria podem reter apenas IDs mínimos conforme política.
- Sincronização cifrada futura: chaves por dispositivo, revogação, conflito explícito, tombstones e retenção. Nenhuma sincronização implícita.

Catalog, eventos e índice podem usar KV transacional ou biblioteca SQL portável; bsqlite é candidato de pesquisa, não dependência de boot. Embeddings são recriáveis. Não armazenar credenciais no banco de contexto nem enviar dados classificados a modelos remotos sem permissão.

## HemoFS: formato de disco experimental

**Decisão v0.2:** substituir o desenho COW de metadados da v0.1 por B-Tree e Write-Ahead Logging (WAL). Formato não congelado. Inicialmente bloco lógico 4096 bytes; setores físicos e tamanho de gravação atômica tratados como propriedades do dispositivo, não presumidos.

```mermaid
flowchart TB
  S["Superblocos redundantes / versão"] --> J["Journal WAL circular"]
  S --> T["B-Tree de objetos"]
  S --> D["B-Tree de diretórios"]
  S --> F["Mapa de blocos livres / extents"]
  T --> E["Extents de dados"]
  J --> T
  J --> D
  J --> F
```

Layout preliminar: bloco reservado; superblocos A/B fisicamente separados conforme granularidade e alinhamento; arena WAL com checksums e sequência; árvore de objetos, diretórios, extents e mapa de espaço livre. Cada volume contém UUID, versão, geração, flags de compatibilidade, tamanhos e endereços de estruturas, posição do WAL, checksum. Campos, offsets, endianness e limites serão normativos apenas após prova de recuperação. CRC detecta corrupção acidental, não autentica.

### Modelo transacional e garantia

Primeira edição: WAL de metadados com modo ordered para dados. Gravação confirmada deve ter semântica explícita:

1. Reservar espaço para log, metadados e dados antes de iniciar.
2. Escrever novos blocos de dados; para substituição atomicamente visível, não sobrescrever a versão anterior no local; usar novos extents temporários ou journaling integral de dados.
3. Flush de dados.
4. Anexar registros redo dos metadados com txid, sequência, tamanho e CRC; anexar registro commit.
5. Flush do WAL; somente então confirmar durabilidade de transação. Aplicar páginas de metadados na área principal; checkpoint após persistência.
6. Liberar espaço somente após a versão anterior não ser mais necessária. Não reutilizar região de log antes de checkpoint comprovado.

Metadados não confirmados nunca podem vazar para páginas home antes de persistir o log necessário. WAL de metadados com escrita in-place **não** garante atomicidade de todo conteúdo de arquivo; distinguir write, fsync, atomic replace e crash consistency. Versões e snapshots duráveis precisam reservar os blocos referenciados. Sem suporte de flush confiável, montar somente leitura ou sinalizar explicitamente ausência de durabilidade.

### Recovery e testes

Validar ambos superblocos, journal e checksum, aplicar apenas transações comprometidas na ordenação correta e de modo idempotente. Recuperação torna o índice consultável somente após reconciliar free map e árvores. Lidar com wrap do journal, sequência, ENOSPC, setores rasgados, replay duplicado, links cíclicos, sobreposição, I/O errors. Reparo offline, cópia antes de alteração, nada de selecionar disco físico automaticamente.

### Desenvolvimento independente

- Implementar biblioteca de B-Tree e WAL em Blood contra dispositivo de blocos simulado, com imagens de dados sintéticos.
- Property tests e comparação com modelo de mapa/diretório em memória.
- Injetar falhas em cada write/flush/checkpoint, reiniciar e verificar: confirmação sobrevivente, transação incompleta não publicada, nenhuma referência a espaço livre.
- Manter `formatar`, `verificar`, `recuperar`, `exportar` e `snapshot` somente após contrato específico; operações destrutivas exigem objeto explícito, backup e confirmação.
- Integrar ao kernel somente depois de dispositivo VirtIO-blk e IPC confiáveis.
