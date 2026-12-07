# Prompt para continuar em uma nova sessão

Copie o texto do bloco abaixo. Ele apresenta o propósito do projeto e o ponto de continuidade. A documentação técnica detalhada está em `docs/PROJECT_CONTEXT.md`.

```text
Quero continuar o projeto Satisfactory Live AI. Este prompt transfere o contexto de uma sessão longa de concepção e testes ao vivo em 7 de dezembro de 2026.

Repositório
https://github.com/rafaelpaduan/satisfactory-live-ai

Comece conferindo o estado atual do repositório e leia AGENTS.md, README.md e docs/PROJECT_CONTEXT.md. O contexto abaixo descreve a última sessão conhecida. Se já houver novas implementações, considere o código e seus registros de validação mais recentes.

PROPÓSITO
Quero conversar naturalmente por voz com uma IA enquanto jogo Satisfactory. Ela deverá entender minha posição, direção, área da fábrica e o equipamento ao qual estou me referindo. Exemplos de comandos são consultar uma refinaria, pausar essa máquina, marcar um equipamento e operar uma base. Futuramente quero construir módulos e fábricas por comandos.

O início da ideia foi um segundo jogador controlado por IA. Começamos comprovando leituras e ações dentro da partida. O personagem visível e a construção são evoluções que ainda precisam de integração específica com o jogo.

Quero um serviço em Go com interface MCP para reutilizar as mesmas operações com diferentes provedores de IA. A voz poderá ser um cliente desse serviço. Discutimos uma página com OpenAI Realtime/WebRTC e execução local de ferramentas. A conexão de voz ainda precisa ser implementada e pode usar outros provedores conforme seu suporte.

PRÓXIMA ENTREGA SOLICITADA
Implemente a primeira versão do serviço em Go e um painel simples no navegador. Quero monitorar em tempo real onde estou, para onde olho, o contexto de localização e quais equipamentos são candidatos da mira. Use pouca informação, suficiente para filtrar e confirmar os resultados.

A base deve consultar o FRM, reutilizar as operações que já funcionaram e preparar sua exposição por MCP. Mostre conexão, última atualização, sessão/jogador, posição/direção, candidatas e seleção atual. A definição das áreas nomeadas também precisa de implementação ou configuração. Identifique a origem e a validade dos dados exibidos.

ESTADO VALIDADO
O repositório inicialmente recebeu três scripts PowerShell e um README. Os fluxos correspondentes foram executados ao vivo com comandos avulsos. Os scripts consolidados ainda precisam ser verificados como conjunto no Windows.

Ambiente usado
- Satisfactory 1.2.5.2, build 523335, Windows Client.
- Satisfactory Mod Loader 3.12.1.
- FicsIt Remote Monitoring 1.5.6.
- Sessão Paduland, jogador padubuntu.
- API em http://localhost:8080.
- Windows PowerShell e ISE como ferramentas de teste.

No chat do jogo, /frm http start ativou a API. /info confirmou o SML e os mods após instalar FRM no perfil do Mod Manager. O save é carregado no próprio Satisfactory.

As leituras /getSessionInfo, /getPlayer, /getFactory e /getRefinery funcionaram. O jogador retorna location com x, y, z, rotation e pitch. As máquinas retornam ID, Recipe, ManuSpeed, IsPaused e IsProducing.

POST /setEnabled com corpo {"ID":"ID_DA_MAQUINA","status":false} pausou uma refinaria. status true pede retomada. A confirmação usa uma leitura nova do mesmo ID. IsPaused true confirmou Standby. IsProducing pode ser false por saída cheia ou falta de insumo, mesmo com a máquina habilitada.

A retomada manual foi observada no jogo. O caminho de retomada por API está no script e ainda precisa de uma verificação própria.

POST /createPing com x, y e z marcou uma refinaria por sua posição. O ping é temporário e foi visto no jogo. A tentativa de capturar pings manuais por /getMapMarkers ficou sem resultado, porque o ping de atenção e os marcadores configurados usam estruturas distintas na implementação inspecionada.

Autenticação
As ações usaram X-FRM-Authorization com o token de FicsitRemoteMonitoring.uWS.AuthenticationToken. Ele foi encontrado no mStringValue da entrada correspondente em
%LOCALAPPDATA%\FactoryGame\Saved\Config\Windows\GameUserSettings.ini
Use o segredo apenas na configuração local/backend e em memória. Mantenha-o fora do Git, do frontend e dos logs.

IDENTIFICAÇÃO DA MIRA
Já estimamos candidatas com posição e direção. O script Find-RefineryInView.ps1 calcula yaw = rotation - 90, utiliza pitch e compara o vetor de visão com o vetor até a origem de cada refinaria. Filtra objetos à frente, usa alcance padrão de 80 metros e ordena por desvio angular, com distância como desempate.

Foram verificadas duas refinarias vizinhas. Mirando na primeira, o ID Build_OilRefinery_C_2147334833 ficou no topo com 18,1 graus e 28,4 m. Ao virar para a outra, o ID Build_OilRefinery_C_2147334199 ficou no topo com 17,8 graus e 28,2 m. Pings confirmaram a correspondência no jogo. Esses IDs são referências históricas e devem ser descobertos/configurados na nova execução.

A seleção é uma estimativa pela origem dos objetos. Ela ainda pode confundir máquinas alinhadas, objetos de outro andar e obstáculos. A identificação exata exige leitura da câmera e colisão/raycast dentro do jogo ou uma referência de interação equivalente. No painel, apresente o método de seleção e a condição de ambiguidade.

Correções já aprendidas
- Em Windows PowerShell, armazene o retorno de Invoke-RestMethod em variável ou use parênteses antes de filtrar o array.
- Math.Min exigiu argumentos double explícitos. O inteiro 1 produziu ângulos zero no cálculo anterior.
- Houve acentos mal decodificados, como PlÃ¡stico. Trate JSON e frontend como UTF-8.
- Os dez segundos de espera nos scripts eram para voltar do ISE ao jogo antes da leitura/ação. São um recurso do teste manual.
- O ISE mostra o código executado e depois a resposta. O JSON da sessão confirmou a execução.

ACESSO À PARTIDA
Confira em qual computador seus comandos realmente executam. A conversa anterior continuou num Linux na nuvem mesmo depois de abrir o aplicativo desktop. A chamada local à porta 8080 foi recusada nesse ambiente, e ficou sem conexão ao FRM do Windows. Teste a URL e o nome da sessão antes de concluir que há acesso ao jogo.

CASO ADICIONAL PENDENTE
O usuário pediu para desativar o piloto automático do trem que estava ocupando. A intenção foi corrigida de motor para piloto automático. A ação ficou pendente por acesso local e falta de uma operação específica comprovada na integração.

O FRM inspecionado registrava POSTs setSwitches, setEnabled, sendChatMessage, createPing e setModSetting. setEnabled foi validado para máquinas de produção. Antes de acrescentar controle de trem, confira /getPlayer, /getTrains e a capacidade real do mod de associar ocupação e alterar piloto automático. Trate isso como uma extensão das capacidades do projeto.

FORMA DE CONTINUAR
Prossiga com a implementação autorizada do serviço Go e do painel, usando o código existente como referência e registrando decisões reversíveis. Confira os endpoints realmente disponíveis. Para recursos que exigirem extensão no jogo, descreva a dependência concreta e avance nas partes independentes.

Valide o serviço por suas entradas normais e registre o que foi comprovado, inclusive conexão indisponível, retomada, atualização da posição/direção, estimativa da mira e verificação de alterações por ID. Atualize a documentação para a próxima IA distinguir planejamento, implementação e observação no jogo.

Nas orientações por voz, fale em português, devagar, com frases curtas e um passo por vez. Mostre comandos e código para eu poder copiar.
```
