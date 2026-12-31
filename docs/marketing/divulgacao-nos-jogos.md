# Divulgação dos outros jogos dentro de cada jogo (13/12/2026)

Pedido do Carlos em 13/12/2026, nas palavras dele: "a propaganda dentro do
app eu acho muito bom também. Já conhece nossos outros jogos? E mostrar na
tela ou deixar um botão pra ir pra loja ou pro Instagram".

Vale para CapiBlocks, CapiFind!, CapiWisp! e CapiHard, com o mesmo texto e a
mesma regra. Cada jogo é feito na sua própria sessão de desenvolvimento.

## 1. Botão fixo "Mais jogos"

No menu ou em Configurações, discreto, sem disputar com o botão Jogar.
Abre uma folha:

- **Título:** "Já conhece nossos outros jogos?"
- **Um cartão por jogo**, com ícone, nome, uma frase e o botão "Baixar".
  Não mostra o jogo em que a pessoa está.
- **Embaixo:** "Siga o Capi", com os botões Instagram e TikTok.

## 2. Cartão de convite

O mesmo convite, com **um jogo só**, em rodízio.

- **Onde:** na tela de resultado, depois de uma vitória. Nunca durante a
  partida.
- **Para quem:** só a partir do segundo dia de uso e de 5 fases (ou
  partidas) jogadas. Quem acabou de chegar precisa primeiro gostar deste jogo.
- **Quantas vezes:** no máximo 1 por dia. Depois de "Agora não", volta só em 7
  dias. Quem tocou em um jogo não vê mais o convite dele.
- **Nunca junto** com anúncio, pedido de avaliação, novidades ou presente.
- **Quem pagou para tirar anúncios** não vê o cartão, só o botão fixo.
- **Dois botões:** "Conhecer" e "Agora não".

## Textos (pt / en / es)

| | Português | English | Español |
|---|---|---|---|
| Título | Já conhece nossos outros jogos? | Have you met our other games? | ¿Ya conoces nuestros otros juegos? |
| CapiBlocks | Encaixe blocos, faça combos e desafie os amigos | Fit blocks, make combos and challenge your friends | Encaja bloques, haz combos y desafía a tus amigos |
| CapiFind! | Ache as capivaras usando só a lógica | Find the capybaras using only logic | Encuentra las capibaras usando solo la lógica |
| CapiWisp! | Uma lagoa nova por dia, igual para todo mundo | A new lagoon every day, the same for everyone | Una laguna nueva cada día, igual para todos |
| CapiHard | 200 fases de desviar. Até qual você chega? | 200 dodging levels. How far can you get? | 200 niveles de esquivar. ¿Hasta cuál llegas? |
| Redes | Siga o Capi | Follow Capi | Sigue a Capi |

## Links

- **Play Store:** `https://play.google.com/store/apps/details?id=<pacote>&referrer=utm_source%3D<jogo de origem>%26utm_medium%3Dapp%26utm_campaign%3Dmais_jogos`
- **Pacotes:** `com.capiblocks.app`, `com.capifind.app`,
  `br.dev.chstech.wisp`, `com.capihard.app`.
- **Instagram:** `https://www.instagram.com/playcapigames/`
- **TikTok:** `https://www.tiktok.com/@playcapigames`
- **Só aparece jogo que já está na loja.** Em 13/12 o CapiHard ainda não
  está na Play Store (a página dá 404). Deixe a entrada pronta e desligada.
- **No iPhone:** nada de link ou menção à Play Store, porque a Apple recusa.
  Enquanto nenhum outro jogo estiver na App Store, aparecem só os botões das
  redes, sem o cartão de convite.

## Medição

Onde o jogo já tem estatísticas, respeitando a escolha do jogador:
`mais_jogos_visto`, `mais_jogos_toque` e `mais_jogos_nao`, com `jogo`
(destino, ou `instagram`/`tiktok`) e `onde` (`menu` ou `resultado`).

## Pronto quando

- O botão e o cartão seguem as regras acima, com teste da regra de frequência.
- Os rótulos de acessibilidade existem e os três idiomas estão certos.
- Novidade registrada onde o jogo tem essa lista.
- PR com CI verde. O envio para as lojas segue as regras de cada jogo, e a
  produção só sai com o OK do Carlos.

Os ícones prontos (192 px, webp) estão em `web/jogos/` do CapiBlocks (PR
#150).
