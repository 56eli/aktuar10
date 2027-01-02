# Befund der Runde 1: Zahlen und Code

Geprüft: Stand `04ca8a3`. Zeilen beziehen sich auf diesen Stand; `tex` = `paper/mindestbestand.tex`.
Die Zahlen zu 1, 2 und 5 liefert `Rscript pruefung/befund1.R` aus den vorhandenen Blöcken (1 Minute).

## Befunde

### 1. ZU STARK: „Mischen ist die sichere Wahl … nie mehr als 1,8 Punkte verloren“
`tex:150`, `tex:242`, `README.md` (Offene Punkte), `analyse/plan.md:33` (H7).
Die 1,8 Punkte sind ein Mittel über vier Welten. In einzelnen Welten verliert Mischen gegen eigene Pools viel mehr (RMSE in %):

| Fall | Welt | Schäden | eigen | gemischt | Verlust (SE) |
|---|---|---|---|---|---|
| andere Abwicklung | D | 166 | 16,0 | 31,4 | 15,4 (0,9) |
| andere Abwicklung | D | 265 | 12,6 | 27,3 | 14,7 (1,1) |
| andere Abwicklung | C | 100 | 18,0 | 23,5 | 5,4 (0,8) |
| Zahlungen 50 % höher | B | 100 | 19,8 | 25,6 | 5,8 (1,0) |
| Streuung 40 % | A | 665 | 9,7 | 14,2 | 4,5 (1,3) |

Bei 20 % Streuung gab es in keiner Welt einen Verlust. „Kaum ein harter Gegenfall“ (`tex:242`) ist damit falsch: In Welt D war er hart.
Die Zahlen je Welt stehen seit dem Entwurf in `sim_fremd_welt.csv`, der Text nennt sie nicht.

### 2. FALSCH (Seite 1, Antwort 4): Obergrenze unter 20 % „gelingt erst ab etwa 265“
`tex:16`, `tex:175`, `README.md:16`. Gerechnet ist dort: Abweichung genau null und Standardfehler im Median. In den Beständen mit passenden fremden Pools liegt die Obergrenze so oft unter 20 %:

| Schäden | 100 | 166 | 265 | 399 | 665 | 1329 | 2659 |
|---|---|---|---|---|---|---|---|
| Anteil in % | 0 | 3 | 14 | 28 | 60 | 84 | 93 |
| Median der Obergrenze in % | 40 | 34 | 27 | 23 | 18 | 15 | 12 |

Üblich wird es also erst ab rund 650 Schäden. Die Antwort „kleine Bestände können wenig bestätigen“ wird dadurch stärker.

### 3. ZU STARK (Seite 1, Antwort 3): „Das half bis rund 400 eigene Schäden“
`tex:15`. Gilt nur, wenn die Unternehmen wirklich mit 20 % streuen. Bei 40 % Streuung oder anderer Abwicklung war Mischen nur bei 33 und 67 Schäden nachweisbar besser und ab 100 „gleich“. Schlechter war es bei 40 % Streuung mit 665 und 1329 Schäden (+1,7 und +1,1), bei anderer Abwicklung mit 1329 (+1,1). Quelle: `sim_paare.csv`.

### 4. FALSCH (Code): `jahre` zählt geschlossene Schäden mit
`R/mindestbestand.R:45`, `max(rows$d)`. `pool_rows()` liefert auch Zeilen geschlossener Schäden. Liegt die älteste *offene* Poolzeile in Jahr 3 und ein geschlossener Schaden in Jahr 31, meldet die Funktion 31 Jahre. Die Warnung „unter 20 Jahren“ bleibt dann aus.

```r
q <- data.frame(id = c(1,2,3,3), d = c(2,3,2,31), R = c(1000,1000,1000,0), Z = c(10,10,10,0), X = c(1000,0,0,0))
bestand_pruefen(q, data.frame(id = 9, d = 1, R = 1000), 1, 5, 50, B = 2)$jahre   # 31, richtig: 3
```
Auf die Simulation hat es keinen Einfluss, `jahre` geht dort nicht ein. Außerdem beschreibt `tex:228` die Zahl als Jahre seit dem ältesten Anfalljahr; sie zählt Entwicklungsjahre seit der Großschadenmeldung.

### 5. FEHLT: Unsicherheit der Zahlen selbst
`tex:38–65`. Kein Standardfehler bei den RMSE. Bei kleinen Beständen ist er groß, weil wenige Ausreißer alles bestimmen:

| Schäden | Welt A | alle Welten |
|---|---|---|
| 33 | 94 (37) | 64 (15) |
| 100 | 68 (18) | 38 (8) |
| 265 | 22 (5) | 15 (1,6) |
| 665 | 9,7 (0,9) | 8,9 (0,7) |

Mit neuen Seeds (Welt A, 400 Bestände, 50001–50400) bei 100 Schäden 44 (11) statt 68. Die Zahlen für kleine Bestände tragen also keine drei Stellen.

### 6. ZU KLEIN: Standardfehler bei jungen Unternehmen
`analyse/sim_jung_fremd.R:5`. Der Seed wird vor der Ziehung des Unternehmensfaktors gesetzt und ist in allen vier Welten gleich: 100 statt 400 unabhängige Unternehmen. Der Fehler der fremden Pools ist zwischen den Welten mit 0,94 korreliert, der richtige Standardfehler bei 20 % Streuung im Median 1,3-mal, höchstens 1,8-mal so groß. Die gezogenen Faktoren streuen zufällig nur mit 88 % des Solls, darum „fremd“ 18 % hier gegen 23 % in Tabelle 4. Nachgerechnet mit Ziehung ganzer Seeds (`pruefung/befund1_jung.R`): Im Fall 20 % Streuung kippt ein Urteil, „fremd besser als gemischt“ bei 14 Jahren und 20 Schäden im Jahr wird „gleich“ (−1,5, SE 0,8). Der Faktor bleibt unter 20 Jahren überall besser als fremd allein und als gemischt. `tex:202` ist mit „waren fremde Pools … besser als … die Mischung“ für diese Zelle zu stark.

### 7. ZU STARK: „Ab 20 Jahren“ und „Anzeige bis 10 %: in Ordnung“
`tex:14`, `tex:102–103`, `tex:233`. Bei genau 20 Jahren überschätzt sicr noch um 10 bis 11 %, der Fehler ist 21 statt 9 % (`sim_jung.csv`). Mit 60 neuen Schäden im Jahr zeigt die Prüfung dann 9,3 % an, wirklich sind es 14,4 %. Auch ist bei 20 und 30 Jahren und 20 % Streuung der Faktor deutlich besser als Mischen (9 gegen 18 und 8 gegen 15 bei 20 neuen Schäden im Jahr), bei anderer Abwicklung schlechter. 20 Jahre sind eine Untergrenze, keine sichere Schwelle.

### 8. FALSCH (klein): Schadenzahl im Rückvergleich
`analyse/beispiel.R:33`, `tex:219`. `q` ist an dieser Stelle schon der Bestand der Lage „hohe Reserven“. Für „zufall“ stehen darum 329/164/82/41 Schäden in der CSV, richtig sind 295/147/73/37. Im Text: 37 statt 41. Die RMSE stimmen (neu gerechnet, gleich).

### 9. FEHLT: Der Rückvergleich überschätzt im Mittel
`tex:219`. Mit allen Schäden lag sicr im Mittel um 13 % zu hoch, die einfachen Verfahren um 9 bis 17 % (`beispiel_rueckvergleich.csv`, Spalte `mittel`). Ein großer Teil des RMSE von 16,9 % ist also gemeinsame Verzerrung und nicht Bestandsgröße.

### 10. FEHLT: Tests für drei Zeilen
18 Zeilen in `R/` einzeln verfälscht, 14 davon fallen auf. Unbemerkt bleiben: `1.645` → `1.3` (`:94`, Test 6d vergleicht die Summe zu grob), `mean(n0[offen])` → `mean(n0)` (`:96`), `level` im Bootstrap weggelassen (`:42`). Eine vierte, das Weglassen des Filters `claims$R >= 1`, fällt ebenfalls nicht auf; ich halte sie für gleichwertig (UNGEPRÜFT).

### 11. FEHLT: NA und entartete Eingaben
`R/mindestbestand.R`. NA in einer Zahlung ergibt stumm `be = NA`; NA in der Reserve eine unverständliche Meldung. Zwei identische Schäden ergeben `se = 0`, und `be_mischen()` gibt dem eigenen Ergebnis dann Gewicht 1.

### 12. KLEIN
- `tex:67`: „bis rund 400 Schäden“ haben die einfachen Verfahren den kleineren RMSE; bei 665 auch noch (8,7 und 8,4 gegen 8,9).
- `tex:84`: „Erst bei 14 Jahren half er“: nur dort. Bei 20 Jahren 20 gegen 21 % und 17 gegen 14 %.
- `tex:94`: „angezeigt (Mittel)“ ist ein quadratisches Mittel.
- `tex:102`: „mit Tail ab 8 fehlte auch dieses Zeichen“ stimmt für leere Pools, aber die Anzeige stand dort bei 43 % und warnte also.
- `tex:175`: „hält sein Niveau“ gilt für die künstlichen Welten; in den Beispieldaten schlug der Test bei 1/8 und 1/16 in 8 und 10 % an (Tabelle 7).
- `tex:105`: Für die Grenze „mehr als 1 % leere Pools“ gibt es keine eigene Auswertung.

## Geprüft und richtig

- `analyse/auswertung.R` erzeugt alle `sim_*.csv` byteweise gleich.
- Je ein Block der Welten A, B, C ab Seed 1001 neu simuliert: gleich den abgelegten Blöcken.
- Rückvergleich neu gerechnet: Mittel und RMSE gleich.
- Die Zahlen auf Seite 1 und in allen Tabellen stimmen mit ihren CSV-Dateien überein (bis auf Befund 8).
- Alle Tests laufen mit sicr 1.1.1 (`c0ad2ad`), Abgleich z = 0,32 und −0,01. Das Beispiel im README läuft.
- Die Erklärung der Ausreißer (`tex:67`): In den extremsten Beständen genügt es, eine einzige Zahlung im Tail zu streichen, und der Fehler fällt etwa von +603 auf −29 %.
- `bestand_pruefen()` braucht auf den Beispieldaten eine halbe Sekunde.

## Nicht geprüft

Blöcke der Welt D und der Serie `jung_*` nicht neu simuliert; `satz2.R`, `rauschen.R`, `beispiel.R teil` nicht neu gerechnet; Beweise, Literatur und Vergleich mit anderen Arbeiten; Verständlichkeit.
