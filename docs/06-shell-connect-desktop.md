# 06 — HemoShell, HemoConnect e HemoDesktop

## HemoShell

Dois modos claramente distintos: conversacional (intenção, plano, ferramentas) e comando literal (lexer/parser, AST, argv, redirecionamento e pipeline). Nada de transformar texto arbitrário em comandos shell por concatenação. Não promover automaticamente intenção a código de terminal. Um comando desconhecido produz ajuda ou pergunta, não execução por aproximação.

| Intenção | Nativo | Tradução reconhecida |
|---|---|---|
| listar | listar | ls, dir |
| entrar | entrar | cd |
| mostrar localização | onde | pwd |
| ler | ler | cat, type |
| copiar | copiar | cp, copy |
| mover | mover | mv, move |
| apagar recuperável | apagar | rm, del (somente subset validado) |
| processos | tarefas | ps, tasklist |
| limpar terminal | limpar | clear, cls |

Tradutor semântico analisa flags e argumentos conhecidos, mapeia paths de forma segura para volumes, mostra diferenças de comportamento quando necessário. Opções como recursão/overwrite/force, wildcards, symlinks e escapes requerem contrato explícito. Tradução de comandos não é compatibilidade binária. Redirecionamento, pipes e stdout/stderr tipados; quotas de saída; código de saída; diretório baseado em capability. Administrador opt-in; histórico sem segredos e com exclusão.

## HemoConnect

Registro de ferramentas versionado. Cada ferramenta declara schema de entrada/saída, operações de leitura/escrita, escopos, ambiente, dados transmitidos, classificação de efeitos, dry-run, idempotência, timeout e método de verificação.

Conectores locais externos passam por credenciais isoladas; interfaces formais com HTTP/JSON e protocolos de ferramentas (por exemplo MCP, somente quando a implementação e permissionamento forem validados). Conector externo não fornece autoridade por si só. Restringir destinos, egress, arquivos e chamadas; importar primeiro metadados autorizados; executar ações com token temporário.

## HemoDesktop

Interface híbrida: chat global, painel de atividade, resultados verificáveis, documentos, permissões, agenda, pesquisa e terminal. A UI não apresenta progresso como sucesso antes de evidência. Mostra contexto ativo, fontes e versões, estado de conexão/modelo, custo e ações pendentes de aprovação.

Fluxo de documento: miniatura/preview, versão exata, comparação, fonte e ações; mas também "abrir no explorador" para inspeção. Explorador clássico opcional. Painel de espaço: explicar uso de disco por categoria, recomendar organização, oferecer recuperação reversível; jamais excluir silenciosamente Downloads.

Acessibilidade: teclado, foco visível, texto, contraste, escala, leitores de tela, atalhos configuráveis. Input físico e capture explicitamente controlados; apps não leem buffer de outras janelas sem autorização.

Perfil hosted usa backend gráfico suportado do host. Perfil nativo começa por GOP/framebuffer, depois compositor e VirtIO-gpu. Surfaces compartilhadas com tamanho, stride, formato, limites, damage, fence e quota; compositor aplica clipping, z-order e foco. Renderização 3D e GPU real só após base 2D aprovada.
