# Estratégia de crescimento dos jogos Capi (15/12/2026)

Escrita na madrugada de 15/12/2026 a pedido do Carlos. Os números vêm do Google Analytics
(API), da Play Console, do Business Suite e do TikTok Studio, lidos em 15/12. A tabela
completa está em `dados-2026-12-15.md`, nesta pasta. O painel diário
(`D:\Claude\_painel`) acompanha as metas daqui.

## 1. Onde estamos, em números

| Jogo | Situação | Instalações (Play) | Jogadores em 28 dias | Voltam no dia seguinte (D1) | Receita em 28 dias |
|---|---|---|---|---|---|
| CapiBlocks | Produção (1.23.0 no ar desde 14/12) | 1,74 mil aquisições; 673 aparelhos ativos no mês | 308 ativos, 277 novos | 12% dos que vieram por anúncio; 15% dos demais | US$ 0,87 em anúncios (284 impressões) |
| CapiWisp! | Produção (1.10, só em 7 países) | 2 aquisições, 6 instalados | 46 no Analytics, cerca de metade aparelho de teste | sem base para medir | US$ 0,65 |
| CapiFind! | Produção (0.3.1) | 1 aquisição | o jogo não tem estatísticas | sem medição | US$ 0,01 |
| CapiHard | Teste interno e TestFlight (1.0.5) | não lançado | só testadores | | |

Na Play Console (28 dias até 13/12), o CapiBlocks teve 1.729 aquisições e 1.185 perdas: 69% de
quem instalou já desinstalou. Sobram 550 instalações, 379 no Brasil. A ficha converte bem (47%
dos visitantes instalam), mas quase ninguém chega a ela de graça: 17,3 mil exibições na
navegação da loja viraram 35 instalações. A abertura do jogo é lenta em 15% das vezes (14
pontos acima de jogos parecidos). Nota 4,6 com 9 avaliações; duas de 05/12 estão sem resposta.
O AdMob rendeu US$ 2,30 em 28 dias, somando os jogos.

Redes (@playcapigames): Instagram com 41 seguidores (3.139 visualizações e 0 cliques no link em
30 dias) e TikTok com 5 (1,3 mil visualizações em 28 dias). Um Reel passou
de mil visualizações (CapiWisp!, 13/12: 1.185 views, 6 s de tempo médio), com 1 visita ao
perfil e nenhum clique no link.

### O que os números dizem

1. **O balde está furado.** No CapiBlocks, de 231 jogadores que vieram do anúncio, 30
   voltaram no dia seguinte (12%) e 3 voltaram no sétimo dia (1%). Em 7 dias, 23 pessoas
   instalaram e 23 desinstalaram. Trazer mais gente agora é pagar para encher um balde
   furado: os R$ 390 da campanha renderam menos de R$ 5 em anúncios.
2. **Quem fica, joga muito.** Os jogadores que não vieram de anúncio jogam 54 a 83 minutos
   na semana; os de anúncio, 4 minutos. O jogo prende quem passa do começo. O problema é o
   primeiro dia, não o jogo.
3. **O começo perde gente.** Só 64% a 77% terminam o tutorial, e a fase 3 derruba 40% de
   quem a começa (58% vencem). Quem não vence nos primeiros minutos não volta.
4. **Três jogos não têm público.** CapiWisp! e CapiFind! estão na loja com 3 e 1
   instalações. Ninguém os encontra: não aparecem na busca e os vídeos não levam à loja.
5. **Metade da casa está no escuro.** O CapiFind! não mede nada e as estatísticas do
   CapiWisp! e do CapiHard só abrem no navegador. Sem número, cada mudança é um palpite.
6. **Vídeo dá vista, não dá instalação.** 1.185 visualizações viraram 0 cliques. Falta o
   caminho entre ver e instalar (o nome do jogo cedo, o convite falado, o link fácil).

## 2. Ordem das coisas

O crescimento sai de quatro alavancas, nesta ordem. Pular a ordem desperdiça dinheiro e
esforço.

1. **Segurar** quem chega (retenção do primeiro dia).
2. **Ser achado** de graça (busca da loja, um jogo levando ao outro).
3. **Ser compartilhado** (motivo para o jogador chamar um amigo).
4. **Ampliar** com vídeo e, por último, com dinheiro.

### Metas e travas

| Número | Hoje | Meta de 30 dias | Para que serve |
|---|---|---|---|
| D1 do CapiBlocks (todos os novos) | 8% a 14% | 25% | Trava do dinheiro: abaixo de 20% não se paga anúncio |
| Tutorial terminado | 64% a 77% | 85% | Primeiro minuto |
| Fase 3 vencida | 58% | 80% | Primeira derrota cedo demais |
| Desinstalações ÷ instalações na semana | 100% | menos de 60% | Balde |
| Avaliações na Play (CapiBlocks) | 9 | 30 | Busca da loja |
| Instalações orgânicas por semana (4 jogos) | cerca de 10 | 60 | Ser achado |
| Seguidores Instagram / TikTok | cerca de 40 / 5 | 150 / 100 | Com 100 as redes mostram horário e público |
| Cliques no link `/jogos` por semana | perto de 0 | 30 | Vídeo virar instalação |

## 3. Plano orgânico (sem gastar)

### A. Segurar: primeiro dia do CapiBlocks (sessão de desenvolvimento)

É a ação de maior retorno de tudo o que está neste documento.

0. **Abrir rápido.** A Play Console marca 15% das aberturas como lentas, contra 1,5% de
   jogos parecidos. Quem veio de um anúncio desiste na tela de carregamento. Medir o tempo
   até a primeira tela (evento `abertura` com os milissegundos, como o CapiWisp! já faz) e
   adiar para depois do menu tudo o que não é preciso para mostrá-lo (anúncios, compras,
   sons, artes da vila).

1. **Primeira vitória em 60 segundos.** Tutorial de no máximo 3 toques e fases 1 a 5
   impossíveis de perder. A fase 3 hoje reprova 4 em cada 10.
2. **Um motivo para voltar amanhã, mostrado hoje.** No fim da primeira sessão, a tela
   mostra o presente de amanhã (a Casa do Capi já faz isso com a estrela de 7 dias: levar
   a mesma ideia para o primeiro dia de todo jogador novo, fora do Natal).
3. **Lembrete pedido cedo e do jeito certo.** Em 14 dias, só 11 jogadores viram a pergunta
   do lembrete e 7 aceitaram (64%, ótimo). O pedido precisa aparecer para todos, depois da
   primeira vitória, com o motivo ("te aviso quando o presente de amanhã chegar").
4. **Medir por versão.** Cada mudança sai numa versão e o painel compara D1 e tutorial da
   versão nova com a anterior. Uma mudança por vez.
5. **Mesma receita nos outros jogos.** CapiWisp!: meta do README (85% jogam a primeira
   partida, 60% jogam 3). CapiFind!: ligar as estatísticas antes de qualquer divulgação.

### B. Ser achado: loja e jogos se indicando

1. **Busca da Play.** A maior fonte gratuita de um jogo casual é a busca da loja. Título,
   descrição curta e as primeiras linhas com as palavras que as pessoas digitam ("jogo de
   blocos", "quebra-cabeça de blocos", "capivara"), sem deixar a ficha com cara infantil
   (regra dos 13+).
2. **Experimentos de ficha** (de graça, na Play Console → Experimentos da página "Detalhes
   do app"): testar ícone, primeira captura e descrição curta, um de cada vez, 50/50, por
   7 dias. Decide pelo número de instalações, não pelo gosto.
3. **Fichas em inglês e espanhol.** O CapiBlocks fala 3 idiomas e o CapiFind! fala 6, mas
   a ficha só convence em português. Traduzir título, descrição e capturas abre a busca
   de outros países sem custo.
4. **Mais avaliações.** 9 avaliações (nota 4,6) é pouco para a loja confiar. Pedir a nota
   no momento feliz (depois de um recorde ou de completar a árvore), uma vez só, a quem já
   jogou 3 dias. Responder todas as avaliações (há duas de 05/12 sem resposta).
   O CapiWisp! está liberado em só 7 países: abrir para os mesmos 178 dos outros jogos.
5. **Um jogo leva ao outro.** O "Mais jogos" já existe nos quatro. Falta medir toques e
   pôr o convite no momento certo (fim de uma sessão boa, nunca na derrota). Enquanto os
   outros jogos não têm público, o CapiBlocks (673 aparelhos ativos) é o único canal de
   lançamento que temos de graça: usar a tela de novidades dele para apresentar o CapiWisp!
   e o CapiHard.
6. **iPhone.** Lançar na App Store abre uma segunda loja inteira. O CapiHard já tem o
   rascunho pronto; o CapiBlocks está no TestFlight.
7. **Web como vitrine.** As versões de navegador (Vercel) servem para portais de jogos
   grátis (CrazyGames, Poki, itch.io aceitam jogos HTML5) com botão para a loja. Não é
   para os vídeos (neles o foco é o app), é para ser achado por quem procura jogo grátis.

### C. Ser compartilhado

1. **Cartão do dia no CapiWisp!** A lagoa é a mesma para todos no dia: é o único jogo da
   casa com assunto natural ("passei dos 300 m, e você?"). Cartão em imagem com a
   distância e o desafio, com link que abre a loja certa. É o gancho de crescimento mais
   barato que temos.
2. **Desafio da semana** (proposta em `docs/marketing/desafio-da-semana.md`): um placar
   por semana no CapiBlocks, com o resultado anunciado nas redes.
3. **Desafiar um amigo** por link no Duelo do CapiBlocks: em 14 dias, 1 jogador
   compartilhou. O botão precisa aparecer na vitória, com o texto pronto.

### D. Ampliar com vídeo (sessão de marketing)

1. **Repetir o que funcionou.** O Reel de 1.185 views abriu em movimento, com provocação e
   cena clara. Regra para todo vídeo: nome do jogo desde o primeiro quadro, convite antes
   dos 6 segundos ("grátis na Play Store"), pergunta que se responde com uma letra ou
   número.
2. **Um vídeo por dia bem feito rende mais que dois médios.** Manter 2 por dia só enquanto
   houver material forte; medir por formato, não por quantidade.
3. **Responder comentário com vídeo** e fixar a resposta: é o que as redes mais
   distribuem para conta pequena.
4. **YouTube Shorts** com os mesmos arquivos: terceira vitrine gratuita e a única em que o
   vídeo continua rendendo por meses. Precisa do seu OK para criar o canal.
5. **Carona na capivara.** Páginas de capivara e de memes têm o público pronto. Comentar,
   fazer dueto e oferecer vídeo pronto em troca de marcação.
6. **Séries com dia fixo:** "A, B ou C?" (terça), "Você passa disso?" do CapiWisp!
   (quinta), "Quantas mortes?" do CapiHard (sábado). Série cria hábito de quem segue.

## 4. Alternativa de investimento baixo

Só começa quando o D1 do CapiBlocks passar de 20% por 7 dias seguidos (o painel avisa).
Antes disso, o dinheiro compra desinstalação.

| Passo | Quanto | O quê | Como saber se valeu |
|---|---|---|---|
| 1. Impulsionar o melhor vídeo | R$ 10 por dia, 5 dias (R$ 50) em cada rede | Reel e TikTok que já foram bem sem pagar, para o Brasil, 18 a 44 anos, interesse em jogos casuais | Custo por seguidor abaixo de R$ 1; chegar a 100 seguidores |
| 2. Campanha de app no Google, do jeito certo | R$ 20 por dia (R$ 600 no mês) | Só Brasil, otimizando para um evento de jogo (terminar o tutorial ou jogar 3 partidas), não para instalação; vídeos que já provaram no orgânico | Custo por jogador que volta no dia seguinte abaixo de R$ 2 |
| 3. Páginas de capivara e de memes | R$ 50 a R$ 150 por publicação | 2 ou 3 páginas pequenas (10 a 100 mil seguidores), vídeo nosso pronto | Instalações no dia, pelo link com origem marcada |
| 4. Lançamento do CapiHard | R$ 150 uma vez | Impulsionar o vídeo de lançamento na semana em que sair nas duas lojas | Primeiras 100 instalações e 10 avaliações |

Total do primeiro mês: R$ 300 a R$ 900, conforme os passos ligados.

**Crédito do Google Ads:** a conta tem a promoção de R$ 1,2 mil em crédito para quem gastar
R$ 1,2 mil até 19/01/2027. Já foram R$ 390; faltariam cerca de R$ 810. Só vale correr atrás
se a trava do D1 abrir antes do Natal; gastar R$ 810 com o balde furado para ganhar crédito
é trocar dinheiro por desinstalação.

**O que não fazer:** campanha otimizada para instalação (traz quem instala e apaga),
países fora do Brasil e Portugal antes de a ficha estar traduzida, comprar seguidores,
anunciar jogo sem estatísticas ligadas.

## 5. Quem faz o quê

| Frente | Dono | Primeira entrega |
|---|---|---|
| Primeiro dia do CapiBlocks (A1 a A4) | Capiblocks - Dev | Versão com fases 1 a 5 sem derrota e presente de amanhã |
| Estatísticas do CapiFind! e leitura automática dos quatro jogos | CapiFind! - Dev e Carlos (dar o papel Leitor) | Painel lendo os quatro |
| Cartão do dia e engasgos do CapiWisp! | CapiWisp! - Dev | Versão no teste interno |
| Fichas, experimentos da loja, vídeos e redes | Marketing | Experimento de ícone ou captura no CapiBlocks |
| Lançamento do CapiHard nas duas lojas | CapiHard! - Dev e Carlos (OK de produção) | Data de lançamento |
| Painel diário e cobrança das metas | Agente diário (7h30) e coordenador | Relatório em `D:\Claude\_painel\relatorios` |

## 6. Ritmo

- **Todo dia, 7h30:** o painel diz o que mudou e propõe até 3 ações.
- **Toda segunda:** o painel lê também a Play Console e as redes; o coordenador confere a
  fila de ações com cada sessão.
- **A cada versão:** comparar D1 e tutorial com a versão anterior antes de mexer de novo.
- **Dia 15/01/2027:** rever esta estratégia com um mês de números.
