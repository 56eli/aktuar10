# Plan der Hauptsimulation

Committet, **bevor** die Hauptsimulation läuft. Vorher gerechnet: ein Probelauf mit den Seeds 90001 bis 90003 in vier Welten zum Prüfen von Code und Laufzeit. Seine Zahlen kommen nicht ins Paper. Die Hypothesen sind in Kenntnis dieses Probelaufs formuliert; das Verfahren `kombi` kam danach dazu.

## Maß und Entscheidungsregel

- **Hauptmaß:** RMSE des relativen Fehlers der Summe gegen den wahren Best Estimate, in Prozent, über die Bestände.
- **„Besser“:** mindestens 1 Prozentpunkt **und** mindestens 2 Standardfehler (gepaarter Bootstrap über die Seeds). „Schlechter“ entsprechend, sonst „gleich“.
- **Größe:** verschiedene Schäden mit offener Reserve in den Pools, `N`.
- **„Sinnvoll anwendbar“** heißt zweierlei: (a) sicr ist nicht schlechter als das beste einfache Verfahren auf denselben Daten; (b) der Fehler der Summe liegt unter einer Toleranz. Die Toleranz ist eine Setzung, wir nennen N für 10, 15 und 20 %.

## Hypothesen

- **H1** Der Fehler von sicr fällt wie c/√N, mit ähnlichem c in allen Welten (größtes höchstens doppelt so groß wie kleinstes).
- **H2** Es gibt keine Größe, ab der abwärts ein einfaches Verfahren in allen Welten besser ist als sicr. Zu klein für sicr heißt dann zu klein für jedes Verfahren auf eigenen Daten.
- **H3** Der Bootstrap-Fehler der Schnellprüfung trifft den wirklichen Fehler auf ±20 %, solange höchstens 1 % der Schadenjahre auf leere Pools treffen. Darüber ist er zu klein.
- **H4** Fremde Pools sind besser als eigene, wenn ihre Abweichung kleiner ist als der eigene Fehler.
- **H5** Der Test |z| > 2 schlägt bei passenden Pools in 3 bis 8 % der Fälle an. Eine Abweichung von 20 % findet er bei bis zu 8 neuen Schäden je Jahr in weniger als der Hälfte der Fälle.
- **H6** Weichen Unternehmen zufällig mit 20 % ab, ist `kombi` bei keiner Größe schlechter als eigene oder fremde Pools allein und besser als „fremd, wenn der Test besteht, sonst eigen“.
- **H7** (soll scheitern können) In der Zeile `andere_welt` stimmen Ablauf und Höhe nicht. Dort ist `kombi` bei mittlerer Größe schlechter als eigene Pools.
- **H8** Junge Unternehmen: Unter 14 Jahren Geschichte unterschätzt sicr mit s = 13 stark, egal wie viele Schäden es sind. Ein früherer Tail hilft.

## Urteile (nach der Auswertung)

| | Urteil | Grund |
|---|---|---|
| H1 | gehalten | c von 192 bis 352, Verhältnis 1,8. Aber Exponent −0,59 ± 0,04 statt −0,5, einzelne Zellen beim 0,6- bis 2,9-Fachen der Regel |
| H2 | gehalten | kein einfaches Verfahren in allen Welten besser. Im Mittel haben sie bis m = 12 den kleineren RMSE, wegen weniger Ausreißer von sicr |
| H3 | **gescheitert** | bei höchstens 1 % leeren Pools liegt angezeigt / wirklich je Zelle zwischen 0,49 und 1,60. Nach Anzeigehöhe gruppiert stimmt es bis 30 % auf gut ein Zehntel |
| H4 | nicht widerlegt | in den gesicherten Zellen; teilweise selbstverständlich |
| H5 | **Teil 1 knapp gescheitert**, Teil 2 gehalten | 2,97 % Alarm bei m = 8, sonst 4,1 bis 7,3 %. 20 % Abweichung bei m ≤ 8 in höchstens 45 % gefunden |
| H6 | gehalten, eine Zelle offen | m = 1 gegen `test_dann`: −7,9 ± 4,3, nach der Regel „gleich“ |
| H7 | **im Mittel gescheitert, in einzelnen Welten gehalten** | im Mittel nur bei m = 40 gesichert schlechter als eigene Pools (1,1 Punkte). Je Welt in 12 von 36 Zellen schlechter, in D bis zu 15 Punkte (Runde 1, `sim_mischen_welt.csv`) |
| H8 | **Teil 1 gehalten, Teil 2 gescheitert** | früherer Tail macht aus −60 bis −77 % bei 6 bis 10 Jahren eine große Überschätzung; er hilft nur bei 14 Jahren |
| H9 | gehalten, eine Zelle offen | bei 20 neuen Schäden und 14 Jahren ist `fremd` gegen `kombi` „gleich“ (Runde 1). Nachträglich gesehen, nicht vorhergesagt: `fremd_faktor` ist bei `tau0.2` noch besser als `fremd` |
| H10 | **(a) gehalten, (b) gescheitert** | (a) ohne Änderung von 100 bis 399 Schäden 3,1 bis 6,3 Punkte besser als 10 Jahre. (b) bei Trend +2 % ab 399 Schäden 1,1 bis 2,4 Punkte schlechter. Nachträglich gesehen: bis 100 Schäden in keinem der fünf Fälle gesichert schlechter (`sim_fenster.csv`) |

## Einstellungen

- Welten A, B, C, D (aus aktuar8). 1, 2, 3, 5, 8, 12, 20, 40, 80 neue Großschäden je Jahr, 54 Anfalljahre, Pools aus 10 Kalenderjahren. T = 50, s = 13, 5 Klassen gleichen Volumens, Inflation 3 %.
- **Eigene Daten:** `sicr` (leere Pools wie sicr 1.1.1), `sicr_fuellen` (leere Pools vom Nachbarjahr), `sicr_grob` (3 Klassen, s = 8). Einfache Gegner: `eine_klasse`, `quote` (Zahlungsquote je Jahr), `quote_s3` (fast eine einzige Quote).
- **Fremde Pools:** Bestand mit 80 neuen Schäden je Jahr, leere Pools gefüllt. Abweichung als Faktor auf die eigenen Zahlungen: fest 0,7 bis 1,5, zufällig lognormal mit 10, 20, 40 %, dazu Pools aus einer anderen Welt (A↔B, C und D aus A bzw. B).
- **Verfahren:** `fremd`, `fremd_faktor` (Credibility-Faktor aus den Jahresergebnissen), `fremd_voll` (volle Anpassung), `kombi` (Credibility zwischen beiden Best Estimates), `test_dann`, `misch` (Zeilen zusammengelegt), `luecken` (fremde Zeilen nur in Pools unter 10 eigenen). Angenommen ist immer τ = 20 %, auch wenn die Wahrheit anders ist.
- **Seeds:** 1 bis 40 zum Abstimmen (nur die Faustregel c), 1001 bis 1160 zur Auswertung, je Welt. Junge Unternehmen: Welten A und B, Seeds 2001 bis 2100.

## Änderungen nach dem Start

- **1. Januar 2027, 17:20 UTC,** nach 40 von 160 Seeds je Welt: zusätzlich Median des absoluten Fehlers und Anteil der Bestände mit mehr als 20 und 50 % Fehler (`sim_ausreisser.csv`). Grund: In Welt A bestimmen wenige Bestände mit sehr großem Fehler den RMSE. Hauptmaß und Regel bleiben.
- **1. Januar 2027, nach der Hauptsimulation, vor dem Lauf `sim_jung_fremd.R`:** Die Hauptsimulation zeigt, dass kurze Geschichte einen großen systematischen Fehler macht, den der Bootstrap nicht sieht. Damit bekäme der eigene Best Estimate in `kombi` zu viel Gewicht. Empfehlen würden wir dort fremde Pools allein, simuliert ist das nicht. Darum zusätzlich: Unternehmen mit 6 bis 54 Jahren Geschichte, 5 und 20 neue Schäden je Jahr, s = 13, Welten A bis D, Seeds 3001 bis 3100, Fälle `tau0.2` und `andere_welt`. Erwartung **H9**: Unter 20 Jahren Geschichte ist `fremd` im Fall `tau0.2` besser als `sicr` und `kombi`, ab 30 Jahren ist `kombi` nicht schlechter als `fremd`.
- **1. Januar 2027, nach allen Läufen:** `fremdpool_pruefen()` gibt `je_klasse` nur noch für offene Schäden aus. Alle in der Simulation benutzten Werte (Gesamtabweichung, z, Gewicht, Faktor) bleiben gleich, die Blöcke wurden darum nicht neu gerechnet.
- **Runde 1, 1. Januar 2027** (Befund: `pruefung/befund1.md`). Alles hier ist nach Sicht der Ergebnisse dazugekommen.
  - `auswertung.R` gibt zusätzlich aus: Mischen gegen eigene Pools je Welt, Standardfehler der RMSE, Verteilung der Obergrenze. Die vorhandenen CSV sind unverändert.
  - Nachträgliche Regel `kombi_still`: mischen, wenn |z| ≤ 2, sonst eigene Pools. Grund: Mischen verliert in einzelnen Welten bis zu 15 Punkte. Empfohlen ab rund 150 eigenen Schäden. Gegenprobe nur an den Seeds 1 bis 40; neue Seeds stehen aus.
  - `sim_jung_fremd.R` zieht für die Standardfehler ganze Seeds, weil der Unternehmensfaktor in allen vier Welten derselbe ist. Ein Urteil kippt: `tau0.2`, m = 20, 14 Jahre, `fremd` gegen `kombi` ist jetzt „gleich“. H9 war mit „besser“ vorhergesagt und gilt dort nicht mehr als gesichert.
  - `bestand_pruefen()` zählt für `jahre` nur offene Schäden; fehlende Werte sind jetzt ein Fehler. Die in der Simulation benutzten Werte ändern sich dadurch nicht, die Blöcke wurden nicht neu gerechnet.
  - `beispiel.R` zählt im Rückvergleich nur die Schäden der benutzten Zeilen (37 statt 41); RMSE und Mittel bleiben gleich.
- **Runde 2, 2.1.2027, 00:34 UTC, vor dem Lauf `sim_fenster.R`** (Befund: `pruefung/befund2.md`, Nr. 1). Die Gegenprobe zeigt: 20 statt 10 Kalenderjahre in den eigenen Pools verkleinern den Fehler, bei Trend vergrößern sie ihn. Darum eine Regel, festgelegt vor dem Lauf und geprüft an neuen Beständen (Seeds 6001 bis 6100): Die zehn älteren Jahre gelten als fremde Pools. Schlägt `fremdpool_pruefen()` an (|z| > 2), nur die jüngeren zehn Jahre nehmen, sonst alle zwanzig. Fälle: ohne Änderung, Trend +2, +4 und −2 % je Jahr, Sprung um 30 % vor fünf Jahren. Erwartung **H10**: (a) ohne Änderung ist die Regel von 100 bis 399 Schäden „besser“ als 10 Jahre; (b) bei Trend +2 % ist sie bei keiner Größe „schlechter“ als 10 Jahre.
  - Der erste Aufruf von `sim_fenster.R` brach ab, bevor ein Ergebnis entstand: `neuer_bestand()` legt ohne Angabe nur 10 Jahre an. Mit `years = 20` läuft es. Regel, Fälle und Seeds blieben gleich.
- **Runde 2, 2.1.2027, ab 00:38 UTC.** Alles hier kam nach Sicht der Gegenprobe (`befund2_sim.R`, Seeds ab 5001) dazu.
  - Der Korrekturfaktor ist keine Empfehlung mehr, auch nicht unter 20 Jahren Geschichte: Bei anderem Ablauf macht er das fremde Ergebnis um 5 bis 12 Punkte schlechter.
  - „Mischen nur, wenn der Test schweigt“ gilt erst ab 30 Jahren Geschichte; bei 20 Jahren war die Regel mit 20 neuen Schäden im Jahr um 1,1 bis 4,3 Punkte schlechter als immer zu mischen. Bei 54 Jahren hielt sie an neuen Seeds.
  - Die Obergrenze des Tests heißt jetzt im Text Grenze für die bisherigen Zahlungen, nicht für den Best Estimate. Der Code ist gleich geblieben, ein neuer Test zeigt den Fall.
  - Neue Skripte `auswertung2.R` und `beispiel_fenster.R`. Alle Ergebnisse aus `auswertung.R` sind unverändert.
  - `sim_fenster.R` mit 100 Seeds ist fertig, 00:49 UTC; Urteil siehe H10. Empfohlen werden 20 Jahre nur noch unter rund 100 Schäden oder bei bekannt gleicher Abwicklung. `beispiel_fenster.R` zieht andere Teilbestände als `befund2_rueck.R`; bei einem Sechzehntel sind es darum 28,9 und 31,2 statt 25,4 und 25,3 %. In beiden Ziehungen helfen 20 Jahre nicht.
- **Runde 3, 2.1.2027, 01:55 UTC** (Befund: `pruefung/befund3.md`, neue Seeds 7001 bis 7400). Alles hier kam nach Sicht der Ergebnisse dazu, eine Gegenprobe an weiteren Beständen fehlt.
  - Kurze Geschichte: Bisher waren nur die Welten A und B ausgewertet. In Welt C überschätzt sicr bei 20 Jahren um 45 %, bei 30 um 28 %. Seite 1 warnt darum bis 40 Jahre.
  - „Mischen nur, wenn der Test schweigt“ gilt erst ab rund 40 statt 30 Jahren. Bei 25 und 30 Jahren kostet die Bedingung etwa so viel, wie sie bringt.
  - Kein Rat mehr zu 20 Kalenderjahren: in den Beispieldaten an 15 von 16 Stichtagen schlechter, bei kürzerer Geschichte und beim Mischen kaum Gewinn. H10 und die Ergebnisse aus `sim_fenster.R` bleiben.
  - `R/` und `analyse/` sind unverändert, darum keine neuen Tests und keine neu gerechneten Ergebnisse.
