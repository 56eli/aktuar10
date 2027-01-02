# Befund Runde 3: Antworten auf Seite 1

Stand geprüft: Commit 3bee88b. Bericht vor jeder Änderung an Paper, README und Code geschrieben. Frühere Berichte waren beim Rechnen nicht bekannt, nur die Vermerke in `plan.md`; beim Ablegen der Skripte habe ich Kopf und Anfang von `befund2.md` (Nr. 1 und 2) gesehen, da waren alle Läufe schon fertig.

**Gerechnet:** neue Bestände aus denselben vier Welten (Seeds 7001 bis 7120, 7201 bis 7300, 7301 bis 7400): eigene Pools aus 10 und 20 Kalenderjahren, fremde Pools (genau passend, 20 % Streuung, andere Welt), Geschichte von 20, 25, 30, 40 und 54 Jahren. Dazu: wie stark hängen die Zahlen an wenigen Beständen, und der Rückvergleich je Stichtag.

```
Rscript pruefung/befund3_sim.R pruefung/befund3_haupt.rds   haupt   7001 7120 4   # rund 10 min
Rscript pruefung/befund3_sim.R pruefung/befund3_klein.rds   klein   7201 7300 4   # 6 min
Rscript pruefung/befund3_sim.R pruefung/befund3_vierzig.rds vierzig 7301 7400 4   # 3 min
Rscript pruefung/befund3_auswertung.R     # befund3_*.csv, rund 1 min
Rscript pruefung/befund3_rueck.R          # befund3_rueck.txt
```
Fehler = RMSE des relativen Fehlers der Gesamtreserve in %. In Klammern der Standardfehler (Bootstrap über Seeds). „Schäden“ = Schäden in den Pools aus 10 Kalenderjahren.

## Befunde

### 1. FALSCH: „auch bei 20 Jahren überschätzt sicr noch um etwa 10 %“
`paper/mindestbestand.tex:15`, `README.md:13`. Die 10 % stammen nur aus den Welten A und B. Mit allen vier Welten, 40 neue Schäden im Jahr (700 bis 1200 Schäden), mittlerer Fehler und RMSE der eigenen Pools:

| Geschichte | A | B | C | D |
|---|---|---|---|---|
| 20 Jahre | +10 / 15 | +10 / 15 | **+45 / 47** | +1 / 15 |
| 25 Jahre | +6 / 11 | +9 / 12 | **+37 / 38** | −1 / 10 |
| 30 Jahre | +5 / 8 | +6 / 9 | **+28 / 29** | −1 / 9 |
| 40 Jahre | +1 / 6 | +3 / 7 | **+13 / 14** | −1 / 6 |

Mehr Schäden helfen in Welt C nicht, und `bestand_pruefen()` zeigt dort bei 20 Jahren nur 9 % Fehler an statt 47 %. Auch 30 Jahre reichen also nicht in jeder Welt. Seite 1 nennt 20 Jahre als Grenze; erst ab 40 Jahren blieb der mittlere Fehler in allen vier Welten unter 15 %. Die Zahlen 150 und 600 gelten nur für 54 Jahre Geschichte; das steht auf Seite 1 nicht.
Quelle: `befund3_geschichte.csv`.

### 2. ZU STARK: „unter rund 100 Schäden … nehmen Sie 20 Jahre“
`:14`, `README.md:13`. Für reife Bestände (54 Jahre) ohne jede Änderung stimmt es, auch ohne die zehn schlimmsten Bestände (36,0 auf 28,5 bei 33 Schäden; 20,7 auf 15,7 bei 100). Drei Dinge sprechen gegen den Rat:
- **Die Beispieldaten widersprechen.** Seite 1 sagt „in den Beispieldaten nicht“. Gemessen ist das Gegenteil: Fehler 16,9 % mit 10 Jahren, 23,0 % mit 20 Jahren, schlechter an 15 von 16 Stichtagen, ohne die zehn teuersten Schäden 12,1 gegen 17,6.
- **Er gilt nicht bei kürzerer Geschichte.** Mit 20 Jahren Geschichte kein gesicherter Gewinn, bei 53 Schäden +19,4 (9,3) Punkte schlechter. Mit 30 Jahren hilft er eigenen Pools, aber nur wegen einzelner Ausreißer; beim Mischen mit passenden fremden Pools ist er dort bei 73 und 121 Schäden um 1,1 und 1,7 Punkte schlechter, bei 20 % Streuung gleich. Mit 40 Jahren und 145 bis 1156 Schäden beim Mischen 1,4 bis 2,3 Punkte schlechter.
- **Er hilft wenig, wenn man ohnehin mischt** (reif, ohne Änderung): 0,6 bis 4,4 Punkte, am kleinsten bei passenden fremden Pools. Bei 2 % Trend wird der typische Fehler (Median) ab 100 Schäden schon größer: 16,5 auf 17,9.

Quelle: `befund3_fenster.csv`, `befund3_misch.csv`, `befund3_rueck.txt`.

### 3. ZU STARK, FEHLT: 150 und 600 hängen an wenigen Beständen, und „Fehler“ ist nicht erklärt
`:14`. Nachgerechnet auf der Fehlerkurve: 172 und 588 Schäden. Ohne die 10 schlimmsten von 640 Beständen je Größe sind es **98 und 358**. Der RMSE hängt also an wenigen Beständen, die sicr sehr stark überschätzt. Was die Zahl für ein Unternehmen heißt, fehlt: Bei 166 Schäden lagen 78 % der Bestände innerhalb von ±20 %, der typische Fehler (Median) war 11 %. Bei 665 Schäden lagen 80 % innerhalb von ±10 %. Die Zahlen sind damit eher vorsichtig, aber rund jeder fünfte Bestand liegt auch mit 150 Schäden mehr als 20 % daneben.
Quelle: `befund3_groesse.csv`, `befund3_ausreisser.csv`.

### 4. ZU STARK: „Die Testbedingung gilt ab 30 Jahren Geschichte“
`:16`, `README.md:15`. Mischen nur bei schweigendem Test, minus immer mischen (Punkte, plus = Testbedingung schlechter), 40 neue Schäden im Jahr:

| Geschichte | passend | 20 % Streuung | andere Welt |
|---|---|---|---|
| 20 Jahre | +2,1 | +4,8 | −2,6 |
| 25 Jahre | +0,9 | +2,3 | −2,0 |
| 30 Jahre | +0,6 | +1,4 | −1,7 |
| 40 Jahre | +0,1 | +0,5 | −1,9 |

Bei 30 Jahren ist es ein Tausch ohne klaren Sieger: Sie kostet bei gewöhnlicher Streuung etwa so viel, wie sie bei fremder Abwicklung bringt. Erst bei 40 Jahren überwiegt der Nutzen deutlich (20 neue Schäden im Jahr: +0,9 gegen −2,3; 12 neue: +1,3 gegen −3,8). Zwischen 20 und 30 Jahren ist immer mischen richtig; diese Lücke aus Abschnitt „Vorgehen“ ist jetzt gerechnet.
Quelle: `befund3_misch.csv`, Spalten `still_mix_*`.

### 5. FEHLT: Der Rückvergleich zeigt eine Überschätzung, Seite 1 nicht
Mit allen Schäden der Beispieldaten lag sicr (10 Kalenderjahre) im Mittel 13 % zu hoch, an 14 von 16 Stichtagen zu hoch. Ohne die zehn teuersten Schäden sind es 10 %. Die Daten beginnen 1989, die Geschichte ist an den Stichtagen also nur 15 bis 30 Jahre lang; das passt zu Befund 1, beweist ihn aber nicht. Wer Seite 1 liest, erfährt davon nichts.
Quelle: `befund3_rueck.txt`.

### 6. ZU STARK (Form): zu viele Zahlen je Antwort
`:14` bis `:17`. Antwort 1 hat acht Zahlen, Antwort 3 fünf. Die Vorgabe sind drei. Mit dem Wegfall des 20-Jahre-Rats löst sich das meiste.

### 7. ZU STARK: „meist erst ab rund 650“
`:17`. Nachgerechnet: bei 665 Schäden in 56 % (neu) und 60 % (alt) der Fälle, und nur wenn die fremden Pools genau passen. Bei gewöhnlicher Streuung von 20 % sind es 26 %. „Meist“ trifft den günstigsten Fall. Entweder so sagen oder sagen: Auch dann nur in gut der Hälfte der Fälle.
Quelle: `befund3_misch.csv`, Spalte `obergrenze_unter20`.

### 8. GERINGFÜGIG
- `be_mischen()` ohne `se_fremd` (Voreinstellung 0) ändert den Fehler nirgends nennenswert (Spalte `mix0`).
- Passen die fremden Pools genau, ist ihr Ergebnis allein 1 bis 13 Punkte besser als Mischen. Das weiß man vorher nicht; bei 20 % Streuung verliert es in fast allen Fällen.

## Geprüft und richtig
- Alle Tests laufen mit installiertem sicr (`SICR_TEST=pflicht`), auch der Code aus dem README.
- „Mischen ohne Test kann den Fehler verdoppeln“: Welt D mit fremden Pools aus B, Faktor 1,9 bis 2,0 ab 266 Schäden (`befund3_verdoppeln.csv`). Im Mittel der Welten nur 1,2.
- Der ganze Weg aus Seite 1 (unter 150 mischen, darüber nur bei schweigendem Test) an neuen reifen Beständen: nie mehr als 0,8 Punkte schlechter als immer mischen, bei fremder Abwicklung besser.
- 20 Kalenderjahre und fremde Pools zusammen: bisher offen, jetzt gerechnet (Befund 2).
- Rückvergleich des Papers nachgerechnet: gleiche Werte.

## Nicht geprüft
- Ob echte Bestände eher Welt C oder den anderen gleichen. Davon hängt ab, wie schlimm kurze Geschichte ist.
- Geschichten zwischen 40 und 54 Jahren, fremde Pools mit kurzer Geschichte, Preisniveau im Rückvergleich, Literatur, Sätze (in den Runden 1 und 2 dran).
