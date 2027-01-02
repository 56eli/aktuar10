# Befund Runde 2: Methode

Stand geprüft: Commit f0092ea. Bericht vor jeder Änderung geschrieben, ohne den Bericht der ersten Runde zu kennen (bekannt waren nur die Vermerke in `plan.md` und `STATUS.md`).

**Gerechnet:** 100 neue Bestände je Welt und Zelle (Seeds 5001 bis 5100), dieselben vier Welten, 1 bis 40 neue Schäden je Jahr, dazu Geschichten von 6 bis 30 Jahren. Neu: andere Zeitfenster der eigenen Pools (5, 20, 54 Jahre), Schwankung je Kalenderjahr (15 %), Trend (Zahlungen steigen 2 % im Jahr stärker als der Index) und zwei Arten, wie fremde Pools abweichen, die der Korrekturfaktor nicht genau trifft:
`ablauf` (eigene Zahlungen bis Jahr 8 mal exp(0,2u), danach mal exp(−0,2u), u standardnormal) und `reserve` (gleiche Zahlungen, eigene Reserven anders hoch).

```
Rscript pruefung/befund2_sim.R ORDNER 5001 5100 4      # 25 Minuten, 4 Kerne
Rscript pruefung/befund2_auswertung.R ORDNER           # Ausgabe: befund2_auswertung.txt
Rscript pruefung/befund2_extra.R ORDNER                # Ausgabe: befund2_extra.txt
Rscript pruefung/befund2_rueck.R ORDNER                # Ausgabe: befund2_rueck.txt
```
„SE“ = Bootstrap über Seeds, gemeinsam für alle Welten.

## Befunde

### 1. ZU STARK, FEHLT: Das Zeitfenster von 10 Jahren bestimmt das Ergebnis, und die einfachste Abhilfe fehlt
`paper/mindestbestand.tex:13`, `:69`, `:256`. Dort steht: Ein einfaches Verfahren auf denselben Daten war bei keiner Größe verlässlich besser, „zu klein für sicr heißt also: zu klein für eigene Daten“. Die Pools enthalten nur die letzten 10 Kalenderjahre, die Unternehmen haben aber 54 Jahre Geschichte. Ein längeres Fenster wurde nie versucht.

Dasselbe sicr mit 20 statt 10 Kalenderjahren, RMSE in %, Mittel der Welten, N im 10-Jahres-Fenster:

| N | 33 | 66 | 100 | 167 | 266 | 399 | 665 | 1328 |
|---|---|---|---|---|---|---|---|---|
| 10 Jahre | 64,7 | 30,7 | 31,1 | 25,0 | 14,6 | 10,1 | 7,5 | 5,7 |
| 20 Jahre | 35,1 | 27,5 | 15,8 | 16,5 | 10,5 | 7,8 | 6,8 | 4,8 |
| Unterschied (SE) | 29,6 (10,1) | 3,3 (3,6) | 15,3 (5,0) | 8,5 (3,0) | 4,0 (0,8) | 2,3 (0,4) | 0,7 (0,4) | 0,9 (0,2) |

Bei 33, 100 und 167 bis 399 Schäden ist das nach der Regel des Papers „besser“, und zwar in jeder der vier Welten nicht schlechter. Die Konstante der Faustregel fällt von 248 auf 184: Für denselben Fehler reicht gut die Hälfte der Schäden.
**Aber:** Mit 2 % Trend kehrt es sich ab 266 Schäden um (15,5 gegen 17,1; bei 665: 11,2 gegen 16,2), und in den Beispieldaten hilft das längere Fenster nicht: alle Schäden 16,9 (10 Jahre) gegen 23,0 (20 Jahre), ein Sechzehntel 25,4 gegen 25,3. Das Fenster ist also eine Annahme, die das Ergebnis bewegt, nicht eine sichere Verbesserung. Das Paper nennt 10 Jahre als Tatsache (`:27`), nicht als Wahl.
Quelle: `befund2_auswertung.txt`, „Eigene Daten, eigen/trend“, „sicr minus sicr20“; `befund2_extra.txt`, „Faustregel“; `befund2_rueck.txt`.

### 2. ZU STARK: „Fremdes Ergebnis mal Korrekturfaktor“ bei unter 20 Jahren Geschichte
`paper/mindestbestand.tex:15`, `:223`, `:254`. In der Simulation weichen die Unternehmen um genau einen festen Faktor ab. Das ist das Modell, das der Faktor schätzt. Der Faktor minus fremde Pools allein, RMSE in Punkten (SE), plus = Faktor schlechter:

| Jahre Geschichte | 5 neue: 6 | 10 | 14 | 20 neue: 6 | 10 | 14 |
|---|---|---|---|---|---|---|
| fester Faktor (wie im Paper) | −3,1 (0,6) | −5,6 (0,8) | −7,5 (1,0) | −7,3 (0,7) | −10,0 (0,8) | −11,3 (0,9) |
| anderer Ablauf ab Jahr 9 | +5,2 (0,5) | +7,9 (0,5) | +8,3 (0,5) | +10,1 (0,4) | +12,4 (0,5) | +11,3 (0,6) |
| andere Reservierung | +1,2 (0,5) | +1,0 (0,6) | +0,4 (0,5) | +1,0 (0,4) | −0,7 (0,4) | −1,9 (0,5) |

Weicht nur der Ablauf ab, ist der Faktor in jeder Welt schlechter, und zwar so stark, wie er im Paper hilft. Ein junges Unternehmen kennt nur seine frühen Jahre und kann die beiden Fälle nicht unterscheiden. Auf Seite 1 steht der Faktor ohne diese Bedingung.
Quelle: `befund2_extra.txt`, „Jung: faktor minus fremd“.

### 3. ZU STARK: Die Obergrenze gilt nicht für den Best Estimate
`paper/mindestbestand.tex:16`, `:182`, `paper/theorie.tex` (Satz zum Test). Der Satz gilt für die Abweichung, die A misst: vergangene Jahresergebnisse, gewichtet nach vergangenen Zahlungen. Für den Best Estimate zählen die künftigen Besuche. Anteil der Bestände, in denen die Obergrenze die wahre Abweichung des Best Estimate überdeckt (Soll 95 %):

| N | 167 | 266 | 399 | 665 | 1328 |
|---|---|---|---|---|---|
| fester Faktor | 99 | 98 | 96 | 98 | 94 |
| anderer Ablauf | 96 | 96 | 92 | 88 | 77 |
| andere Welt | 92 | 90 | 88 | 88 | 84 |

Bei anderem Ablauf lag die Obergrenze in 32 bis 74 % der Fälle (399 bis 1328 Schäden) unter 20 %, und 9 bis 13 % davon wichen in Wahrheit um mehr als 20 % ab. Die Empfehlung „Lesen Sie die Obergrenze“ steht auf Seite 1 ohne diese Einschränkung.
Quelle: `befund2_auswertung.txt`, „Obergrenze überdeckt“.

### 4. ZU STARK: Bei 20 bis 30 Jahren Geschichte sind die eigenen Pools kein guter Rückfall
`paper/mindestbestand.tex:15`, `:252`. Regel: ab 150 eigenen Schäden und 20 Jahren Geschichte bei anschlagendem Test die eigenen Pools nehmen. Geprüft war sie nur mit 54 Jahren. Bei 20 Jahren überschätzt sicr aber im Mittel (so steht es selbst in `:14`). Regel minus immer mischen, 20 neue Schäden je Jahr:

| Geschichte | fester Faktor | anderer Ablauf | andere Reservierung | andere Welt |
|---|---|---|---|---|
| 20 Jahre | +4,3 (0,7) | +2,2 (0,5) | +2,6 (0,6) | +1,2 (0,7) |
| 30 Jahre | +1,4 (0,2) | +0,3 (0,1) | +1,2 (0,2) | −2,7 (0,2) |

Plus = Regel schlechter. Bei 20 Jahren ist sie in drei von vier Fällen gesichert schlechter und in keinem im Mittel besser; nur in Welt D mit anderer Welt hilft sie (17 Punkte).
Quelle: `befund2_extra.txt`, „empf minus kombi“.

### 5. FEHLT: Der Rückvergleich benutzt zwei Dinge, die man am Stichtag nicht wusste
`paper/mindestbestand.tex:240`, `analyse/beispiel.R`, `analyse/daten.R:9`. (a) Die fünf Sonderschäden sind im Rückblick ausgewählt und an allen Stichtagen entfernt. (b) Alle Beträge stehen auf dem Preisniveau 2023, die Teuerung der fünf vorhergesagten Jahre gilt also als bekannt. Der Text sagt beides nicht. Zu (a) gemessen: mit Sonderschäden 17,1 statt 16,9 % (alle Schäden) und 25,9 statt 25,4 % (ein Sechzehntel), also ohne Folgen. Zu (b): UNGEPRÜFT, wie groß der Fehler mit unbekannter Teuerung wäre.
Quelle: `befund2_rueck.txt`.

### 6. GERING: Welten und Tail passen zueinander
`paper/mindestbestand.tex:27`. Alle Welten enden genau nach Jahr 50, dem gesetzten Ende des Tails. Der Text nennt die Zahl, nicht die Übereinstimmung. Wirkung nicht gemessen: UNGEPRÜFT.

## Geprüft und richtig

- **Die Regel „ab 150 Schäden mischen nur, wenn der Test schweigt“** (bis hier nur im Nachhinein gefunden) hält an neuen Beständen mit 54 Jahren Geschichte: Ab 167 Schäden verliert sie in keiner Welt und bei keiner der fünf Abweichungen mehr als 0,1 Punkte gegen eigene Pools. Ohne Test sind es bis zu 17,6. Kosten bei festem Faktor: höchstens 0,9 Punkte.
- Die Regel schlägt eigene Pools bei festem Faktor, anderem Ablauf und anderer Reservierung bis 399 Schäden, also auch dort, wo der feste Faktor nicht stimmt.
- Unter 150 Schäden kann Mischen schaden (bis 10,1 Punkte in Welt D, andere Welt). Das steht im Paper.
- Faustregel: c = 248 an neuen Beständen gegen 241 im Paper.
- Anzeige gegen wirklichen Fehler bis 30 %: um 5 bis 20 % zu niedrig, darüber unzuverlässig, wie im Paper.
- Der Test schlägt bei passenden Pools in 4 bis 7 % der Fälle an.
- Eine Klasse und Zahlungsquote mit demselben Fenster haben im Mittel bis 266 Schäden den kleineren RMSE, wie im Paper. Gesichert ist das nur bei 167 (8,3 mit SE 3,9 und 8,6 mit SE 3,9), und dort kommt es fast ganz aus Welt B; in Welt C sind beide schlechter.
- Schwankungen je Kalenderjahr (15 %) ändern keine Rangfolge; der RMSE von sicr steigt ab 66 Schäden um höchstens rund 3 Punkte, bei 1328 Schäden von 5,7 auf 7,7.
- Rückvergleich mit neuen Ziehungen: 16,9 % mit allen Schäden wie im Paper, 25,4 statt 27,8 % mit einem Sechzehntel.
- Die vorhandenen Tests laufen durch.

## Nicht geprüft

- Die Beweise Zeile für Zeile, Literaturangaben, Seitenaufbau und Abbildungen.
- Längeres Fenster zusammen mit Mischen und angezeigtem Fehler.
- Kleine fremde Bestände, abhängige Schäden, mehrere fremde Unternehmen.
- Gleichzeitige Abweichung in Höhe und Ablauf; Trend zusammen mit fremden Pools.
- Andere Klassenzahl und anderer Tail-Beginn zusammen mit dem Fenster.
