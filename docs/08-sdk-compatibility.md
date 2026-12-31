# 08 — SDK, instalação e HemoCompat

## SDK e aplicativos nativos

Manifesto versionado contém app ID, versão, ABI, dependências, hashes/assinatura, comandos, capabilities solicitadas, classificação e limites. Package Manager staging -> validação -> ativação transacional -> confirmação; preservar versão anterior até integridade. Catálogo reconstruível dos manifestos e objetos. Aplicativo sem autorização não escreve em vol://Sistema. Formato .happ é candidato, ainda não definido. No MVP hosted, manifesto de ferramenta/serviço; no nativo, ELF64 com note ABI e segmentos validados.

APIs de arquivos, tarefa, eventos, janelas, IPC, relógio e rede por contrato; errors tipados. SDK não passa ponteiros arbitrários entre processos. Libs e interfaces devem permitir aplicativos sem usar IA.

## Compatibilidade em camadas

1. HemoShell traduz comandos conhecidos (não binários).
2. Portar código-fonte para SDK/contratos Blood OS.
3. Personalidade Linux ELF x86-64 restrita, inicialmente binários estáticos simples. Traduzir syscalls, errno, sinais, mmap, TLS, threads, futex e semântica de paths apenas conforme matriz de suporte. Dynamic linker/glibc são marcos separados.
4. Personalidade PE32+/Win32 restrita com APIs de loader, imports, relocations, TLS callbacks, SEH, PEB/TEB e funções selecionadas. DirectX, COM, drivers Windows e anti-cheat fora do MVP.
5. Emulação/virtualização em espaço separado: VM-exits, EPT/NPT, dispositivos e requisitos de licença. Sem prometer compatibilidade universal.

Cada processo estrangeiro opera em sandbox e não herda direitos de agente. Traduzir filesystem/nomes/registro não autoriza acesso a volumes. Compatibility matrix por app e versão com testes de comportamento, regressão e falha explícita.

Não começar por Windows/Linux compatibility; validar experiência nativa antes. O hosted usa mecanismos documentados do SO hospedeiro e não afirma que um aplicativo roda no kernel HematoOS.
