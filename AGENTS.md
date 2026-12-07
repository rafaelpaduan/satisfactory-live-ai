# Contexto para trabalhar neste repositório

Leia `README.md` e `docs/PROJECT_CONTEXT.md` antes de continuar a implementação. O texto em `docs/NEXT_SESSION_PROMPT.md` fornece uma apresentação autossuficiente do projeto para uma nova conversa.

O estado documentado em 7 de dezembro de 2026 contém três scripts PowerShell. A próxima implementação solicitada é um serviço em Go com um painel simples para observar posição, direção e candidatos da mira, preparando as mesmas operações para MCP.

Ao trabalhar no código, verifique o estado atual do repositório e do ambiente de execução. Os testes ao vivo ocorreram no Windows do usuário. O acesso a `localhost` depende do computador em que cada processo executa.

A seleção pela direção é uma estimativa geométrica. A identificação do objeto atingido pela mira requer dados de colisão do jogo. Registre o método usado e o estado efetivamente verificado ao apresentar um resultado.

Os IDs, o nome do jogador e o nome do save registrados no contexto são referências da sessão de teste. Descubra os valores atuais pela API e aceite configuração para o jogador e a URL do FRM.

Use as implementações existentes como referência para as operações já validadas. O token do FRM deve ser fornecido pela configuração local e usado em memória. Mantenha credenciais fora do Git, dos logs e das respostas do painel.

Documente as entregas e a evidência da verificação. Diferencie uma chamada concluída, o estado retornado pela API e a confirmação observada dentro do jogo. Em orientações por voz, use português, frases curtas, ritmo lento e um passo por vez.
