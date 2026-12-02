"""CapiBlocks numbers from Google Analytics (Firebase), straight in the terminal.

    python tool/estatisticas.py            # last 7 days
    python tool/estatisticas.py 28         # last 28 days
    python tool/estatisticas.py 2026-11-25 2026-11-26
    python tool/estatisticas.py 7 --eventos   # also every event
    python tool/estatisticas.py --com-robos   # keep Google's test devices

Also shows where players stop in levels 1 to 15 ("Saída por fase"), from
version 1.19.0 on (the level only reaches Analytics as text from there).

Google's test devices (the Play pre-launch robots: emulators and a
OnePlus 8 Pro that installs every new build) are left out of every number,
and the first-minute funnel only counts the versions that log `abertura`
(1.17.1 on), so it compares like with like.

Reads with the service account capiblocks-estatisticas (Leitor role on the
Analytics property only; it changes nothing). The key stays outside git, in
tool/.ga-estatisticas.json (or the path in GA_CHAVE). See
docs/estatisticas.md. Needs the google-auth and requests packages.
"""
import os
import sys
from datetime import date, timedelta

import requests
from google.auth.transport.requests import Request
from google.oauth2 import service_account

PROPRIEDADE = "561834092"
API = f"https://analyticsdata.googleapis.com/v1beta/properties/{PROPRIEDADE}"
CHAVE = os.environ.get(
    "GA_CHAVE", os.path.join(os.path.dirname(__file__), ".ga-estatisticas.json")
)

# The first minute of a new player, in order (see docs/estatisticas.md).
# The share is shown only for the tutorial's own steps.
NO_TUTORIAL = {"primeira_peca", "tutorial_passo", "tutorial_fim", "tutorial_pulado"}

FUNIL = [
    ("first_open", "abriu o app pela 1ª vez"),
    ("abertura", "o jogo apareceu na tela"),
    ("tutorial_begin", "começou o tutorial"),
    ("primeira_peca", "pôs a primeira peça"),
    ("tutorial_passo", "acertou um passo do tutorial"),
    ("tutorial_fim", "terminou o tutorial"),
    ("tutorial_pulado", "pulou o tutorial"),
    ("tutorial_complete", "chegou ao menu (depois do tutorial)"),
    ("guia_menu_passo", "viu um passo do guia do menu"),
    ("presente_inicial", "ganhou o presente do guia"),
    ("guia_menu_pulado", "pulou o guia do menu"),
    ("guia_menu_fim", "terminou o guia do menu"),
    ("level_end", "terminou uma fase"),
]


# Devices that are Google's robots, not players (see the docstring).
ROBOS_PREFIXO = "sdk_gphone"
ROBOS_MODELOS = ["OnePlus8Pro"]
_com_robos = False


def _filtro(*filtros):
    """The report's dimensionFilter: the given ones, without the robots."""
    lista = [f for f in filtros if f]
    if not _com_robos:
        lista.append({"notExpression": {"orGroup": {"expressions": [
            {"filter": {"fieldName": "deviceModel", "stringFilter": {
                "matchType": "BEGINS_WITH", "value": ROBOS_PREFIXO}}},
            {"filter": {"fieldName": "deviceModel",
                        "inListFilter": {"values": ROBOS_MODELOS}}},
        ]}}})
    if not lista:
        return None
    if len(lista) == 1:
        return lista[0]
    return {"andGroup": {"expressions": lista}}


def _token():
    cred = service_account.Credentials.from_service_account_file(
        CHAVE, scopes=["https://www.googleapis.com/auth/analytics.readonly"]
    )
    cred.refresh(Request())
    return cred.token


def _relatorio(token, corpo):
    filtro = _filtro(corpo.pop("dimensionFilter", None))
    if filtro:
        corpo["dimensionFilter"] = filtro
    r = requests.post(
        f"{API}:runReport",
        headers={"Authorization": f"Bearer {token}"},
        json=corpo,
        timeout=60,
    )
    if r.status_code != 200:
        sys.exit(f"Analytics respondeu {r.status_code}: {r.text[:500]}")
    dados = r.json()
    linhas = []
    for linha in dados.get("rows", []):
        dims = [d["value"] for d in linha.get("dimensionValues", [])]
        mets = [m["value"] for m in linha.get("metricValues", [])]
        linhas.append((dims, mets))
    return linhas


def _tabela(titulo, cabecalho, linhas):
    print(f"\n== {titulo} ==")
    if not linhas:
        print("(sem dados)")
        return
    larg = [
        max(len(str(x)) for x in col) for col in zip(cabecalho, *linhas)
    ]
    for i, linha in enumerate([cabecalho, *linhas]):
        print("  ".join(str(x).ljust(w) for x, w in zip(linha, larg)))
        if i == 0:
            print("  ".join("-" * w for w in larg))


def _min(segundos):
    s = int(float(segundos))
    return f"{s // 60} min {s % 60:02d} s"


def _periodo(args):
    datas = [a for a in args if "-" in a and not a.startswith("--")]
    if len(datas) == 2:
        return datas[0], datas[1]
    numeros = [a for a in args if a.isdigit()]
    dias = int(numeros[0]) if numeros else 7
    hoje = date.today()
    return (hoje - timedelta(days=dias - 1)).isoformat(), hoje.isoformat()


def main(args):
    # Accents on the Windows terminal too.
    sys.stdout.reconfigure(encoding="utf-8")
    global _com_robos
    _com_robos = "--com-robos" in args
    inicio, fim = _periodo(args)
    periodo = [{"startDate": inicio, "endDate": fim}]
    token = _token()
    print(f"CapiBlocks: {inicio} a {fim} (Android e iOS juntos"
          + (", com os robôs do Google)" if _com_robos else ", sem os robôs do Google)"))

    [(_, m)] = _relatorio(token, {
        "dateRanges": periodo,
        "metrics": [
            {"name": "activeUsers"}, {"name": "newUsers"},
            {"name": "sessions"}, {"name": "userEngagementDuration"},
        ],
    }) or [([], ["0", "0", "0", "0"])]
    ativos = int(m[0]) or 1
    _tabela("Resumo", ["ativos", "novos", "sessões", "engajamento/ativo"], [
        [m[0], m[1], m[2], _min(float(m[3]) / ativos)],
    ])

    # Only the versions that log `abertura` (older ones would show players
    # who opened the app and "never saw the game").
    versoes = [d[0] for d, mm in _relatorio(token, {
        "dateRanges": periodo,
        "dimensions": [{"name": "appVersion"}],
        "metrics": [{"name": "eventCount"}],
        "dimensionFilter": {"filter": {
            "fieldName": "eventName", "stringFilter": {"value": "abertura"},
        }},
    }) if int(mm[0]) > 0]
    filtro_funil = {"filter": {
        "fieldName": "eventName",
        "inListFilter": {"values": [e for e, _ in FUNIL]},
    }}
    if versoes:
        filtro_funil = {"andGroup": {"expressions": [filtro_funil, {"filter": {
            "fieldName": "appVersion", "inListFilter": {"values": versoes},
        }}]}}
    linhas = _relatorio(token, {
        "dateRanges": periodo,
        "dimensions": [{"name": "eventName"}],
        "metrics": [{"name": "totalUsers"}, {"name": "eventCount"}],
        "dimensionFilter": filtro_funil,
    })
    por_evento = {d[0]: (int(mm[0]), int(mm[1])) for d, mm in linhas}
    base = por_evento.get("tutorial_begin", (0, 0))[0]
    _tabela(
        "Primeiro minuto, versões " + (", ".join(sorted(versoes)) or "todas")
        + " (jogadores; nos passos do tutorial, % de quem o começou)",
        ["evento", "jogadores", "%", "eventos", "o que é"],
        [
            [
                e,
                por_evento.get(e, (0, 0))[0],
                f"{100 * por_evento.get(e, (0, 0))[0] / base:.0f}%"
                if base and e in NO_TUTORIAL
                else "",
                por_evento.get(e, (0, 0))[1],
                texto,
            ]
            for e, texto in FUNIL
        ],
    )

    linhas = _relatorio(token, {
        "dateRanges": periodo,
        "dimensions": [{"name": "firstUserMedium"}],
        "metrics": [
            {"name": "totalUsers"}, {"name": "newUsers"},
            {"name": "userEngagementDuration"}, {"name": "activeUsers"},
        ],
        "orderBys": [{"metric": {"metricName": "totalUsers"}, "desc": True}],
    })
    _tabela("Origem do jogador (cpc = anúncio)", ["origem", "usuários", "novos", "engajamento/ativo"], [
        [d[0], mm[0], mm[1], _min(float(mm[2]) / max(int(mm[3]), 1))]
        for d, mm in linhas
    ])

    linhas = _relatorio(token, {
        "dateRanges": periodo,
        "dimensions": [{"name": "date"}],
        "metrics": [{"name": "activeUsers"}, {"name": "newUsers"}],
        "orderBys": [{"dimension": {"dimensionName": "date"}}],
    })
    _tabela("Por dia", ["dia", "ativos", "novos"], [
        [f"{d[0][6:8]}/{d[0][4:6]}", mm[0], mm[1]] for d, mm in linhas
    ])

    linhas = _relatorio(token, {
        "dateRanges": periodo,
        "dimensions": [{"name": "appVersion"}],
        "metrics": [{"name": "activeUsers"}],
        "orderBys": [{"metric": {"metricName": "activeUsers"}, "desc": True}],
    })
    _tabela("Versão do app", ["versão", "ativos"], [[d[0], mm[0]] for d, mm in linhas])

    _saida_por_fase(token, periodo)

    _retencao(token, fim)

    if "--eventos" in args:
        linhas = _relatorio(token, {
            "dateRanges": periodo,
            "dimensions": [{"name": "eventName"}],
            "metrics": [{"name": "eventCount"}, {"name": "totalUsers"}],
            "orderBys": [{"metric": {"metricName": "eventCount"}, "desc": True}],
            "limit": 200,
        })
        _tabela("Todos os eventos", ["evento", "eventos", "jogadores"], [
            [d[0], mm[0], mm[1]] for d, mm in linhas
        ])


def _saida_por_fase(token, periodo):
    """Fases 1 a 15 do modo Fases: quantos jogadores começaram, terminaram e
    venceram cada uma. Usa a dimensão customEvent:level, que só tem valor nas
    versões que mandam a fase como texto (1.19.0 em diante); as anteriores
    aparecem como "(not set)" e ficam de fora."""
    fases = [str(n) for n in range(1, 16)]

    def contar(eventos, *extra):
        linhas = _relatorio(token, {
            "dateRanges": periodo,
            "dimensions": [{"name": "customEvent:level"}],
            "metrics": [{"name": "totalUsers"}],
            "dimensionFilter": {"andGroup": {"expressions": [
                {"filter": {"fieldName": "eventName",
                            "inListFilter": {"values": eventos}}},
                {"filter": {"fieldName": "customEvent:mode",
                            "stringFilter": {"value": "levels"}}},
                {"filter": {"fieldName": "customEvent:level",
                            "inListFilter": {"values": fases}}},
                *extra,
            ]}},
            "limit": 100,
        })
        return {d[0]: int(mm[0]) for d, mm in linhas}

    comecaram = contar(["level_start"])
    terminaram = contar(["level_end"])
    venceram = contar(["level_end"], {"filter": {
        "fieldName": "customEvent:success", "stringFilter": {"value": "1"},
    }})
    titulo = "Saída por fase (modo Fases, 1 a 15; jogadores)"
    if not comecaram and not terminaram:
        print(f"\n== {titulo} ==")
        print("Ainda sem dados: a fase só chega como texto a partir da versão "
              "1.19.0; quando ela estiver com os jogadores, a tabela aparece.")
        return
    tabela = []
    for f in fases:
        c, t, v = comecaram.get(f, 0), terminaram.get(f, 0), venceram.get(f, 0)
        tabela.append([
            f, c, t, v,
            f"{100 * v / c:.0f}%" if c else "-",
            max(c - t, 0),
        ])
    _tabela(titulo, ["fase", "começaram", "terminaram", "venceram",
                     "venceram/começaram", "saíram no meio"], tabela)


def _retencao(token, fim):
    """Of the players who arrived on each of the last 7 days, how many came
    back on the next day (D1)."""
    ultimo = date.fromisoformat(fim) - timedelta(days=1)
    coortes = [
        {
            "name": (ultimo - timedelta(days=i)).strftime("%d/%m"),
            "dimension": "firstSessionDate",
            "dateRange": {
                "startDate": (ultimo - timedelta(days=i)).isoformat(),
                "endDate": (ultimo - timedelta(days=i)).isoformat(),
            },
        }
        for i in range(6, -1, -1)
    ]
    linhas = _relatorio(token, {
        "dimensions": [{"name": "cohort"}, {"name": "cohortNthDay"}],
        "metrics": [{"name": "cohortActiveUsers"}],
        "cohortSpec": {
            "cohorts": coortes,
            "cohortsRange": {"granularity": "DAILY", "startOffset": 0, "endOffset": 1},
        },
    })
    dados = {}
    for d, mm in linhas:
        dados.setdefault(d[0], {})[int(d[1])] = int(mm[0])
    tabela = []
    for c in coortes:
        dia0 = dados.get(c["name"], {}).get(0, 0)
        dia1 = dados.get(c["name"], {}).get(1, 0)
        dia = date.fromisoformat(c["dateRange"]["startDate"])
        incompleto = dia + timedelta(days=1) >= date.today()
        tabela.append([
            c["name"], dia0, dia1,
            "dia seguinte ainda não acabou" if incompleto
            else f"{100 * dia1 / dia0:.0f}%" if dia0 else "-",
        ])
    _tabela("Retenção D1 (chegaram no dia; voltaram no dia seguinte)",
            ["chegada", "jogadores", "voltaram", "D1"], tabela)


if __name__ == "__main__":
    main(sys.argv[1:])
