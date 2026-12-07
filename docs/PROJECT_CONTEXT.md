# Contexto técnico do Satisfactory Live AI

Registro de continuidade preparado em **7 de dezembro de 2026**, com base na conversa de concepção e nos testes realizados ao vivo no PC do usuário. O estado do código foi conferido no commit `6d8282f5af796cd5f3bd6ac6bb257f5f17cace74`, que contém o README e os scripts iniciais. Este documento acrescenta o contexto da sessão para orientar futuras implementações.

## Propósito e experiência desejada

O usuário quer conversar por voz com uma IA enquanto joga Satisfactory. A IA deve consultar a partida, entender referências espaciais e executar as operações que o jogo disponibilizar. Exemplos discutidos foram pausar uma máquina, operar equipamentos de uma base, analisar produção e, futuramente, construir estruturas.

O contexto espacial é parte central do projeto. O serviço precisa informar onde o jogador está, para onde olha, em qual área da fábrica está e a qual equipamento está se referindo. Expressões como “essa refinaria”, “a máquina ao lado” e “a base de combustível” devem poder ser resolvidas a partir desses dados.

A visão inicial incluiu um segundo jogador controlado por IA. A exploração técnica começou pelas operações remotas na fábrica. Um personagem visível, com deslocamento, inventário e ações de construção, continua como possibilidade futura e exige trabalho específico no mod.

O usuário pediu que as operações fossem reutilizáveis por diferentes provedores de IA. A interface prevista é um servidor **MCP em Go**. A aplicação de voz pode chamar esse servidor por um cliente MCP ou encaminhar chamadas de função ao serviço local, conforme as capacidades do provedor escolhido.

### Próxima entrega solicitada

Implementar a primeira versão do **serviço em Go** e um **painel simples no navegador**, com atualização durante a partida. O painel deve concentrar as informações necessárias para conferir a posição, a direção, o contexto de localização e os equipamentos candidatos da mira.

O painel serve para depurar e acompanhar o contexto usado pela IA. A interface deve ter pouco texto, identificar claramente o equipamento selecionado e permitir acompanhar a mudança dos dados enquanto o jogador anda ou vira a câmera. Essa solicitação ainda está pendente no estado de código conferido para este documento.

## Estado da entrega

| Componente | Situação registrada |
| --- | --- |
| FRM no jogo do usuário | Instalado e acessado pela API durante a sessão |
| Scripts PowerShell | Três scripts publicados na `main` |
| Operações de leitura, pausa e ping | Fluxos equivalentes testados ao vivo com comandos avulsos |
| Retomada por API | Implementada no script a partir de `status: true`. Falta um retorno específico desse caminho na conversa |
| Scripts consolidados do repositório | Ainda precisam de uma rodada completa no Windows |
| Serviço Go | Próxima implementação solicitada |
| Painel web | Próxima implementação solicitada |
| Servidor MCP próprio | Planejado |
| Aplicação própria de voz | Planejada |
| Identificação por colisão da mira | Dependência futura no jogo/mod |
| Controle do piloto automático de trem | Caso adicional solicitado, com suporte pendente |
| Construção por comandos e personagem IA | Evoluções discutidas |

### Arquivos existentes

| Arquivo | Responsabilidade |
| --- | --- |
| `scripts/Get-PlayerContext.ps1` | Ler a sessão e os jogadores, retornando posição e ângulos |
| `scripts/Find-RefineryInView.ps1` | Estimar refinarias na direção do jogador e ordenar candidatas |
| `scripts/Invoke-RefineryAction.ps1` | Marcar, pausar ou retomar uma refinaria por ID e consultar o resultado da pausa/retomada |
| `.gitignore` | Excluir arquivos locais de configuração, logs, saves e padrões de credenciais |

## Ambiente usado nos testes

| Item | Valor observado |
| --- | --- |
| Sistema do jogo | Windows |
| Instalação alvo dos mods | Windows Client |
| Satisfactory | 1.2.5.2, build 523335 |
| Satisfactory Mod Loader | 3.12.1 |
| FicsIt Remote Monitoring | 1.5.6 |
| Nome da sessão/save | `Paduland` |
| Jogador | `padubuntu` |
| URL local do FRM | `http://localhost:8080` |
| Ambiente de testes manuais | Windows PowerShell e PowerShell ISE |
| Repositório | `rafaelpaduan/satisfactory-live-ai`, branch `main` |

Esses valores descrevem a sessão em que a prova de conceito foi feita. Versões, nomes, porta e IDs devem ser conferidos novamente em uma nova instalação ou execução.

O projeto usa a infraestrutura de mods da comunidade. O SML carrega os mods e o Satisfactory Mod Manager instala os arquivos e suas dependências. A comunidade oferece um Starter Project, cabeçalhos do jogo e o Alpakit para desenvolvimento e empacotamento. Alterações internas de construção ou leitura de colisão podem exigir um mod Unreal C++ compatível com a versão instalada. Os recursos e o apoio do estúdio ao modding motivaram a exploração inicial.

## Inicialização que funcionou

1. Selecionar a instalação **Windows Client** no Satisfactory Mod Manager.
2. Criar ou selecionar o perfil, ativar **Mods** e instalar **FicsIt Remote Monitoring**. O SML foi instalado como dependência.
3. Iniciar o Satisfactory e conferir a presença do Mod Loader no menu principal.
4. Carregar a cópia de teste do save dentro do jogo.
5. Executar no chat do jogo:

   ```text
   /frm http start
   ```

6. Acessar `http://localhost:8080/getSessionInfo` no navegador do PC do jogo.

O comando `/info` também retornou a versão do SML e a lista de mods depois que a instalação foi corrigida. Antes disso, o texto aparecia como mensagem comum, seguido do aviso do jogo sobre comandos de barra. O problema foi resolvido ao instalar e ativar um mod no perfil.

O perfil do Mod Manager é uma coleção de mods. Criar um perfil com um nome deixa essa coleção vazia. A instalação do mod ocorre pelo catálogo ou pelo botão de instalação na página do FicsIt.app. O save é carregado pelo Satisfactory. Os arquivos instalados permanecem disponíveis ao iniciar pela Steam ou pelo Mod Manager.

O teste da API e os comandos PowerShell funcionaram com uma conta normal do Windows. Uma nova janela ou sessão do ISE tem suas próprias variáveis. Os scripts publicados aceitam parâmetros e solicitam o token para reproduzir os testes sem depender das variáveis de outra janela.

## Contrato da integração FRM

### Leituras e ações

| Método e caminho | Uso e evidência |
| --- | --- |
| `GET /getSessionInfo` | Retornou o nome da sessão ativa |
| `GET /getPlayer` | Retornou jogador, posição, rotação e inclinação |
| `GET /getFactory` | Retornou uma lista grande de máquinas |
| `GET /getConstructor` | Recurso documentado para listar construtores. O usuário seguiu com o teste de refinarias |
| `GET /getRefinery` | Permitiu localizar refinarias e ler o estado do alvo por ID |
| `GET /getMapMarkers` | Consultado no teste que tentou capturar um ping manual. O ping esperado ficou ausente do resultado do filtro |
| `GET /getTrains` | Recurso encontrado na integração. Leitura e associação ao trem ocupado ainda pendentes nesta sessão |
| `POST /setEnabled` | Pausa de refinaria, com leitura posterior e identificação visual. O caminho de retomada está implementado no script e ainda requer verificação própria |
| `POST /createPing` | Ping temporário criado na posição de uma refinaria escolhida por ID e conferido visualmente |

O código do FRM inspecionado também registra `setSwitches`, `sendChatMessage` e `setModSetting`. Esses recursos ficaram fora dos testes ao vivo. A lista de operações POST inspecionada contém `setSwitches`, `setEnabled`, `sendChatMessage`, `createPing` e `setModSetting`. Um comando específico para alterar o piloto automático de trem precisa ser verificado ou implementado.

### Campos relevantes

| Campo | Significado empregado nos testes |
| --- | --- |
| `SessionName` | Nome da sessão |
| `Name` em jogador | Nome usado para escolher o jogador local |
| `location.x`, `y`, `z` | Coordenadas do mundo do jogo, usadas na estimativa espacial |
| `location.rotation` | Direção horizontal normalizada pelo FRM, em graus, com zero ao norte |
| `location.pitch` | Inclinação da visão em graus. Os valores negativos observados corresponderam a olhar para baixo |
| `ID` em máquina | Identificador de execução usado para consultar ou alterar o equipamento |
| `Recipe` | Receita configurada na máquina |
| `ManuSpeed` | Velocidade configurada em porcentagem, por exemplo `250` |
| `IsPaused` | Estado de espera da produção |
| `IsProducing` | Produção em andamento no instante da leitura |

Os scripts convertem distâncias das coordenadas do mundo para metros dividindo por 100. A localização do personagem e o ponto de origem de uma construção podem diferir do centro visual da câmera e da máquina.

### Autenticação das ações

As ações testadas usam o cabeçalho `X-FRM-Authorization`. O token foi encontrado na configuração local com a chave `FicsitRemoteMonitoring.uWS.AuthenticationToken`, no `mStringValue` da entrada correspondente.

```text
%LOCALAPPDATA%\FactoryGame\Saved\Config\Windows\GameUserSettings.ini
```

O token também é informado no log de inicialização do mod. A busca genérica por “token” no log retornou muitas linhas, e a chave exata no arquivo de configuração foi o caminho usado para localizá-lo. As páginas antigas que citam `Configs/FicsitRemoteMonitoring/WebServer.cfg` descrevem uma configuração anterior.

Segundo a documentação do FRM, um campo vazio gera um token na inicialização. Um valor configurado pode ser reutilizado enquanto permanecer salvo. O token fornecido no teste foi mantido pelo usuário no PC e utilizado no PowerShell com `Read-Host -AsSecureString`.

Um trecho de documentação de `setEnabled` usa `Authorization`, enquanto a página de autenticação e os testes bem-sucedidos usam `X-FRM-Authorization`. O serviço deve conservar o cabeçalho que funcionou e manter o segredo no backend.

### Alterar e verificar o estado

Exemplo do corpo validado para uma refinaria:

```json
{
  "ID": "ID_ATUAL_DA_REFINARIA",
  "status": false
}
```

`status: false` solicita a pausa e `status: true` solicita a retomada. Na implementação do FRM inspecionada, a ação chama `SetIsProductionPaused` com o booleano invertido.

A resposta `Status: false` foi seguida de uma consulta pelo mesmo ID que mostrou `IsPaused: true` e `IsProducing: false`. Em uma retomada, `IsProducing` pode continuar falso se a máquina estiver aguardando material ou com a saída cheia. Para conferir a ação de pausa/retomada, o campo principal é `IsPaused`.

O LED amarelo/alaranjado ajudou na inspeção visual, mas também aparece em outras situações de espera. A correspondência foi confirmada pelo ID, pela marcação da posição e pelo painel da máquina durante a alteração remota.

O teste com atraso de dez segundos aguardava esse tempo **antes de enviar a ação**, para o usuário voltar ao jogo. A pausa permanecia ativa até uma ação de retomada. Esses atrasos foram recursos do teste manual.

## Evidências da sessão

### Refinarias usadas como referência

| Referência histórica | ID | Observação |
| --- | --- | --- |
| Refinaria A | `Build_OilRefinery_C_2147334833` | Receita Combustível Residual, usada no teste de pausa e marcação |
| Refinaria B | `Build_OilRefinery_C_2147334199` | Refinaria vizinha, usada para conferir a seleção após virar a mira |

Esses IDs são exemplos do save testado. A correspondência deve ser descoberta novamente no estado atual da partida. A implementação em Go deve aceitar IDs obtidos da API e configuração do jogador.

Para encontrar a refinaria A em uma lista grande, o usuário configurou uma máquina com três estilhaços e velocidade de 250%. A busca por `ManuSpeed: 250` ajudou a localizar a entrada. A receita observada foi Combustível Residual, que converte resíduo pesado de petróleo em combustível. Pings por coordenada e uma nova pausa remota resolveram a dúvida entre duas máquinas próximas.

### Leitura da direção sem movimento

| Leitura | x | y | z | rotation | pitch |
| --- | --- | --- | --- | --- | --- |
| 1 | 173106.9523 | 207804.4574 | -6452.2070 | 214.9527 | -28.3717 |
| 2 | 173106.9523 | 207804.4574 | -6452.2070 | 147.8527 | -11.0333 |

A igualdade das coordenadas e a mudança dos ângulos demonstraram que a API fornecia o movimento da orientação durante o teste. São coordenadas virtuais da partida, registradas aqui como evidência histórica.

### Ordenação após corrigir o cálculo

Ao mirar na refinaria A:

| ID | Ângulo em graus | Distância em metros | Alvo de referência |
| --- | --- | --- | --- |
| `Build_OilRefinery_C_2147334833` | 18,1 | 28,4 | Sim |
| `Build_OilRefinery_C_2147412281` | 22,2 | 36,5 | |
| `Build_OilRefinery_C_2147412952` | 33,5 | 48,7 | |

Ao virar para a refinaria B:

| ID | Ângulo em graus | Distância em metros | Alvo de referência A |
| --- | --- | --- | --- |
| `Build_OilRefinery_C_2147334199` | 17,8 | 28,2 | |
| `Build_OilRefinery_C_2147334833` | 41,7 | 28,4 | Sim |
| `Build_OilRefinery_C_2147412281` | 64,6 | 36,5 | |

O ping enviado à posição da primeira candidata da segunda leitura foi conferido no jogo, e o usuário confirmou o resultado. Isso valida a utilidade da estimativa nesse cenário de duas refinarias conhecidas. Os ângulos próximos de 18 graus também evidenciam a diferença entre mirar na superfície visível e alinhar com o ponto de origem usado pelo cálculo.

## Algoritmo de estimativa da mira

O script atual calcula um vetor de direção a partir de `rotation` e `pitch`, compara com o vetor do jogador até a origem de cada refinaria e ordena pelo desvio angular. Candidatas atrás do jogador ou além da distância configurada são descartadas. A distância desempata os ângulos.

Conversão aplicada:

```text
yaw = (rotation - 90) em radianos
pitch = inclinação em radianos
direção = (cos(pitch) * cos(yaw), cos(pitch) * sin(yaw), sin(pitch))
vetor_alvo = posição_da_refinaria - posição_do_jogador
projeção = produto escalar(vetor_alvo, direção)
ângulo = acos(projeção / comprimento(vetor_alvo))
```

O FRM adiciona 450 graus ao yaw do ator e normaliza em 360 graus para produzir o rumo com origem ao norte. A transformação `rotation - 90` recupera a direção usada nas coordenadas do mundo. O código de jogador inspecionado obtém a inclinação de `GetViewRotation().Pitch`.

Os parâmetros atuais são alcance de 80 metros, até três resultados e espera inicial de dez segundos para posicionar a mira. São valores de teste configuráveis. O painel em tempo real deve consultar o contexto sem essa espera manual e apresentar o horário e a validade da última leitura.

### Alcance da identificação atual

A estimativa usa a posição de origem dos objetos. Ela pode classificar uma máquina atrás de outra, atravessar uma parede conceitualmente ou privilegiar objetos em outro andar. Uma refinaria alta pode ter a origem longe da superfície visível que o jogador está apontando. A distância até a origem também difere da distância até a superfície.

A aplicação deve apresentar esse resultado como **candidato estimado pela direção**, com o método e os dados que o originaram. Para retornar o objeto efetivamente atingido pela mira, a extensão do mod precisa consultar o ponto de vista da câmera e executar um raycast/line trace usando as colisões do jogo, ou reutilizar uma referência de interação comprovadamente equivalente. O resultado deve incluir o ID resolvido e o ponto atingido.

No multiplayer ou em servidor dedicado, a posse da câmera e a autoridade para executar ações precisam ser conferidas. Os testes documentados cobriram a instalação local Windows Client.

## Diagnósticos e correções úteis para a continuidade

| Sintoma observado | Causa ou limite encontrado | Encaminhamento validado |
| --- | --- | --- |
| Seletores de instalação e perfil desativados | O Mod Manager ainda estava sem uma instalação reconhecida | Conferir a instalação pela Steam e reiniciar o gerenciador. A seleção posteriormente ficou disponível |
| `/info` aparece como texto de chat e o menu fica sem indicação do loader | O perfil ainda estava sem um mod instalado e ativo | Instalar FRM no perfil, aguardar as dependências e reiniciar o jogo |
| Consulta filtrada retorna vazia ao encadear `Invoke-RestMethod` diretamente | O Windows PowerShell pode enviar o array inteiro como um objeto ao próximo comando | Armazenar a resposta em uma variável antes do filtro ou envolver a chamada entre parênteses |
| Todas as candidatas aparecem com ângulo zero | A chamada de `Math.Min` podia selecionar uma sobrecarga inteira | Forçar ambos os argumentos a `double` |
| Receita aparece como `PlÃ¡stico` | Foi observada uma falha de decodificação/exibição de acentos | O serviço Go deve tratar o JSON como UTF-8 e conferir a exibição no painel |
| `/getMapMarkers` fica sem ping novo | A busca tratava o ping de atenção como marcador persistente de mapa | Usar `createPing` para conferir um ID escolhido e implementar outra forma de ler o alvo |
| POST de pausa retorna sucesso, mas a máquina observada parece seguir ligada | Havia dúvida sobre a correspondência entre a entrada da API e a máquina visível | Consultar o mesmo ID e marcar sua posição. Conferir a alteração no painel da máquina |
| O ISE mostra o texto do script antes do JSON | O console pode mostrar o comando executado junto da saída | O bloco JSON com a sessão e as coordenadas confirmou a execução |

Trecho corrigido do cálculo PowerShell:

```powershell
$cosAngle = [Math]::Min([double]1, [double]($forward / $distanceCm))
```

O FRM consulta marcadores configurados com `AFGMapManager::GetMapMarkers`. O ping de atenção é criado por `Server_SpawnAttentionPingActor`. A inspeção dessas duas implementações esclareceu o limite do primeiro teste de captura de ping. A presença de `RT_Ping` na enumeração da documentação, por si só, ficou insuficiente para demonstrar que pings temporários apareceriam na listagem.

## Primeira arquitetura proposta

```mermaid
flowchart TD
    panel["Painel no navegador"] --> service["Serviço local em Go"]
    client["Cliente IA e voz"] --> mcp["Interface MCP"]
    mcp --> service
    service --> frm["FRM no Satisfactory"]
```

Esta arquitetura descreve a próxima implementação. O repositório conferido contém os scripts que servem de referência para ela.

### Serviço em Go

O serviço deve consultar a sessão e o jogador configurado, obter posição e direção, manter um conjunto de máquinas com seus IDs e coordenadas, calcular candidatas e fornecer um estado compacto ao painel. As leituras do jogador variam com frequência, enquanto o inventário de construções pode ser atualizado em uma cadência própria.

O estado precisa identificar a sessão, o jogador, a hora da captura, a situação da conexão e o método de seleção do equipamento. Em falhas, deve informar que os dados ficaram indisponíveis ou antigos. A escolha de uma área nomeada requer uma definição espacial dessa área. Durante a primeira implementação, é possível configurar áreas como “Base de combustível” por limites ou proximidade, identificando qual método foi adotado.

As ações de pausa e ping já validadas e a retomada disponível no script podem ser compartilhadas pelo painel e pelo MCP. Pausa e retomada devem operar sobre um ID explícito, fazer a leitura de retorno e devolver o resultado verificado. Um equipamento confirmado visualmente pode ser mantido como seleção atual enquanto o usuário observa sua operação.

### Painel solicitado

| Informação | Finalidade |
| --- | --- |
| Conexão com FRM e última atualização | Saber se o estado exibido está atual |
| Sessão e jogador | Conferir qual partida está sendo observada |
| Posição e rumo/inclinação | Acompanhar a localização e a mudança de direção |
| Área identificada, quando houver configuração | Resolver referências como “nesta base” |
| Até poucas candidatas da mira | Comparar ID, distância, ângulo e estado do equipamento |
| Equipamento selecionado e método de identificação | Conferir a referência que uma ação irá usar |

A primeira tela pode reutilizar a seleção estimada já testada. O método deve ficar explícito até existir identificação por colisão. O pedido do usuário prioriza um painel enxuto que permita filtrar e verificar esses dados ao vivo.

### MCP e múltiplos provedores

As operações discutidas para exposição como ferramentas são consultar contexto do jogador, listar candidatas, consultar equipamento por ID, marcar uma posição e alterar Standby. Os nomes e schemas finais devem ser definidos durante a implementação. O servidor MCP deve reutilizar as mesmas operações do serviço Go.

Clientes executando no PC podem acessar o serviço local. Um conector executando na nuvem depende de um caminho de rede até o servidor MCP, como um endpoint remoto autenticado ou um túnel compatível com o cliente. Cada provedor tem suporte próprio a transporte, ferramentas e autenticação.

Na aplicação de voz, a IA recebe ferramentas e pede uma operação. O código do aplicativo pode encaminhar essa chamada ao MCP local e devolver o estado consultado. Também existem conectores de API que chamam servidores MCP remotos diretamente. Isso permite reaproveitar o controle da fábrica com provedores diferentes.

Foi discutida uma página de voz com OpenAI Realtime API/WebRTC, credenciais temporárias de sessão e execução de ferramentas no backend. A API tem faturamento separado da assinatura ChatGPT. O suporte de aplicativos ChatGPT, Codex e conectores depende dos recursos e permissões efetivamente disponíveis na sessão. A integração própria permanece pendente.

## Acesso local e tentativa de controle de trem

Depois de mudar para o aplicativo desktop, o usuário pediu uma ação no trem em que estava. A intenção foi corrigida durante a conversa para **desativar o piloto automático**.

A tentativa desta conversa executou em um ambiente Linux na nuvem. O teste de `http://127.0.0.1:8080/getSessionInfo` recebeu conexão recusada nesse ambiente. Esse resultado descreve a máquina da ferramenta, e o acesso ao FRM do Windows permaneceu indisponível. A ação no trem ficou pendente.

Uma nova sessão deve conferir o sistema e o host em que seus comandos realmente executam, testar a URL e consultar a sessão esperada. Abrir o aplicativo desktop, sozinho, forneceu evidência insuficiente de acesso ao Windows.

O código POST do FRM inspecionado também ficou sem uma função específica de piloto automático. O `setEnabled` percorre máquinas de produção e chaves de circuito. A extensão para locomotivas precisa de uma operação comprovadamente suportada pelo mod ou de implementação dentro do jogo. Também falta demonstrar como associar o jogador ao trem ocupado. Proximidade espacial pode ajudar na investigação, mas o vínculo de ocupação exige dados apropriados.

## Construção como evolução

O usuário perguntou se a IA poderia construir durante a partida. A exploração encontrou exemplos de mods que alteram o fluxo de construção e colocam layouts, máquinas e conexões. A hipótese discutida foi começar pela colocação de uma fundação por comando e depois por blueprints existentes.

Uma extensão desse tipo deve integrar a lógica de construção do jogo, incluindo posição, orientação, validação de colocação, custo e configuração das conexões. A prova de conceito dessa integração ainda precisa ser feita. O FRM inspecionado oferece monitoramento e controles limitados, e essa evolução depende de desenvolvimento específico.

O objetivo de longo prazo inclui pedir uma fábrica ou módulo funcional, analisar produção e orientar expansões. Isso amplia o trabalho para planejamento de layouts e receitas, além do transporte de comandos.

## Continuidade recomendada

1. Conferir a versão atual do código e o acesso real à partida na máquina de execução.
2. Reproduzir os três scripts consolidados no Windows e registrar o resultado.
3. Implementar o serviço Go e o painel solicitados, começando pela leitura ao vivo e pela estimativa documentada.
4. Validar as mudanças de posição e direção e a correspondência de pelo menos dois equipamentos conhecidos. Conferir falha de conexão e retomada da leitura.
5. Expor as operações compartilhadas por MCP e conectar um cliente de IA.
6. Implementar a leitura de colisão/câmera no mod para resolver o alvo com precisão. Priorizar essa extensão quando os cenários de ambiguidade impedirem o uso pretendido.
7. Acrescentar a conversa por voz e tratar o trem como uma capacidade adicional conforme o suporte confirmado.

As entregas devem registrar o que foi implementado, como foi verificado, o que foi observado no jogo e qual dependência ficou pendente. A preferência de comunicação do usuário durante orientação por voz é ritmo lento, frases curtas e um passo por vez. Ele pediu código exibido para copiar comandos.

## Fontes para revalidar detalhes técnicos

- [Guia de instalação e uso do Mod Manager](https://docs.ficsit.app/satisfactory-modding/latest/ForUsers/SatisfactoryModManager.html)
- [Configuração atual do FRM](https://docs.ficsit.app/ficsitremotemonitoring/latest/config/current/config.html)
- [Leitura do jogador](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Read/getPlayer.html)
- [Leitura de fábricas](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Read/getFactory.html)
- [Autenticação de chamadas](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/authentication.html)
- [Standby por API](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Write/setEnabled.html)
- [Criação de ping](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Write/createPing.html)
- [Código FRM de conversão das coordenadas](https://github.com/porisius/FicsitRemoteMonitoring/blob/70aba33d3b0ceef727b54c12678a295b4221b9ad/Source/FicsitRemoteMonitoring/Private/RemoteMonitoringLibrary.cpp)
- [Código FRM de leitura do jogador](https://github.com/porisius/FicsitRemoteMonitoring/blob/70aba33d3b0ceef727b54c12678a295b4221b9ad/Source/FicsitRemoteMonitoring/Private/Endpoints/World/PlayerLibrary.cpp)
- [Código FRM de marcadores](https://github.com/porisius/FicsitRemoteMonitoring/blob/70aba33d3b0ceef727b54c12678a295b4221b9ad/Source/FicsitRemoteMonitoring/Private/Endpoints/World/Session.cpp)
- [Código FRM de pausa e ping](https://github.com/porisius/FicsitRemoteMonitoring/blob/70aba33d3b0ceef727b54c12678a295b4221b9ad/Source/FicsitRemoteMonitoring/Private/Endpoints/World/Communication.cpp)
- [Registro dos endpoints FRM](https://github.com/porisius/FicsitRemoteMonitoring/blob/70aba33d3b0ceef727b54c12678a295b4221b9ad/Source/FicsitRemoteMonitoring/Private/FicsitRemoteMonitoring.cpp)
- [Ferramentas na Realtime API](https://developers.openai.com/api/docs/guides/realtime-mcp)
- [MCP e transportes](https://modelcontextprotocol.io/specification/2025-11-25/basic/transports)

As URLs de documentação com `latest` podem mudar. Os links de código com commit fixo preservam a implementação usada na investigação. Em caso de divergência, confira a versão realmente instalada e registre a evidência obtida.
