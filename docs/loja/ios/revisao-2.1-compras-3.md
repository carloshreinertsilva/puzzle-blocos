# Apple: terceira rejeição 2.1(b), erro ao comprar (16/12/2026)

A Apple revisou a **1.20.1 (35)** num **iPhone 17 Pro Max com iOS 27.2.1**. O
botão Restaurar (3.1.1) não foi mais citado. Ela recusou pela **2.1(b)
Performance – App Completeness**: "the app displayed an error message when we
tapped on purchase".

## Causa mais provável

O jogo usava o `in_app_purchase_storekit` **0.4.16**, que chama
`Product.purchase(options:)` sem dizer em que tela abrir a janela de
pagamento. No iOS 27 a App Store não acha a tela ("Could not find a UI
anchor") e a compra não anda. A **0.4.17** passou a usar
`purchase(confirmIn:options:)`:

- relato no Flutter, de um app recusado com quase a mesma frase num iPad com
  iPadOS 27 e aprovado depois desta troca:
  https://github.com/flutter/flutter/issues/194373
- correção: https://github.com/flutter/packages/pull/13410

O erro não foi reproduzido por nós na versão antiga; com a correção, as compras
funcionaram no iOS 27.2.1 (passo 2).

Conferido e descartado: o contrato de apps pagos está **Ativo** (5/11/2026 a
5/11/2027), assim como a conta bancária e os formulários fiscais.

## O que mudou

`in_app_purchase_storekit` de 0.4.16 para 0.4.17+1, com `^0.4.17` como mínimo
no `pubspec.yaml`. Só afeta o iPhone.

## O caminho até a Loja mudou desde a 1.20.1

A fase 1 agora começa logo depois do tutorial, e a Loja foi para a barra de
baixo do menu. Os passos que estavam nas Notas (Loja no alto, ao lado da
engrenagem) não servem mais: as Notas, a resposta e as capturas de
`passo-a-passo/` foram refeitas para a **1.24.0 (45)**. O caminho é conferido
por `e2e/tests/revisao_apple.spec.ts`.

## Roteiro do reenvio

1. ~~Mandar ao TestFlight.~~ 1.24.0 (44) em 16/12 e 1.24.0 (45) em 17/12, com
   as correções da revisão das 15 compras (PR 169). Xcode 27.
2. ~~Comprar pelo TestFlight.~~ O Carlos comprou com sucesso no build 44, num
   iPhone com iOS 27.2.1 (a mesma versão da recusa), e aprovou o teste do
   build 45 em 17/12.
3. No App Store Connect, trocar a versão para **1.24.0**, escolher o build
   **45**, trocar as Notas e o anexo
   (`capiblocks-iap-steps-1.24.0-45.png`, as 11 capturas numa imagem só).
4. Responder com o texto abaixo, "Atualizar revisão" e "Reenviar para Revisão
   do app", só com o OK do Carlos.

## Depois da aprovação

O cadastro das compras fica bloqueado enquanto elas estão no envio. Falta
corrigir a descrição do `pacote_inicial` (diz 300 estrelas; o jogo entrega 500,
a Cartola VIP e o kit) e incluir nomes e descrições em inglês e espanhol nas
15 compras (hoje só em português).

## Notas para o revisor (limite de 4.000 caracteres)

```text
No login needed. In-App Purchases in build 1.24.0 (45). Screenshots of every step are in the attachment (numbers in parentheses).

RESTORE PURCHASES: Capi's Shop has a "Restore purchases" button right under its title; Settings (gear icon on the main menu) has the same option. Tapping either calls StoreKit's AppStore.sync().

STEPS
1. The app opens on the tutorial. Tap "Skip" at the top right (01), then "Let's go!" (02).
2. Level 1 starts. Tap the Pause button, then "Menu".
3. On the main menu Capi gives a gift in a speech bubble. Tap "Let's go!" (03).
4. Tap "Shop" in the bottom bar, first button on the left (04). "Capi's Shop" opens.
5. In the Shop, from top to bottom (scroll down; each button shows its price):
- Restore purchases (05)
- Starter Pack (pacote_inicial) (05). See C.
- Capi's Piggy Bank (cofrinho_capi) (06). See A.
- Today's deals: the first item, tagged "Legendary", is bought with money (07). See B. The other two use in-game stars.
- Remove ads (remover_anuncios) (08)
- Capi Pass: tap it, then "Unlock premium" (passe_capi) (08, 09)
- Stars: 150 (estrelas_150), 400 (estrelas_400), 1,000 (estrelas_1000) and Tool kit (kit_ferramentas) (08)
All can be bought on the same install. Remove ads and the Starter Pack both remove the ads: after buying the Starter Pack, Remove ads shows as already yours.

PURCHASES THAT DEPEND ON TIME OR PROGRESS (same for every player)
A. Piggy Bank: new players start with 150 stars saved, so it can be bought at once: "Break: 150 stars for price". It refills with stars earned by playing and can be bought again from 150 on.
B. Legendary outfits: one per day, in a fixed rotation that changes at midnight: Hero Mask (lendario_mascara_heroi), Angel Wings (lendario_asinhas), Rainbow Fur (lendario_arco_iris), Galaxy Fur (lendario_galaxia), Diamond Necklace (lendario_colar_diamante), Jetpack (lendario_jetpack). To see the others, turn off Settings > General > Date & Time > Set Automatically, move the date forward one day, reopen the app (if a Daily gift opens, claim and close it) and open the Shop again (11).
C. Starter Pack: shown during the first 3 days after installing.
D. Welcome offer (oferta_boas_vindas): one-time offer for players who have not bought a one-time item (Remove ads, Starter Pack or a legendary outfit). It shows for 48 hours once the player reaches Level 8 and the Starter Pack's 3 days are over. To see it, play up to Level 8 (7 short levels, about 10 to 15 minutes), move the date forward 3 days and reopen the app; it is at the top of the Shop (10).
```

## Resposta à Apple

```text
Hello App Review team,

Thank you for the review and the device details. We have submitted build 1.24.0 (45), which changes how purchases are started on iOS 27.

The previous build started purchases with StoreKit's Product.purchase(options:), without indicating the screen where the payment sheet should appear, which can fail on iOS 27. The new build uses Product.purchase(confirmIn:options:) and is built with Xcode 27.

This build also fixes cases where buying the same item again, or an earlier unfinished purchase, could show an error.

We tested In-App Purchases through TestFlight on an iPhone running iOS 27.2.1 and they completed successfully.

The path to the Shop also changed since the last build. From a new install:
1. Tap "Skip" at the top right of the tutorial, then "Let's go!".
2. Level 1 starts: tap Pause, then "Menu".
3. Tap "Let's go!" in Capi's speech bubble.
4. Tap "Shop" in the bottom bar (first button on the left).

The Review Notes have the updated steps for each In-App Purchase, with screenshots. The Paid Apps Agreement is active.

Best regards,
Carlos Reinert - CHS TECH
```
