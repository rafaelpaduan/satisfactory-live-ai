# Satisfactory Live AI

Projeto para operar uma fábrica de Satisfactory por conversa natural, usando o contexto do jogador e ferramentas expostas por um serviço local em Go. A próxima entrega solicitada inclui um painel simples para acompanhar posição, direção e equipamentos candidatos em tempo real.

O [contexto completo do projeto](docs/PROJECT_CONTEXT.md) registra os objetivos, o ambiente, as evidências dos testes, os limites conhecidos e a próxima implementação. O [prompt de continuidade](docs/NEXT_SESSION_PROMPT.md) pode ser copiado para uma nova sessão de IA.

A prova de conceito atual reúne scripts PowerShell para consultar uma partida aberta, estimar qual refinaria está na direção do jogador e marcar, pausar ou religar uma refinaria por ID. Esta etapa usa o FicsIt Remote Monitoring (FRM) em uma partida local de **Satisfactory para Windows**.

## O que foi validado dentro do jogo

| Teste | Resultado observado |
| --- | --- |
| Sessão e jogador | A API retornou o save ativo, o jogador e sua posição. Ao virar sem andar, as coordenadas ficaram iguais e a rotação e a inclinação mudaram. |
| Controle de uma refinaria | O POST de pausa retornou `Status: false`. Uma leitura separada do mesmo ID retornou `IsPaused: true` e `IsProducing: false`. A máquina foi identificada no jogo. |
| Marcação no mapa | O FRM criou um ping temporário nas coordenadas de uma refinaria escolhida por ID. |
| Estimativa da mira | Duas refinarias vizinhas chegaram ao primeiro lugar em leituras diferentes. Os pings permitiram conferir os resultados no jogo. |

Referência do ambiente: Satisfactory **1.2.5.2** (build **523335**), Satisfactory Mod Loader **3.12.1**, FRM **1.5.6** para Windows Client e Windows PowerShell 5.1 / ISE. Os testes acima foram feitos ao vivo com comandos avulsos. Os scripts deste repositório consolidam essas etapas e precisam de uma rodada de verificação na sua instalação.

## Preparação

1. No **Satisfactory Mod Manager**, selecione a instalação Windows Client e seu perfil de testes. Ative **Mods** e instale o [FicsIt Remote Monitoring](https://ficsit.app/mod/FicsitRemoteMonitoring). O gerenciador inclui o SML como dependência.
2. Abra o jogo e carregue uma cópia do save. No chat do jogo, execute:

   ```text
   /frm http start
   ```

3. Abra `http://localhost:8080/getSessionInfo` no navegador do mesmo PC. A API deve retornar `SessionName`. Se o FRM indicar outra porta, use `-Port` nos scripts.
4. Abra o PowerShell ou o console do ISE na pasta do projeto. Use a mesma conta do Windows que abriu o jogo. Para clonar com Git:

   ```powershell
   git clone https://github.com/rafaelpaduan/satisfactory-live-ai.git
   cd satisfactory-live-ai
   ```

## Reproduzir a prova de conceito

### Ler a posição do jogador

```powershell
.\scripts\Get-PlayerContext.ps1
```

O resultado mostra a sessão, o nome do jogador, `X/Y/Z`, `Heading` e `Pitch`. Rode uma vez, vire sem andar e rode novamente para comparar os ângulos. Use o nome exibido na coluna `Player` no próximo comando.

### Estimar a refinaria à frente

```powershell
.\scripts\Find-RefineryInView.ps1 -PlayerName 'NomeDoJogador' | Format-Table -AutoSize
```

O comando aguarda dez segundos. Volte ao jogo e mire no meio da refinaria durante esse intervalo. O resultado contém até três candidatas dentro de 80 metros, ordenadas pelo desvio em relação à direção da mira. Copie o `ID` da primeira candidata. Os parâmetros `-DelaySeconds`, `-MaxDistanceM` e `-Top` ajustam o teste.

### Confirmar o alvo, pausar e religar

```powershell
$id = 'COLE_O_ID_DA_REFINARIA'
.\scripts\Invoke-RefineryAction.ps1 -Action Ping -Id $id -DelaySeconds 10
```

Use o token de `FicsitRemoteMonitoring.uWS.AuthenticationToken`, encontrado em `%LOCALAPPDATA%\FactoryGame\Saved\Config\Windows\GameUserSettings.ini`. O script solicita o valor no terminal. Depois de inserir o token, volte ao jogo e confira se o ping marca a refinaria que você mirou. Guarde o token fora do repositório.

Com a máquina confirmada, faça o teste de controle em um equipamento que possa entrar em espera. Rode `Pause` e observe o resultado no jogo. Em seguida, rode `Resume` para religar.

```powershell
.\scripts\Invoke-RefineryAction.ps1 -Action Pause -Id $id -DelaySeconds 10
.\scripts\Invoke-RefineryAction.ps1 -Action Resume -Id $id
```

O script consulta `IsPaused` antes e depois da ação. `IsProducing` descreve a produção naquele instante. Uma máquina habilitada pode ficar sem produzir, por exemplo, se a saída estiver cheia.

## Limites e próxima etapa

- A lista inclui candidatas estimadas a partir da posição do personagem e do ponto registrado de cada refinaria. Ela funciona como indicação visual em locais conhecidos. Máquinas alinhadas, em andares diferentes ou atrás de obstáculos podem aparecer como candidatas.
- `getMapMarkers` consulta os marcadores do mapa. O ping temporário de atenção é um objeto separado. Nesta etapa, o ping serve para **mostrar** a localização de um ID já escolhido.
- A próxima entrega solicitada é o serviço Go com um painel de posição, direção e candidatas da mira. A identificação do objeto efetivamente atingido requer consulta de colisão dentro do jogo. O contexto completo descreve essa extensão, as áreas nomeadas e a integração MCP/voz.

## Referências

- [FRM · leitura da sessão](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Read/getSessionInfo.html)
- [FRM · posição e direção do jogador](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Read/getPlayer.html)
- [FRM · dados das máquinas](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Read/getFactory.html)
- [FRM · pausa e retomada](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Write/setEnabled.html)
- [FRM · criação de ping](https://docs.ficsit.app/ficsitremotemonitoring/latest/json/Write/createPing.html)
- [FRM · configuração local](https://docs.ficsit.app/ficsitremotemonitoring/latest/config/current/config.html)
