# Apple: segunda rejeição 2.1(b), compras não encontradas (29/11/2026)

A Apple revisou de novo a **1.15.2 (25)**, desta vez num **iPad Air 11" (M3)**,
e parou outra vez na **2.1(b) Information Needed**: não achou nenhuma das 15
compras. Ela pede o passo a passo até as compras.

## Por que o revisor não achou

- Na 1.15.2, quem instala cai direto no tutorial e depois nas fases 1 a 3,
  sem passar pelo menu.
- As 4 capturas do revisor (iPad, em inglês) mostram a **fase 3**: a pausa
  tem só **Continue** e **Restart**, sem **Menu**. Durante a introdução o
  botão Menu era escondido (`onExit: _onboarding ? null : _exit`). Então o
  passo "pausa → Menu" da nossa resposta anterior **não existia** para quem
  ainda não tinha passado da fase 3. O revisor ainda tentou a caixa de
  ferramentas (martelo etc.), que não tem compras.
- O app roda no iPad em modo de compatibilidade de iPhone (faixas pretas nas
  laterais). Isso não atrapalha a revisão.
- Desde a **1.18.0** o caminho é direto: o tutorial tem **"Skip"** no canto
  de cima, e ao terminar ou pular o jogador vai **para o menu**. A Loja fica
  na barra de cima desde o primeiro acesso, mesmo que a App Store ainda não
  tenha respondido (`LojaPlay.existe`).

## O que mudou na 1.18.1 para a revisão

Tudo conferido pela simulação `e2e/tests/revisao_apple.spec.ts` (instalação
nova, em inglês, no tamanho de iPhone e no de tablet, roda no CI):

- **Restore purchases** subiu para o topo da Loja (antes ficava no fim da
  lista, depois de rolar). Se a App Store não responder, o aviso diz isso.
- **Cofrinho**: todo jogador novo começa com ele já com 150 estrelas, então
  dá para quebrar desde a primeira vez que abre a Loja, sem jogar. Depois de
  quebrado, o botão fica cinza e o cartão diz quantas estrelas faltam, com o
  preço.
- O selo do Pacote Inicial dizia "Welcome offer: ends in 3 days", e Welcome
  offer é o nome de **outra** compra. Agora: "Limited-time offer: ends in …".
- O lendário do dia aparece com o **nome da compra** ("Rainbow Fur", não
  "Rainbow") e continua comprável mesmo se a App Store demorar (antes o botão
  sumia e aparecia "Loja sem resposta agora").
- O Passe vende a trilha premium mesmo se a App Store demorar (antes só havia
  o texto "a loja não respondeu"); o botão pergunta de novo à loja.
- Se a App Store devolver só **parte** dos produtos (um ainda não aprovado),
  a compra dos que faltam pergunta de novo à loja (antes desistia de vez).
- Comprado o Remover anúncios (sozinho ou no Pacote Inicial), a linha mostra
  "Remove ads: already yours" em vez de sumir.
- Nada se exclui: o Pacote Inicial continua à venda nos 3 primeiros dias
  depois do Remover anúncios, e a Oferta de boas-vindas só some para quem
  comprou um item único (não estrelas, Kit, Cofrinho ou Passe).
- Os cartões do menu ganharam a cor de cada um (as capturas do menu foram
  refeitas).
- A Oferta de boas-vindas também começa ao abrir a Loja (antes só começava
  no menu, e só se a App Store já tivesse respondido ali).
- O botão "Ver na Web" da Política de Privacidade não fazia nada no celular;
  agora abre o navegador.
- O lendário do dia não repete nem pula um dia na troca de horário de verão
  (EUA, março).

## Reenvio (feito em 30/11/2026)

Reenviado com a **1.18.1 (32)**; a versão e as 15 compras ficaram em
"Aguardando revisão". Diferenças do roteiro abaixo:

- O **Anexo** das Notas aceita um arquivo só: o vídeo antigo (caminho pela
  pausa) saiu e entrou uma imagem com as 11 capturas numeradas. As Notas
  levam os passos e as notas A a D (sem a frase "Changing the date is
  safe…"), dentro do limite de 4.000 caracteres.
- A **resposta** também tem limite de 4.000 caracteres: foi a introdução e
  os passos 1 a 5 inteiros, com as notas A a D resumidas (sem a tabela de
  dezembro) e a indicação de que o passo a passo completo está nas Notas.
  As 11 capturas foram anexadas à resposta, uma por arquivo.
- Depois de editar a versão é preciso clicar em **"Atualizar revisão"** na
  página da versão; só então o "Reenviar para Revisão do app" fica ativo.

## Roteiro do reenvio

1. Mandar a **1.18.1** ao TestFlight (workflow `iOS: TestFlight`); o número do
   build é o da execução do workflow. Escreva esse número no lugar de
   `32` na resposta abaixo.
2. **Distribuição → iOS App → versão**: trocar o número da versão para
   **1.18.1** e, em "Build", escolher o novo.
3. Conferir que as 15 compras estão em "Pronto para revisão" e marcadas para
   ir junto com a versão, e os **tipos**: consumíveis `estrelas_150`,
   `estrelas_400`, `estrelas_1000`, `kit_ferramentas`, `cofrinho_capi` e
   `passe_capi`; não consumíveis todas as outras (`remover_anuncios`,
   `pacote_inicial`, `oferta_boas_vindas` e os 6 `lendario_*`).
4. **Informações da revisão de apps → Notas**: colar a parte "Steps to find
   the In-App Purchases" da resposta abaixo, e **anexar as capturas** de
   `docs/loja/ios/passo-a-passo/` (Anexo).
5. **Revisão de apps → envio → Mensagens**: responder com o texto abaixo,
   anexando as mesmas capturas.
6. Clicar em **"Reenviar para Revisão do app"**.

## Resposta à Apple

> Hello App Review team,
>
> Thank you for the review and for the screenshots, which showed us the
> problem. In build 1.15.2 (25), new players stayed in the tutorial and Levels
> 1 to 3 before reaching the main menu, and during those levels the pause
> screen had no "Menu" button, so the steps in our previous reply could not
> be followed. We apologize. We have submitted **build 1.18.1 (32)**,
> where the tutorial can be skipped and leads straight to the main menu, and
> the Shop button is on the main menu from the first launch, on iPhone and
> iPad. There are no storefront, device or account restrictions on the
> In-App Purchases, and the Paid Apps Agreement is active. Screenshots of
> every step are attached (taken from our test build, so prices show in
> Brazilian reais; on the device they come from the App Store).
>
> **Steps to find the In-App Purchases (build 1.18.1 (32)):**
>
> 1. The app opens on the tutorial board. Tap **"Skip"** at the top right,
>    above the board (screenshot 01). A card with **"Let's go!"** appears:
>    tap it (02).
> 2. The main menu opens and Capi (the mascot) shows tips in a speech bubble
>    ("With the stars from levels you build my village!"). Tap **"Skip"**
>    inside the bubble (03).
> 3. In the top bar there are three buttons: your stars on the left, and on
>    the right the **Shop** (a storefront icon) and Settings (a gear). Tap
>    the **storefront icon**, to the left of the gear (04). **"Capi's Shop"**
>    opens.
> 4. In Capi's Shop, from top to bottom (scroll down to see all; each item
>    shows its App Store price on its button):
>    - **Restore purchases**, right under the title (05).
>    - **Starter Pack** (`pacote_inicial`), with the tag "Limited-time offer:
>      ends in 3 days". It is offered during the first 3 days after
>      installing (05).
>    - **Capi's Piggy Bank** (`cofrinho_capi`), always listed with its price
>      (06), ready to buy from the start. See note A.
>    - **Today's deals**: the first item, tagged **"Legendary"**, is one of
>      the six legendary outfits, bought with money (07). See note B. (The
>      two items below it are bought with in-game stars, not In-App
>      Purchases.)
>    - **Remove ads** (`remover_anuncios`) (08).
>    - **Capi Pass** ("This season's premium track: price. Tap to see."):
>      tap it to open the Capi Pass, then tap the yellow **"Unlock premium ·
>      price"** button (`passe_capi`) (08, 09).
>    - Under **"Stars"**: **150 stars** (`estrelas_150`), **400 stars**
>      (`estrelas_400`), **1,000 stars** (`estrelas_1000`) and **Tool kit**
>      (`kit_ferramentas`) (08).
> 5. All of them can be bought on the same install, in any order. Remove
>    ads and the Starter Pack both remove the ads: after buying the Starter
>    Pack, Remove ads shows "Remove ads: already yours"; after buying Remove
>    ads, the Starter Pack stays on sale during its 3 days.
>
> **Notes on the purchases that depend on time or progress (by design,
> the same for every player):**
>
> - **A. Capi's Piggy Bank** (`cofrinho_capi`): every new player starts
>   with **150 stars** already saved in it, so it can be bought right away,
>   without playing: tap **"Break: 150 ★ for price"** (06). After it is
>   broken it fills again with the stars earned by playing (one for each
>   star earned), and can be bought again from 150 stars on; meanwhile the
>   card says how many stars are missing.
> - **B. Legendary outfits** (Hero Mask `lendario_mascara_heroi`, Angel
>   Wings `lendario_asinhas`, Rainbow Fur `lendario_arco_iris`, Galaxy Fur
>   `lendario_galaxia`, Diamond Necklace `lendario_colar_diamante`, Jetpack
>   `lendario_jetpack`): one per day, in a fixed rotation that changes at
>   midnight, the same for every player. To see the others, turn off
>   Settings → General → Date & Time → "Set Automatically", move the date
>   forward one day and reopen the app (if a "Daily gift" window opens, tap
>   "Claim…" and then "Close"), then open the Shop again. In December 2026:
>   Dec 1 Hero Mask, Dec 2 Angel Wings, Dec 3 Rainbow Fur, Dec 4 Galaxy Fur,
>   Dec 5 Diamond Necklace, Dec 6 Jetpack, Dec 7 Hero Mask again, and so on.
>   Changing the date is safe: nothing in the app blocks it.
> - **C. Starter Pack** (`pacote_inicial`): shown during the first 3 days
>   after installing, as said above. Setting the date back within those 3
>   days shows it again.
> - **D. Welcome offer** (`oferta_boas_vindas`): a one-time offer for players
>   who have not bought a one-time item yet (buying stars, the Tool kit, the
>   Piggy Bank or the Capi Pass does not remove it; buying Remove ads, the
>   Starter Pack or a legendary outfit does). It shows once the player
>   reaches **Level 8** and the Starter Pack's 3 days are over, and lasts 48
>   hours. To see it: tap "Play" on the main menu and play up to Level 8
>   (7 short levels, about 10 to 15 minutes), then move the device date
>   forward 3 days and reopen the app. Capi announces "A welcome gift!" ("See
>   offer"), and the Shop shows **Welcome offer** at the top, tagged
>   "Limited-time offer: ends in 2 days" (10). After buying it, setting the
>   date back to automatic shows the Starter Pack again.
>
> Thank you, and please let us know if anything else is needed.
>
> Best regards,
> Carlos Reinert – CHS TECH

Tradução, só para conferência: no build 25 o jogador novo ficava no tutorial
e nas fases 1 a 3 antes do menu, e a pausa dessas fases não tinha Menu;
pedimos desculpas. No build 1.18.1 o tutorial tem "Skip" e leva direto ao
menu, com a Loja na barra de cima desde a primeira vez. O passo a passo:
"Skip" no tutorial, "Let's go!", "Skip" no balão do Capi e o ícone de vitrine
à esquerda da engrenagem (sem "!" nem brilho para quem acabou de instalar).
Na Loja, de cima para baixo: Restaurar compras, Pacote Inicial, Cofrinho,
Ofertas do dia (o lendário), Remover anúncios, Passe (abre o Passe, onde
fica o botão do premium), os pacotes de estrelas e o Kit. Tudo pode ser
comprado na mesma instalação, em qualquer ordem (o Pacote Inicial continua à
venda nos 3 dias mesmo depois do Remover anúncios). Cofrinho: o
jogador novo já começa com 150 estrelas nele, então dá para comprar na hora. Lendários: um por dia, ordem fixa, com a tabela de
dezembro. Pacote Inicial: 3 primeiros dias. Oferta de boas-vindas: fase 8,
data 3 dias à frente, sem ter comprado antes um item único (estrelas, Kit,
Cofrinho e Passe não contam).

## Capturas (em inglês, tamanho de iPhone)

Os preços nas capturas são os de referência em reais da versão de teste; no
iPhone do revisor aparecem os da App Store, na moeda dele. Geradas pela simulação (`CAPTURAS=1 npx playwright test revisao_apple
--project=iphone-pro-max`, com o build de teste) em
`docs/loja/ios/passo-a-passo/`:

| Arquivo | Passo |
|---|---|
| `01-tutorial-skip.png` | Tutorial, "Skip" em cima, à direita |
| `02-tutorial-lets-go.png` | Cartão "Let's go!" |
| `03-guia-skip.png` | Menu com o balão do Capi, "Skip" |
| `04-menu-shop.png` | Menu: ícone da Loja à esquerda da engrenagem |
| `05-loja-topo.png` | Capi's Shop: Restore purchases e Starter Pack |
| `06-loja-pacote-inicial-cofrinho.png` | Starter Pack e Capi's Piggy Bank, já com 150 estrelas e o botão ativo |
| `07-loja-ofertas-do-dia.png` | Today's deals: o lendário do dia |
| `08-loja-estrelas-kit.png` | Remove ads, Capi Pass, 150 / 400 / 1,000 stars e Tool kit |
| `09-passe-premium.png` | Capi Pass, botão do premium |
| `10-oferta-boas-vindas.png` | Welcome offer na Loja (fase 8, +3 dias) |
| `11-lendario-outro-dia.png` | Outro lendário no dia seguinte |

## Tempos medidos (para o revisor)

Medição com `e2e/tests/revisao_apple_medir.spec.ts` (`MEDIR=1`), o robô
guloso dos testes jogando de verdade da fase 1 até abrir a fase 8, numa
instalação nova (tutorial e guia pulados):

| Fase vencida | Jogadas acumuladas | Estrelas da fase | No Cofrinho |
|---|---|---|---|
| 1 | 21 | 2 | 2 |
| 2 | 38 | 2 | 4 |
| 3 | 67 | 3 | 7 |
| 4 | 83 | 2 | 9 |
| 5 | 109 | 2 | 11 |
| 6 | 117 | 2 | 13 |
| 7 | 134 | 2 | 15 |

- **Até a fase 8**: 7 fases, 134 jogadas, nenhuma derrota. Uma pessoa leva
  uns 3 a 4 segundos por jogada, mais as telas de fim de fase: **10 a 15
  minutos**.
- **Cofrinho**: não depende mais de jogar. O jogador novo começa com 150
  estrelas nele (`Cofrinho.presenteInicial`), então pode quebrá-lo na hora.
  (A coluna "No Cofrinho" acima é de antes dessa mudança, sem o presente.)

## Pontos que dependem de você (coordenador)

- **Feito (decisão do Carlos):** a Oferta de boas-vindas vale para quem
  nunca comprou um item único (quem só comprou estrelas, Kit, Cofrinho ou
  Passe continua podendo); o Pacote Inicial continua à venda nos 3 primeiros
  dias mesmo para quem comprou o Remover anúncios.
- **Feito (decisão do Carlos):** todo jogador novo começa com o Cofrinho
  já com 150 estrelas (`Cofrinho.presenteInicial`, `lib/core/ofertas.dart`).
  Quem já jogava fica como está.
- **Passe premium** é consumível que vale 30 dias. A Apple pode entender
  acesso por tempo como "assinatura não renovável" (3.1.2). Não mudou nada;
  só fique atento se ela citar 3.1.2.
- **ATT**: o `Info.plist` tem `NSUserTrackingUsageDescription` (em
  português), mas o app não chama o pedido de rastreamento; ele só aparece se
  a mensagem de IDFA estiver ligada no AdMob (Privacidade e mensagens). Se a
  "Privacidade do app" no App Store Connect declarar rastreamento, a mensagem
  de IDFA precisa estar ligada (ou a declaração precisa dizer que não há
  rastreamento).
