# Apple: rejeição 3.1.1, "Restore Purchases" (08/12/2026)

A Apple revisou a **1.18.1 (32)** num **iPad Air 11" (M3)**. Desta vez achou
as compras (a 2.1(b) passou), mas recusou pela **3.1.1 Business – Payments –
In-App Purchase**: segundo ela, o app vende compras restauráveis (as não
consumíveis) sem um recurso "Restore Purchases". Restaurar sozinho ao abrir o
app não resolve.

## Por que o revisor não viu o botão

O botão **Restore purchases** já existia no topo da Loja, mas:

- era um texto pequeno e apagado (cinza, sem borda), fácil de confundir com
  uma legenda;
- no iPhone ele só lia as compras que o aparelho já conhecia
  (`Transaction.currentEntitlements`). Não falava com a App Store, então não
  pedia o login do Apple ID, que é o que o revisor espera ver ao tocar em
  "Restore";
- o aviso do resultado ("Done! Your purchases have been checked.") saía numa
  barra no rodapé, **escondida atrás da janela da Loja**. Para o revisor, o
  toque não fazia nada.

## O que mudou na 1.20.1

- **Restaurar compras** virou um botão de verdade (contorno amarelo, ícone),
  logo abaixo do título da Loja.
- Também está em **Configurações** (engrenagem do menu), com a legenda
  "Get back what you've already bought".
- No iPhone, tocar chama **`AppStore.sync()`**: o sistema pode pedir o login
  do Apple ID e traz da Apple as compras desta conta. Depois o app entrega o
  que voltou (Remover anúncios, Pacote Inicial, Oferta de boas-vindas e os
  lendários).
- O resultado aparece numa janela **por cima** da Loja: "Done! 1 purchase
  restored.", "No purchases to restore on this account…" ou "Couldn't check
  your purchases right now…".
- Nada é restaurado sozinho ao abrir o app no iPhone (já era assim).

Conferido por `test/loja_sem_resposta_test.dart` (a App Store é consultada,
o que voltou é entregue e contado, e o login cancelado vira aviso) e pelo
teste de navegador `restaurar compras` em `e2e/tests/loja.spec.ts`.

## Roteiro do reenvio

1. Mesclar o PR e mandar a **1.20.1** ao TestFlight (workflow
   `iOS: TestFlight` na `main`). O número do build é o da execução do
   workflow.
2. No App Store Connect, na versão em revisão, trocar o número da versão para
   **1.20.1** e, em "Build", escolher o novo.
3. **Informações da revisão de apps → Notas**: acrescentar no começo o
   parágrafo "Restore purchases" abaixo (o resto das notas continua valendo).
4. **Revisão de apps → envio → Mensagens**: responder com o texto abaixo,
   (build 35, execução do workflow em 08/12/2026).
5. Clicar em **"Atualizar revisão"** e depois em **"Reenviar para Revisão do
   app"**.

## Reenvio (feito em 08/12/2026)

- Versão trocada para **1.20.1**, build **35**.
- **Anexo** das Notas trocado por `capiblocks-iap-steps-1.20.1-35.png`
  (as 11 capturas de `passo-a-passo/` numa imagem só, já com o botão
  Restaurar na 05).
- **Notas**: a referência ao build virou "build 1.20.1 (35)" e entrou no
  começo uma versão curta do parágrafo abaixo. Para caber nos 4.000
  caracteres, saíram a tabela dos lendários de dezembro e a frase final da
  nota D ("After buying it, setting the date back…"). Ficaram 3.976.
- **Resposta à Apple** enviada com o texto abaixo, com as imagens 05 e a
  montagem anexadas.
- "Atualizar revisão" → "Reenviar para Revisão do app": o app e as 15
  compras ficaram em **Aguardando revisão**.

## Parágrafo para as Notas

> **Restore purchases:** Capi's Shop (storefront icon in the top bar of the
> main menu) has a **"Restore purchases"** button right under its title, and
> Settings (gear icon) has a **"Restore purchases"** row. Tapping either asks
> the App Store for this Apple ID's purchases (StoreKit `AppStore.sync()`,
> which may ask to sign in), delivers the non-consumable items that come back
> and shows how many were restored.

## Resposta à Apple

> Hello App Review team,
>
> Thank you for the review. We have submitted **build 1.20.1 (35)**, which
> provides a distinct **"Restore purchases"** button that starts the restore
> process only when the user taps it:
>
> 1. On the main menu, tap the **storefront icon** in the top bar (to the
>    left of the gear) to open **"Capi's Shop"**. The **"Restore purchases"**
>    button is right under the title, above every item for sale.
> 2. It is also in **Settings**: tap the **gear icon** on the main menu and
>    then **"Restore purchases"**.
>
> Tapping it calls StoreKit's `AppStore.sync()` (the system may ask to sign
> in with the Apple ID), restores the non-consumable purchases of that Apple
> ID (Remove ads, Starter Pack, Welcome offer and the legendary outfits) and
> shows a message saying how many purchases were restored. Purchases are not
> restored automatically at launch. In the previous build the button was
> less visible and its confirmation message was hidden behind the Shop
> window; both are fixed.
>
> The steps to find each In-App Purchase in the Review Notes are unchanged.
>
> Best regards,
> Carlos Reinert – CHS TECH

Tradução, só para conferência: mandamos o build 1.20.1, com um botão
"Restaurar compras" próprio, que só restaura quando o jogador toca. Ele está
logo abaixo do título da Loja e também nas Configurações. O toque chama o
`AppStore.sync()` (pode pedir o login do Apple ID), devolve as compras não
consumíveis daquela conta e mostra quantas voltaram. Nada é restaurado
sozinho ao abrir. No build anterior o botão era discreto e o aviso ficava
escondido atrás da Loja; as duas coisas foram corrigidas.

## Revisão completa das compras (08/12/2026)

Todos os caminhos de compra foram relidos (Loja, Passe, Guarda-roupa,
Ofertas do dia, Vila, Restaurar, e o serviço `LojaPlay` com o StoreKit 2 do
plugin `in_app_purchase_storekit` 0.4.16). Corrigido junto, na 1.20.1:

- **Aviso escondido também nas compras da Loja.** O "Pronto! … é seu." saía
  na mesma barra escondida atrás da Loja. Agora aparece num aviso flutuante
  por cima de tudo (`lib/ui/aviso_flutuante.dart`). Passe, Ofertas do dia e
  Guarda-roupa já mostravam o aviso dentro da própria tela.
- **Vila calada em caso de falha.** "Ou complete agora: … ★" não dizia nada
  se a App Store não respondesse ou a compra falhasse; agora o Capi avisa.
- **Botão girando para sempre.** No iPhone, se a App Store fechasse a janela
  de pagamento sem mandar a resposta, o botão ficava em "Abrindo…" e
  travava as outras compras da Loja. Agora, 20 s depois, a compra termina
  como erro (`LojaPlay.esperaAppStore`). Se a resposta chegar depois, a
  entrega acontece mesmo assim.

Conferido e sem problema:

- Toda transação do iPhone é finalizada (comprada, cancelada, com erro).
  As que ficaram sem finalizar (o app fechou no meio) voltam na abertura
  seguinte pelo `Transaction.updates` e são entregues uma vez só.
- Compra "Ask to Buy" (pendente) avisa e entrega quando aprovada.
- Nada no iPhone restaura sozinho ao abrir; só o botão.
- Nenhuma compra é sorteio, nem as feitas com estrelas. Nenhum texto fala
  em Pix, site ou outra forma de pagar.
- As não consumíveis (Remover anúncios, Pacote Inicial, Oferta de
  boas-vindas, 6 lendários) voltam com Restaurar; na mesma instalação, as
  estrelas que vêm com elas não são pagas duas vezes.

## Outros pontos revistos (sem mudança)

- **Passe premium** é consumível que vale a temporada (o mês). É o modelo de
  passes de temporada de outros jogos, mas a Apple pode entendê-lo como
  "assinatura não renovável" (3.1.2). Ele não volta com Restaurar (o
  consumível some ao reinstalar). Até agora ela não citou isso.
- **Preço antes de a App Store responder**: os botões mostram o preço de
  referência em reais (`precoBase`) até a App Store mandar os preços. No
  aparelho do revisor ela costuma responder antes de a Loja abrir.
- **Nomes e descrições das 15 compras no App Store Connect** precisam bater
  com o que o app entrega (`lib/shop/produtos.dart`). Não dá para conferir
  pelo código.
- **ATT**: o `Info.plist` tem `NSUserTrackingUsageDescription`, e o pedido de
  rastreamento só aparece pela mensagem de IDFA do AdMob. A "Privacidade do
  app" no App Store Connect precisa bater com isso.
- Nenhum texto que o jogador vê no iPhone fala em Google Play ou Android (as
  menções ficam só no Android ou na versão Web).
