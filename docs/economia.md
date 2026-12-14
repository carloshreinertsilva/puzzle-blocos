# Economia do CapiBlocks (estrelas e preços)

Valores combinados com o dono em 02/11/2026, para a versão 1.3.0.

## Quanto se ganha por dia (estimativa)

| Perfil | Sem vídeo | Com vídeos |
|---|---|---|
| Casual (~10 min: 5 fases, 2 missões) | ~14★ | ~30★ |
| Regular (~25 min: 10 fases, missões, baú, desafio) | ~36★ | ~60★ |
| Ativo (~1 h: 20 fases, Blitz, Torre, obras) | ~77★ | ~105★ |

- Vencer uma fase dá 1 a 3★, a obra 1 a 3★ e o desafio diário 3★ (6★
  com o Passe premium da temporada; as 3 extras não contam pontos do passe
  nem enchem o Cofrinho).
- Blitz e Torre dão até 6★ por dia cada.
- Compartilhar o convite dá 5★, uma vez por dia (`Convites.estrelasPorConvite`).
- As missões dão 1 ou 2★ cada, e o baú diário 5★ mais 1 item.
- Com vídeo: "dobrar" as estrelas da fase (**até 10 por dia**,
  `dobrar_por_dia` em `docs/ajustes-remotos.md`) e o baú bônus (+5★,
  1 por dia).

## Onde se gastam

| O quê | Preço | Total |
|---|---|---|
| Vila (12 construções) | 18 a 72★ | 438★ |
| Enfeites da árvore de Natal (12, até 2 por dia) | 10 a 60★ | 360★ |
| Guarda-roupa, comuns (9) | 40★ | 360★ |
| Guarda-roupa, raros (8) | 150★ **ou 5 vídeos** (até 5 vídeos de guarda-roupa por dia) | 1.200★ |
| Épicos (5) | só como prêmio de coleção | |
| Lendários | só pagos: Passe ou Mercado | |
| Ferramentas | 4 a 8★ por uso | |

Completar a vila e o guarda-roupa com estrelas custa uns **2.000★**: cerca
de 5 semanas para um jogador regular com vídeos. O pacote de 1.000★ compra
metade disso.

## Casa do Capi (Natal)

Aberta de 1/12 a 6/1, a partir da fase 5 (`lib/core/casa.dart`).

- **Enfeites:** 12, sempre na mesma ordem: 10, 12, 15, 18, 22, 26, 30, 34,
  38, 45, 50 e 60★ (360★), no máximo 2 por dia. São ~10 dias de um jogador
  regular.
- **Estrela de Natal:** não se compra. Uma partida terminada por dia, 7
  dias seguidos. Cada dia dá um prêmio, uma vez só: 3★, 1 giro, 5★, 1 troca,
  5★, 1 martelo e, no 7º, a estrela. Faltou um dia, um vídeo salva a
  sequência, uma única vez; faltou de novo, ela recomeça (os enfeites
  ficam). O último dia para começar é 31/12.
- **Árvore completa:** o Chapéu de Árvore de Natal (lendário, só aqui) e 5★
  por dia até 6/1.
- **Casinha da vila:** vira presente para quem não tem; quem construiu
  recebe as 42★ de volta (sem pontos no Passe). A vila passa a custar 396★
  para quem entra na casa no Natal.

## Mercado do Capi

Muda todo dia à meia-noite, na mesma ordem para todos (sem sorteio,
`lib/core/mercado.dart`):
- 1 lendário por R$ 9,90 (6 em rotação);
- 1 comum e 1 raro por estrelas, com 20% de desconto.

## Dinheiro (Google Play)

Os preços valem o que estiver na Play Console; a tabela completa está em
`docs/loja.md`.

## Passe do Capi

Cada estrela ganha jogando é 1 ponto; um nível a cada 20 pontos
(`passe_pontos_nivel`), 600 pontos para os 30 níveis. A trilha premium de
novembro soma 141★, 24 usos de ferramentas e 3 itens; quem tem o premium
ganha também +1 dica grátis por partida e estrelas em dobro no Desafio
diário. Detalhes em `docs/passe.md`.
