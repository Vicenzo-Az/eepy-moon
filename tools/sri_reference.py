#!/usr/bin/env python3
"""Referência independente do SRI (Sleep Regularity Index).

Existe para conferir o SriCalculator em Dart sem depender dele: usa outra
estrutura de dados (conjunto de minutos absolutos em vez de vetores por
janela) e reproduz os mesmos cenários dos testes em Dart. Os valores
esperados abaixo foram derivados à mão da fórmula original:

    SRI = -100 + 200 * (épocas iguais) / (épocas comparadas)

Referência: Phillips et al. (2017), Scientific Reports, PMC5468315.

Uso: python3 tools/sri_reference.py
"""
from datetime import datetime, timedelta

BASE = datetime(2026, 10, 1)
EPOCH = datetime(2000, 1, 1)


def day(n):
    """Meia-noite do dia n de outubro de 2026 (n pode ser <= 0)."""
    return BASE + timedelta(days=n - 1)


def minute(dt):
    return int((dt - EPOCH).total_seconds() // 60)


def hm(text):
    h, m = text.split(":")
    return int(h) * 60 + int(m)


def night(wake_day, bed, wake, sol=0, deleted=False):
    """Noite que termina em wake_day. Deitar 'maior' que acordar = véspera."""
    bed_day = wake_day - 1 if hm(bed) > hm(wake) else wake_day
    bedtime = day(bed_day) + timedelta(minutes=hm(bed))
    return {
        "log": wake_day,
        "bed": minute(bedtime),
        "onset": minute(bedtime + timedelta(minutes=sol)),
        "wake": minute(day(wake_day) + timedelta(minutes=hm(wake))),
        "deleted": deleted,
    }


def nap(d, start, end):
    return {
        "start": minute(day(d) + timedelta(minutes=hm(start))),
        "end": minute(day(d) + timedelta(minutes=hm(end))),
    }


def sri(entries, lo, hi, naps=(), include_naps=False):
    """Retorna (score, pares comparados, noites observadas)."""
    live = [e for e in entries if not e["deleted"]]
    asleep = set()
    for e in live:
        asleep.update(range(e["onset"], e["wake"]))
    if include_naps:
        for n in naps:
            asleep.update(range(n["start"], n["end"]))
    observed = sorted({e["log"] for e in live if lo <= e["log"] <= hi})
    seen = set(observed)
    match = total = pairs = 0
    for d in observed:
        if d + 1 not in seen:
            continue
        a0 = minute(day(d - 1) + timedelta(hours=12))
        b0 = minute(day(d) + timedelta(hours=12))
        pairs += 1
        for k in range(1440):
            total += 1
            match += ((a0 + k) in asleep) == ((b0 + k) in asleep)
    score = -100 + 200 * match / total if total else None
    return score, pairs, len(observed)


FAILS = []


def expect(name, result, score, pairs, observed):
    s, p, o = result
    same_score = (s is None and score is None) or (
        s is not None and score is not None and abs(s - score) < 1e-6
    )
    ok = same_score and p == pairs and o == observed
    shown = "None" if s is None else f"{s:.4f}"
    print(f"{'OK  ' if ok else 'FAIL'} {name}: score={shown} pares={p} noites={o}")
    if not ok:
        FAILS.append(name)


def same_nights(days, bed="22:00", wake="06:00"):
    return [night(d, bed, wake) for d in days]


# 1. Sete noites idênticas: regularidade perfeita.
expect("idênticas", sri(same_nights(range(1, 8)), 1, 7), 100, 6, 7)

# 2. Duas noites sem nenhuma sobreposicao: 8h em [8h,16h) da primeira janela
#    (20:00-04:00) x 8h em [16h,24h) da segunda (04:00-12:00). Diferem em 16h
#    de 24h, iguais em 8h -> -100 + 200/3.
disjoint = [night(1, "20:00", "04:00"), night(2, "04:00", "12:00")]
expect("disjuntas", sri(disjoint, 1, 2), -100 + 200 / 3, 1, 2)

# 2b. Sobreposicao parcial de 2h: 22:00-06:00 ([10h,18h)) x 04:00-12:00
#     ([16h,24h)). Dormindo nas duas: 2h; so numa delas: 6h + 6h = 12h;
#     iguais em 12h de 24h -> 0.
partial = [night(1, "22:00", "06:00"), night(2, "04:00", "12:00")]
expect("sobreposicao parcial", sri(partial, 1, 2), 0, 1, 2)

# 3. Deriva de 1h por noite: cada par difere em 2h -> iguais em 22h de 24h.
drift = [
    night(k + 1, f"{(20 + k) % 24:02d}:00", f"{4 + k:02d}:00") for k in range(7)
]
expect("deriva 1h/noite", sri(drift, 1, 7), -100 + 200 * 22 / 24, 6, 7)

# 4. Buraco: dias 1, 2 e 4. O par (2,4) não é comparado.
gap = same_nights([1, 2]) + [night(4, "04:00", "12:00")]
expect("buraco no calendário", sri(gap, 1, 7), 100, 1, 3)

# 5. Três noites idênticas: 2 pares.
expect("três noites", sri(same_nights(range(1, 4)), 1, 7), 100, 2, 3)

# 6. Recorte de intervalo: dias 1..10 existem, só 3..7 são observados.
expect("recorte 3..7", sri(same_nights(range(1, 11)), 3, 7), 100, 4, 5)

# 7. Noite apagada some (e o sono dela também).
deleted = [
    night(1, "22:00", "06:00"),
    night(2, "22:00", "06:00", deleted=True),
    night(3, "22:00", "06:00"),
]
expect("apagada ignorada", sri(deleted, 1, 7), None, 0, 2)

# 8. Soneca: 14h-15h do dia 2 cai na janela da noite 3; as noites 2 e 4 não a
#    têm -> 60 min de diferença em cada um dos 2 pares afetados.
naps = [nap(2, "14:00", "15:00")]
four = same_nights(range(1, 5))
expect("sem soneca", sri(four, 1, 4, naps, include_naps=False), 100, 3, 4)
expect(
    "com soneca",
    sri(four, 1, 4, naps, include_naps=True),
    -100 + 200 * (3 * 1440 - 120) / (3 * 1440),
    3,
    4,
)

# 9. Janela móvel de 7 dias.
fourteen = same_nights(range(1, 15))
expect("janela 7d terminando no dia 14", sri(fourteen, 8, 14), 100, 6, 7)
expect("janela 7d terminando no dia 17", sri(fourteen, 11, 17), 100, 3, 4)

# 10. Sono que cruza o meio-dia (04:00-13:00). Só no interior do intervalo:
#     a janela de 3..7 enxerga o sono da noite 2 que invade o meio-dia do dia 2.
late = [night(d, "04:00", "13:00") for d in range(1, 8)]
expect("cruza o meio-dia (interior)", sri(late, 3, 7), 100, 4, 5)

# 11. Fixture de outubro (a mesma do histórico nos mockups).
OCT = [
    night(9, "23:40", "07:12", sol=15),
    night(8, "00:30", "07:05", sol=40),
    night(7, "23:15", "06:50", sol=10),
    night(6, "23:50", "07:30", sol=25),
    night(5, "22:55", "06:40", sol=10),
    night(4, "01:10", "09:20", sol=30),
    night(3, "00:20", "08:45", sol=20),
    night(2, "23:30", "06:50", sol=45),
    night(1, "23:00", "07:00", sol=15),
]

print()
print("--- fixture de outubro ---")
score, pairs, observed = sri(OCT, 1, 9)
print(f"SRI 1..9 = {score:.4f} (pares={pairs}, noites={observed})")
score, pairs, observed = sri(OCT, 5, 9)
print(f"SRI 5..9 = {score:.4f} (pares={pairs}, noites={observed})")


def stats(entries, lo, hi, goal):
    rows = [e for e in entries if lo <= e["log"] <= hi and not e["deleted"]]
    tst = [e["wake"] - e["onset"] for e in rows]
    eff = [(e["wake"] - e["onset"]) / (e["wake"] - e["bed"]) for e in rows]
    n = len(rows)
    return n, sum(tst) / n, sum(eff) / n, sum(t >= goal for t in tst) / n


for lo, hi in ((1, 9), (5, 9)):
    n, avg, eff, at_goal = stats(OCT, lo, hi, 420)
    print(
        f"stats {lo}..{hi}: noites={n} media={avg:.4f}min "
        f"eficiencia={eff:.6f} na_meta={at_goal:.6f}"
    )
print("TST por noite:", [e["wake"] - e["onset"] for e in OCT])

print()
if FAILS:
    print("FALHAS:", ", ".join(FAILS))
    raise SystemExit(1)
print("Todos os cenários batem com os valores derivados à mão.")
