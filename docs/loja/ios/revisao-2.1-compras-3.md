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

Não foi reproduzido por nós: é preciso comprar num iPhone com iOS 27 (passo 2).

Conferido e descartado: o contrato de apps pagos está **Ativo** (5/11/2026 a
5/11/2027), assim como a conta bancária e os formulários fiscais.

## O que mudou

`in_app_purchase_storekit` de 0.4.16 para 0.4.17+1, com `^0.4.17` como mínimo
no `pubspec.yaml`. Só afeta o iPhone.

## Roteiro do reenvio

1. Mesclar o PR e mandar ao TestFlight (workflow `iOS: TestFlight`). O número
   do build é o da execução.
2. **Antes de reenviar**, comprar pelo TestFlight num iPhone com **iOS 27**
   (não cobra): um item de estrelas, o Remover anúncios e depois Restaurar.
3. No App Store Connect, trocar a versão para a do `pubspec.yaml` e escolher
   o build novo. Atualizar o número do build nas Notas.
4. Responder com o texto abaixo, "Atualizar revisão" e "Reenviar para Revisão
   do app".

## Resposta à Apple

Trocar `VERSION (BUILD)`. A frase sobre o teste só vale se o passo 2 foi
feito.

> Hello App Review team,
>
> Thank you for the review and the device details. We have submitted build
> **VERSION (BUILD)**, which changes how purchases are started on iOS 27.
>
> The previous build started purchases with StoreKit's
> `Product.purchase(options:)`, without indicating the screen where the
> payment sheet should appear, which can fail on iOS 27. The new build uses
> `Product.purchase(confirmIn:options:)`, the API Apple recommends for UIKit
> apps.
>
> We tested purchases and "Restore purchases" in the sandbox on an iPhone
> running iOS 27. The Paid Apps Agreement is active, and the steps to find
> each In-App Purchase in the Review Notes are unchanged.
>
> Best regards,
> Carlos Reinert – CHS TECH
