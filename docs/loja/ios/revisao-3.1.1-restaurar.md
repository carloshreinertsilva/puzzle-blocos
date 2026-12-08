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
   trocando `NN` pelo número do build.
5. Clicar em **"Atualizar revisão"** e depois em **"Reenviar para Revisão do
   app"**.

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
> Thank you for the review. We have submitted **build 1.20.1 (NN)**, which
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

## Outros pontos revistos (sem mudança)

- **Passe premium** é consumível que vale 30 dias. A Apple pode entendê-lo
  como "assinatura não renovável" (3.1.2), que também exigiria restauração
  entre aparelhos. Até agora ela não citou isso.
- **ATT**: o `Info.plist` tem `NSUserTrackingUsageDescription`, e o pedido de
  rastreamento só aparece pela mensagem de IDFA do AdMob. A "Privacidade do
  app" no App Store Connect precisa bater com isso.
- Nenhum texto que o jogador vê no iPhone fala em Google Play ou Android (as
  menções ficam só no Android ou na versão Web).
