# aktuar10: Mindestbestand für sicr

> Wie groß muss ein Bestand mindestens sein, damit die sicr-Methode sinnvoll anwendbar ist? Gibt es eine Möglichkeit, das schnell für den eigenen Bestand zu prüfen?
>
> Was muss ich beachten, wenn ich fremde Pools nutze, um den eigenen Schadenbestand zu reservieren. Gibt es Prüfmechismen, die die Anwendbarkeit bestätigen?

Frage aus [aktuar3, Issue 82](https://github.com/56eli/aktuar3/issues/82) zu [sicr](https://github.com/dskowasch/sicr) 1.1.1.

**Zum Lesen: [paper/mindestbestand.pdf](paper/mindestbestand.pdf)** (Antworten auf Seite 1)

## Kurz

- **Mindestgröße:** Eine harte Schwelle gibt es nicht. In vier künstlichen Beständen brauchte sicr rund 150 verschiedene Schäden mit offener Reserve in den Pools für 20 % Fehler der Gesamtreserve und rund 600 für 10 %, je nach Bestand ein Drittel weniger oder gut doppelt so viele. Die Zahlen gelten für Pools aus 10 Kalenderjahren und lange Geschichte. Auch mit 150 Schäden lag noch jeder fünfte Bestand mehr als 20 % daneben.
- **Schnelle Prüfung:** erst die Länge der Geschichte ansehen: unter 20 Jahren eigene Pools nicht verwenden, zwischen 20 und 40 Jahren nicht allein, denn sicr kann dort stark überschätzen (in einem der vier künstlichen Bestände bei 20 Jahren um 45 %). Dann `bestand_pruefen()`: Fehler und leere Pools in Sekunden. Zu kurze Geschichte sieht die Anzeige nicht, und über 30 % ist sie selbst unzuverlässig.
- **Fremde Pools:** gleiche Definitionen, Preise und Klassen; nicht zusammenwerfen, sondern beide Ergebnisse mit `be_mischen()` gewichten. Ab rund 150 eigenen Schäden nur, wenn `fremdpool_pruefen()` nicht anschlägt (|z| ≤ 2): Passt die Abwicklung nicht, kann Mischen den Fehler verdoppeln. Das gilt ab rund 40 Jahren Geschichte; zwischen 20 und 40 Jahren immer mischen, darunter nur das fremde Ergebnis nehmen.
- **Eignung prüfen:** `fremdpool_pruefen()` findet grobe Fehler. Bestätigen kann er die Eignung selten: Die Obergrenze der Abweichung lag selbst bei genau passenden Pools mit 650 eigenen Schäden nur in gut der Hälfte der Fälle unter 20 %. Sie gilt für die bisherigen Zahlungen, nicht für den Best Estimate.

**Noch nicht stabil:** Die letzte von drei Prüfrunden hat die ersten drei Antworten noch geändert (kurze Geschichte ist schlimmer als gedacht, Testbedingung erst ab rund 40 Jahren, kein Rat mehr zu Pools aus 20 Kalenderjahren). Die Grenze von 40 Jahren ist nicht an weiteren Beständen bestätigt.

Text und Code stammen von Claude (KI); eine fachliche Prüfung durch einen Aktuar steht aus.

## Benutzen

sicr bleibt unverändert. Das Beispiel macht aus einem Zwölftel der Beispieldaten ein kleines Unternehmen und aus dem Rest die fremden Pools. Der Test in `tests/` führt genau diesen Code aus.

```r
library(sicr)
source("R/klassen_tail.R"); source("R/mindestbestand.R")          # nur base R
s <- 13; T <- 50; jahre <- 2014:2023; grenzen <- c(1, 200001, 400001, 700001, 1400001)
alle <- prepare_data(claims_data_xmpl, indices_xmpl, 400000, 1989, 2023, 3, grenzen, pool_of_annuities_xmpl)
level <- indices_xmpl$Transition_factor[indices_xmpl$Calendar_year == 2023]

set.seed(3); ids <- unique(alle$Claim_id); meine <- sample(ids, length(ids) %/% 12)
teil <- function(wahl) { e <- alle[alle$Claim_id %in% wahl, ]                                    # nur für das Beispiel: Bestand teilen
   attributes(e)[c("threshold", "index_year")] <- attributes(alle)[c("threshold", "index_year")]; e }
eigen <- teil(meine); fremd <- teil(setdiff(ids, meine))

# 1. Reicht der eigene Bestand?
zeilen <- pool_rows(eigen, jahre); offen <- current_claims(eigen, 2023, 1989)
p <- bestand_pruefen(zeilen, offen, grenzen, s, T, growth = 1.03, level = level)
p$jahre; p$groesse; p$se; p$leer                                  # Geschichte, Schäden in den Pools, Bootstrap-Fehler in %, leere Pools in %

# 2. Passen die fremden Pools?
fz <- pool_rows(fremd, jahre); fits <- fremd_fits(fz, grenzen, s, T, growth = 1.03)                # Schätzung und 50 Bootstrap-Ziehungen
t <- fremdpool_pruefen(zeilen, fz, grenzen, s, T, growth = 1.03, fits = fits)
t$abweichung; t$z; t$grenze; t$je_klasse; t$je_jahr; any(fits[[1]]$n == 0)   # zuletzt: leere fremde Pools?

# 3. Best Estimate mit fremden Pools, dann mischen
be_fremd <- vapply(fits, function(f) sum(be_per_claim(f, offen, level)), 0); be_exakt <- be_fremd[1]
be_mischen(p$be, p$se, be_exakt, tau = 0.2, se_fremd = sd(be_fremd[-1]) / be_exakt)

# dasselbe mit sicr simuliert: generate_pools() bekommt die fremden Daten, alles andere die eigenen
liste <- generate_claims_list(eigen, 1989, 2023)
pools <- generate_pools(fremd, grenzen, jahre, s, T, -Inf, Inf, pool_of_annuities_xmpl)
sim <- sicr(large_claims_list = liste, first_orig_year = 1989, last_orig_year = 2023, pools = pools, indices = indices_xmpl,
   history = generate_history_per_claim(eigen, "Cl_payment_cal", 1989, 2023), progress = FALSE, summary = FALSE, n = 1000, seed = 1)
be_sicr <- sum(sim[, , "Claim_payments"][liste$Claim_id, ])       # zu vergleichen mit be_exakt
```

`p$jahre` ist das älteste Entwicklungsjahr, in dem ein eigener Schaden noch offen war. Liegt es unter 20, ist `p$se` zu optimistisch; dann statt `be_mischen()` nur `be_exakt` nehmen (`t$faktor` nur, wenn das Unternehmen aus fachlichem Grund in allen Jahren gleich abweicht). Ab rund 40 Jahren und 150 eigenen Schäden: bei `abs(t$z) > 2` nicht mischen, sondern die Ursache suchen und bis dahin `p$be` nehmen.

`fremd_fits()` füllt leere fremde Pools mit dem nächsten Jahr, sicr zahlt dort nichts. Nur ohne leere fremde Pools stimmen `be_exakt` und `be_sicr` überein; sonst `be_exakt` verwenden.

## Nachrechnen

Aufrufe aus dem Repo-Verzeichnis, Zeiten auf 4 Kernen. Nach Änderungen an `R/` oder `analyse/sim*.R` zuerst `rm analyse/ergebnisse/teile/*`, sonst werden alte Blöcke weiterverwendet.

| Skript | Inhalt | Dauer |
|---|---|---|
| `tests/test_mindestbestand.R` | Formeln, leere Pools, Abgleich mit sicr, Codebeispiel oben | 20 s |
| `sh analyse/sim_alle.sh` | Hauptsimulation und junge Unternehmen, Blöcke nach `teile/` | rund 40 min |
| `analyse/auswertung.R` | wertet die Blöcke aus: übrige `sim_*.csv` | unter 1 min |
| `analyse/sim_jung_fremd.R` | junge Unternehmen mit fremden Pools: `sim_jung_fremd*.csv` | 4 min |
| `analyse/beispiel.R teil` und `… rueck` | Beispieldaten und Rückvergleich: `beispiel_*.csv` | wenige Minuten |
| `analyse/sim_fenster.R 6001 6100 4` | Pools aus 10 oder 20 Jahren, mit und ohne Trend: Blöcke `fenster_*` | rund 15 min |
| `pruefung/befund2_sim.R` | neue Bestände, drei Arten der Abweichung: Blöcke `r2_*`, Aufruf im Kopf des Skripts | siehe Skript |
| `analyse/auswertung2.R` | wertet `fenster_*` und `r2_*` aus: `sim_fenster*.csv`, `sim2_*.csv` | unter 1 min |
| `analyse/beispiel_fenster.R` | Rückvergleich mit 10 und 20 Jahren: `beispiel_fenster.csv` | 1 min |
| `pruefung/befund3_sim.R` | Geschichte von 20 bis 54 Jahren, 20 Kalenderjahre mit fremden Pools: `befund3_*.rds`, Aufrufe in `pruefung/befund3.md` | rund 20 min |
| `pruefung/befund3_auswertung.R`, `pruefung/befund3_rueck.R` | werten sie aus, Rückvergleich je Stichtag: `befund3_*.csv`, `befund3_rueck.txt` | je rund 1 min |
| `analyse/rauschen.R`, `analyse/satz2.R` | Zufall der Abwicklung, Zahlenprobe zu Satz 2 | je unter 2 min |
| `analyse/abbildungen.R` | Abbildungen des Papers | Sekunden |

Hypothesen, Regel und Urteile: [analyse/plan.md](analyse/plan.md).

## Verlauf

| Runde | Was dazukam | Was falsch oder zu stark war |
|---|---|---|
| Entwurf | Paper, Funktionen, Simulation | vier Erwartungen ganz oder teilweise gescheitert (H3, H5, H7, H8) |
| 1 | Mischen nur, wenn der Test schweigt; Verlust je Welt, Unsicherheit der Fehlerzahlen, Verteilung der Obergrenze; neue Tests | „Mischen ist die sichere Wahl“ (in Welt D bis zu 15 Punkte schlechter); Obergrenze unter 20 % „ab 265 Schäden“ (meist erst ab rund 650); `jahre` zählte geschlossene Schäden mit |
| 2 | neue Bestände für die Mischregel; Pools aus 20 statt 10 Jahren; zwei weitere Arten der Abweichung; Rückvergleich mit beiden Fenstern | Korrekturfaktor für junge Unternehmen (bei anderem Ablauf 5 bis 12 Punkte schlechter); „zu klein für sicr heißt zu klein für eigene Daten“; Obergrenze als Grenze für den Best Estimate; Testregel schon ab 20 Jahren Geschichte (erst ab 30); H10 zur Hälfte |
| 3 | Geschichte von 20 bis 54 Jahren in allen vier Welten; 20 Kalenderjahre mit fremden Pools; Einfluss einzelner Bestände; Rückvergleich je Stichtag | „bei 20 Jahren etwa 10 % Überschätzung“ (in Welt C 45 %); Rat zu 20 Kalenderjahren (in den Beispieldaten an 15 von 16 Stichtagen schlechter); Testbedingung ab 30 Jahren (erst ab rund 40); Obergrenze „meist ab 650 Schäden“ (nur gut die Hälfte) |

## Offene Punkte

- Die Streuung zwischen Unternehmen (τ = 20 %) ist gesetzt, nicht an echten Daten geschätzt.
- Fremde Pools wurden nur als großer, reifer Bestand simuliert. Ein ungünstigerer Gegenfall als Welt D mit anderer Abwicklung ist denkbar.
- Die Grenze von 40 Jahren Geschichte ist nachträglich gefunden; zwischen 40 und 54 Jahren ist nichts simuliert. Ob echte Bestände Welt C gleichen, wo kurze Geschichte am meisten schadet, ist offen.
- Passen die fremden Pools genau, ist ihr Ergebnis allein 1 bis 13 Punkte besser als Mischen. Vorher weiß man das nicht.
- `be_mischen()` ohne `se_fremd` lässt den Schätzfehler der fremden Pools weg; in der Simulation machte das keinen nennenswerten Unterschied.
- Rückvergleich auf dem Preisniveau 2023: Wie viel die bekannte Teuerung ausmacht, ist nicht gemessen.
- In Runde 1 nicht nachgerechnet: die Blöcke von Welt D und der jungen Unternehmen, `satz2.R`, `rauschen.R`, die Teilbestände des Beispiels und die Literatur.
- Renten, Spätschäden und Rückversicherung sind nicht untersucht.

## Quellen

- [sicr](https://github.com/dskowasch/sicr) 1.1.1 (`c0ad2ad`) mit Beispieldaten
- [aktuar7](https://github.com/56eli/aktuar7) (`090f2eb`): `R/klassen_tail.R`, `analyse/daten.R`; [aktuar8](https://github.com/56eli/aktuar8) (`228f67e`): `analyse/welten.R`, `analyse/quote.R`
- DAV (2025), Stochastische Einzelschadenreservierung; Murphy/McLennan (2006), CAS Forum
