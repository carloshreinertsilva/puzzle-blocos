# Estatísticas de uso (Firebase Analytics)

O app Android registra eventos anônimos de uso (`lib/services/analytics.dart`).
Projeto do Firebase: **CapiBlocks** (`capiblocks`, número 731810631964), plano
grátis (Spark), conta cewmusica@gmail.com. App Android `com.capiblocks.app`.
AdMob e Google Play ainda não vinculados (opcional).

## Como foi ligado

1. Em https://console.firebase.google.com, crie o projeto **CapiBlocks** com a
   conta Google da empresa. O Google Analytics é ativado durante a criação.
2. **Adicionar app → Android**, com o pacote `com.capiblocks.app`.
3. Baixe o `google-services.json` e mande para o Claude. Dele saem os 4
   valores de `lib/services/firebase_config.dart`: `api_key`,
   `mobilesdk_app_id`, `project_number` e `project_id`. Esses valores não são
   segredo: ficam dentro de qualquer app publicado.

## Android: o arquivo `firebase.xml`

O Analytics do Android liga antes do Dart e lê o app do Firebase dos
recursos nativos. Como o projeto não usa o plugin `google-services`, esses
valores ficam em `android/app/src/main/res/values/firebase.xml` (os mesmos
de `FirebaseConfig.android`; o teste `test/firebase_android_test.dart`
confere). Sem o `google_app_id` ali o Analytics se desliga sozinho e nenhum
dado do Android chega ao Firebase: foi o que aconteceu até a 1.15.2.

A coleta começa desligada no manifesto e só liga quando o jogo lê a escolha
do jogador (Configurações → Estatísticas de uso).

Para conferir num aparelho:

```
adb shell setprop debug.firebase.analytics.app com.capiblocks.app
```

e veja os eventos chegando em Firebase → Analytics → **DebugView**.

## O que é registrado

| Evento | Quando | Dados |
|---|---|---|
| `level_start` | começa uma partida | modo, fase |
| `level_end` | a partida termina | modo, fase, venceu (1/0), pontos, usou "Continuar" (1/0), progresso (0 a 100), jogadas, segundos, tentativa |
| `revive` | usou "Continuar" | modo, fase |
| `tool_use` | usou uma ferramenta | ferramenta |
| `ad_offer` | apareceu uma oferta de vídeo: Continuar, dobrar estrelas (fases, desafio diário, Infinito, Blitz, Torre), baú extra, continuar na Torre | onde, modo, fase, progresso (no dobrar: estrelas) |
| `double_stars` | dobrou as estrelas de um resultado com um vídeo assistido até o fim | modo (levels, daily, endless, blitz, tower), estrelas |
| `reward_ad` | pediu um vídeo com recompensa | onde, ganhou (1/0) |
| `ad_revenue` | um anúncio foi exibido e o AdMob estimou quanto pagou | tipo, onde, valor, moeda |
| `interstitial_ad` | apareceu um anúncio entre fases | fase |
| `fim_fase_atalho` | tocou num atalho do cartão de vitória: modo liberado, Passe ou Cofrinho | destino, fase |
| `passe_vantagem` | o jogador com o Passe premium usou uma vantagem: a dica grátis extra ou as estrelas em dobro do Desafio diário | tipo (`dica`, `desafio`), estrelas |
| `passe_provar` | tocou num item da temporada para ver no Capi, na tela do Passe | item |
| `obra_end` | terminou uma obra | obra, estrelas |
| `tower_end` | caiu a Torre do Capi | altura, maior combo |
| `tower_wheel` | parou a seta da roleta do bônus (tocou em "Continuar" na Torre), antes do vídeo | multiplicador (1, 1.2, 1.5 ou 3), altura |
| `tower_continue` | continuou a Torre depois do vídeo | altura, multiplicador que aumentou o bloco de cima |
| `screen_open` | abriu vila, torre, obras, guarda-roupa ou missões | tela |
| `abertura` | o jogo apareceu na tela, depois da tela de abertura | ms (do início do código do jogo até o jogo aparecer), primeira (1 se nunca jogou); a partir da versão seguinte à 1.23.0 também quadro, carga e processo (veja "Tempo de abertura") |
| `tutorial_begin` | começou o tutorial com o Capi (primeira abertura) | — |
| `tutorial_passo` | acertou um passo do tutorial | passo (1, 2; até a 1.18 eram 3 passos) |
| `tutorial_fim` | terminou todos os passos do tutorial | segundos |
| `tutorial_pulado` | tocou em "Pular" no tutorial | passo em que estava |
| `primeira_peca` | pôs a primeira peça no tabuleiro, na vida do jogador | modo, segundos desde a primeira abertura |
| `tutorial_complete` | chegou ao menu pela primeira vez, depois de vencer a fase 1 ou de sair dela pela pausa (da 1.18 à 1.20.1 era logo depois do tutorial; até a 1.17, ao vencer a fase 3) | — |
| `guia_menu_passo` | o Capi deu o presente do Guarda-Roupa na primeira vez no menu (até a 1.20.1 eram 3 passos: Vila, Guarda-Roupa e botão de jogar) | passo (1) |
| `natal_presente` | abriu um presente do Natal do Capi (14 a 25/12, um por dia) | abertos (quantos já abriu) |
| `presente_volta` | pegou o presente "O Capi sentiu sua falta" (3 dias ou mais fora, no máximo um a cada 14 dias) | — |
| `socorro` | ficou sem espaço numa das fases 1 a 3 e o Capi abriu lugar de graça (a partida continua, sem derrota) | fase |
| `presente_inicial` | o guia deu o presente do Guarda-Roupa (uma vez na vida) | item |
| `guia_menu_pulado` | tocou em "Pular" no guia (só até a 1.20.1) | passo em que estava (1 a 3) |
| `guia_menu_fim` | fechou o guia (ou tocou no Guarda-Roupa iluminado) | — |
| `lembretes_pergunta` | respondeu à pergunta dos lembretes (uma vez na vida: depois do primeiro presente diário ou, desde a 1.19.0, na volta ao menu depois de vencer uma fase a partir da 2) | aceitou (1/0), origem (`presente`, `vitoria`, `mais`: já tinha um por dia e o Capi perguntou se pode chamar mais vezes) |
| `lembretes` | ligou ou desligou os lembretes | ligado (1/0), permissão do celular (1/0) |
| `casa_enfeite` | pendurou um enfeite na árvore da Casa do Capi | n (quantos já tem, de 12) |
| `casa_dia` | acendeu um dia da Estrela de Natal (a primeira partida terminada no dia) | dia (1 a 7) |
| `casa_salvar` | salvou a sequência da estrela (um vídeo, uma vez só) | dias (os que salvou) |
| `casa_completa` | completou a árvore: 12 enfeites e a estrela | — |
| `casa_presente` | pegou o presentinho diário da árvore completa | — |
| `lembrete_aberto` | abriu o jogo tocando num lembrete | tipo (arvore, natal, volta, presente_sequencia, desafio_sequencia, passe_pronto, passe_perto, vila, presente, generico, conversa), dias de ausência |
| `dica_capi` | o Capi deu a dica do dia no menu (uma por dia, sobre algo liberado e nunca usado) | tema |
| `dica_capi_ver` | tocou em "Ver agora" na dica do dia | tema |
| `convite_cartao` | o Capi mostrou o cartão chamando amigos, na volta ao menu depois de uma vitória ou de um recorde (fase 5 em diante, no máximo a cada 3 dias) | arte (`premios`, `presente`, `vila`) |
| `convite_cartao_convidar` | tocou em "Convidar" no cartão (abre o compartilhamento, que conta também `convite_compartilhado` com origem `cartao`) | arte |
| `convite_cartao_recusa` | fechou o cartão sem convidar ("Agora não" ou tocando fora); depois de 3, o cartão não volta | arte |
| `convite_recompensa` | ganhou as estrelas do dia por compartilhar o convite (uma vez por dia) | estrelas |
| `mais_jogos_visto` | abriu "Mais jogos" (Configurações) ou viu o cartão de outro jogo depois de vencer | jogo (`todos` na folha), onde (`menu`, `resultado`) |
| `mais_jogos_toque` | tocou para abrir a loja de outro jogo ou uma rede social | jogo (ou `instagram`, `tiktok`), onde |
| `mais_jogos_nao` | fechou o cartão de outro jogo sem abrir a loja | jogo, onde |
| `menu_abertura` | o menu abriu janelas sozinho (no máximo 2 por abertura) | dialogos (quantas abriram) |
| `ranking_nome_pergunta` | o menu pediu o nome do ranking (só até a 1.20.1, quando era obrigatório) | |
| `ranking_nome` | o jogador escolheu o nome do ranking (o automático não conta) | origem (`ranking`; até a 1.20.1 também `menu`) |

## Tempo de abertura

O evento `abertura` leva, em milissegundos, as partes da abertura a frio
(só no celular; na web quem cobre o carregamento é a página):

| Parâmetro | O que mede |
|---|---|
| `processo` | do Android criar o processo do app até o código do jogo começar (Android, bibliotecas e motor do Flutter). Só no Android, e só quando o processo nasceu para esta abertura (menos de 60 s antes). |
| `quadro` | do início do código do jogo até o celular mostrar a primeira imagem do jogo (a tela de abertura). |
| `carga` | quanto levou carregar o progresso salvo e montar os serviços, depois da primeira imagem. |
| `ms` | do início do código do jogo até o jogo aparecer no lugar da tela de abertura. Nunca menos que a arte na tela + 0,9 s (`Inicio.tempoMinimo`). |

`processo + quadro` é o mais perto do que a Play Console chama de tempo de
abertura (ela marca como lenta a abertura a frio de 5 s ou mais).
`processo + ms` é quanto o jogador esperou até poder jogar.

Para ver médias por versão no Google Analytics, cadastre `ms`, `quadro`,
`carga` e `processo` como **métricas personalizadas** de evento (Admin →
Definições personalizadas → Métricas, unidade milissegundos) e cruze com a
dimensão "Versão do app". Sem o cadastro, os números chegam mas não aparecem
nos relatórios (ficam só no DebugView e na exportação para o BigQuery).

## Ver os números no terminal

`python tool/estatisticas.py` mostra os últimos 7 dias (ou `28`, ou duas
datas `2026-11-25 2026-11-26`; `--eventos` lista todos os eventos): resumo,
primeiro minuto do jogador novo, origem (anúncio ou não), dia a dia, versões
saída por fase (fases 1 a 15: quantos começaram, terminaram e venceram) e
retenção D1. Lê o Google Analytics pela API com a conta de serviço
`capiblocks-estatisticas@capiblocks.iam.gserviceaccount.com`, que só tem o
papel **Leitor** na propriedade do Analytics (nenhum papel no projeto do
Google Cloud). A chave fica fora do git, em `tool/.ga-estatisticas.json` (ou
no caminho de `GA_CHAVE`); para trocar, crie outra chave na conta de serviço
(Google Cloud → IAM → Contas de serviço) e apague a antiga.

O Firebase também mede sozinho: primeira abertura, sessões, retenção (quantos
voltam no dia 1, 7 e 30), país e modelo do aparelho.

Perguntas que esses dados respondem:
- Em qual fase os jogadores desistem? (`level_end` com `success = 0` por fase)
- Quantos voltam no dia seguinte? (relatório de retenção)
- Quais modos são jogados? (`level_start` por modo, `screen_open`)
- Os vídeos com recompensa são usados? (`reward_ad`)
- De cada 100 jogadores que veem uma oferta, quantos aceitam? (`reward_ad`
  dividido por `ad_offer`, por lugar)
- Quem perde perto da meta aceita mais o "Continuar"? (`ad_offer` e
  `level_end` por faixa de progresso)
- Quanto rende cada tipo de anúncio e cada oferta? (`ad_revenue`)

Os parâmetros que são dimensões no Analytics (`level`, `passo`, `attempt`,
`success` e outras categorias: lista em `dimensoesDeTexto`,
`lib/services/analytics.dart`) vão como texto desde a 1.19.0: o GA4 mostrava
"(not set)" para dimensão personalizada enviada como número. As medidas
(`progress`, `seconds`, `score`…) continuam números. Por isso a "Saída por
fase" só tem dados das versões 1.19.0 em diante.

`progresso` é a parte da meta já cumprida (média das metas da fase); no
Infinito e no Blitz, é a parte do recorde. `tentativa` é 1 mais as derrotas
seguidas na fase. Se o AdMob for vinculado ao Firebase, ele passa a registrar
sozinho o evento `ad_impression` com a receita: nesse caso use um dos dois,
não some.

Os números de anúncios mudam sem versão nova: veja `docs/ajustes-remotos.md`.

O jogador pode desligar as estatísticas em **Configurações → Estatísticas de
uso**. Os dados não alimentam a personalização de anúncios.

## Play Console (junto com o envio da 1.1.0)

Some estes itens às respostas do AdMob em `docs/admob.md`, conferindo o guia
oficial: https://firebase.google.com/docs/android/play-data-disclosure

- **Atividade no app → Interações no app:** coletado; finalidade **análise**.
- **Informações e desempenho do app → Diagnóstico:** coletado; finalidade
  **análise**.
- **IDs do dispositivo ou outros:** coletado (ID da instância do app);
  finalidade **análise**.
- O usuário pode desativar a coleta? **Sim** (Configurações).
