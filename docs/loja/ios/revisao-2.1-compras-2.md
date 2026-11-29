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

## Reenvio (feito por você no App Store Connect)

1. **Distribuição → iOS App → versão**: trocar o número de **1.15.2** para
   **1.18.0** e, em "Build", remover o 25 e escolher o **31** (1.18.0, já no
   TestFlight).
2. Conferir que as 15 compras continuam como "Pronto para revisão" e marcadas
   para ir junto com a versão.
3. **Informações da revisão de apps → Notas**: colar a parte "Steps to find
   the In-App Purchases" da resposta abaixo. Assim o passo a passo vai junto
   em todo envio, não só nesta conversa.
4. **Revisão de apps → envio de 21/11 → Mensagens**: responder com o texto
   abaixo.
5. Clicar em **"Reenviar para Revisão do app"**.

## Resposta à Apple

> Hello App Review team,
>
> Thank you for the review and for the screenshots, which showed us the
> problem. In build 1.15.2 (25), new players stayed in the tutorial and Levels
> 1 to 3 before reaching the main menu, and during those levels the pause
> screen had no "Menu" button, so the steps in our previous reply could not
> be followed. We apologize. We have submitted **build 1.18.0 (31)**,
> where the tutorial can be skipped and leads straight to the main menu. The
> Shop button is always on the main menu, on iPhone and iPad. There are no
> storefront, device or account restrictions on the In-App Purchases, and the
> Paid Apps Agreement is active.
>
> **Steps to find the In-App Purchases (build 1.18.0 (31)):**
>
> 1. The app opens on the tutorial board. Tap **"Skip"** at the top right of
>    the board (or finish the short tutorial). The main menu opens.
> 2. On the main menu, Capi (the mascot) shows three quick tips in a speech
>    bubble. Tap **"Skip"** inside the bubble (or "Continue" three times).
> 3. Tap the **Shop** button (storefront icon) in the top bar, to the left of
>    the gear (Settings) button. **"Capi's Shop"** opens and lists:
>    - **Pacote Inicial** (Starter Pack), shown during the first 3 days after
>      installing;
>    - **Remover anúncios** (Remove ads);
>    - **Passe do Capi premium** (Capi Pass premium), which opens the Capi
>      Pass, where it is bought;
>    - **150 / 400 / 1.000 estrelas** (star packs);
>    - **Kit de ferramentas** (Tool kit);
>    - **Cofrinho do Capi** (Capi's Piggy Bank): always listed. It fills with
>      the stars earned while playing and can be bought once it holds 150
>      stars.
> 4. **Legendary outfits** (Máscara de Herói, Asinhas de Anjo, Pelagem
>    Arco-Íris, Pelagem Galáxia, Mochila a Jato, Colar de Diamante) are sold
>    **one per day, by design**: the same item for every player, in a fixed
>    rotation. Today's item is under **"Today's deals"** in the Shop. To see
>    the other five, turn off Settings → General → Date & Time → "Set
>    Automatically", move the date forward one day at a time and reopen the
>    Shop.
> 5. **Oferta de boas-vindas** (Welcome Offer) is a one-time offer for players
>    who never bought anything. It appears in the Shop and on the main menu
>    after the player reaches **Level 8** and the Starter Pack's 3 days are
>    over, and lasts 48 hours. To see it: play up to Level 8 (tap "Play" on
>    the main menu), then move the device date forward 3 days.
>
> Thank you, and please let us know if anything else is needed.
>
> Best regards,
> Carlos Reinert – CHS TECH

Tradução, só para conferência: o build 25 começava no tutorial e nas
primeiras fases, e o menu com a Loja só abria pela pausa. No build 1.18.0
(31) o tutorial tem "Skip" e leva direto ao menu; a Loja fica sempre na barra
de cima, no iPhone e no iPad. Não há restrição de país, aparelho ou conta, e
o contrato de apps pagos está ativo. Pedimos desculpas: na pausa das fases 1 a 3 não havia o botão Menu, então o caminho da resposta anterior não funcionava. O passo a passo é: pular o tutorial,
pular as três dicas do Capi e tocar em Loja (à esquerda da engrenagem). Lá
estão o Pacote Inicial, Remover anúncios, o Passe premium, os pacotes de
estrelas, o Kit e o Cofrinho. Os lendários são um por dia, em ordem fixa, e
para ver os outros basta adiantar a data. A oferta de boas-vindas aparece na
fase 8, depois dos 3 dias do Pacote Inicial, e dura 48 horas.
