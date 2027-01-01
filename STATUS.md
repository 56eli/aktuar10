# STATUS: Mindestbestand für sicr

**Umfang:** mittel, rund ein bis zwei Stunden Simulation auf 4 Kernen.

## Frage (wörtlich, [aktuar3, Issue 82](https://github.com/56eli/aktuar3/issues/82) „Mindestbestand“, gestellt von dskowasch)

> Wie groß muss ein Bestand mindestens sein, damit die sicr-Methode sinnvoll anwendbar ist? Gibt es eine Möglichkeit, das schnell für den eigenen Bestand zu prüfen?
>
> Was muss ich beachten, wenn ich fremde Pools nutze, um den eigenen Schadenbestand zu reservieren. Gibt es Prüfmechismen, die die Anwendbarkeit bestätigen?
>
> Das sollte sich als Paper geschrieben sein, weil es für kleine Unternehmen elementar sein kann. Niemand möchte ewig rumprobieren, nur um dann festzustellen, dass der Bestand zu klein ist.

- **F1** Mindestgröße
- **F2** schnelle Prüfung des eigenen Bestands
- **F3** Was ist bei fremden Pools zu beachten?
- **F4** Prüfungen, die die Anwendbarkeit fremder Pools bestätigen

## Bekannt (geöffnet und gelesen)

- DAV-Ergebnisbericht 2025, 3.2.4: „Eine zu kleine Datenbasis kann dazu führen, dass die Methode nicht sinnvoll anwendbar ist.“ Abhilfe: früherer Tail, gröbere Klassen, sonst externe Pools, „wobei die Anwendbarkeit genau geprüft werden sollte“. Keine Zahl, kein Prüfverfahren.
- Murphy/McLennan 2006, 3.2: „reasonable results with as few as 200 individual large claims“, älteste Jahre bis zu zehn Jahre abgewickelt. Ohne Beleg im Text.
- sicr 1.1.1 (`c0ad2ad`): leerer Pool → Ersatzzeile mit Zahlung 0 und gleicher Klasse (`generate_pools.R`); Vignette: „Alternatively an external pool may be imported here.“
- aktuar7 (`090f2eb`): `sicr_be()` rechnet den Erwartungswert ohne Simulation; oberste Klasse im Tail mindestens 5 Schäden. aktuar8 (`228f67e`): künstliche Welten mit bekannter Wahrheit, 20 neue Großschäden je Jahr entsprechen den Beispieldaten.

## Entschieden

- **Repository:** aktuar10 statt eines neuen. Es war leer, und die Sitzung darf nur hierhin pushen (Branch `pc1/inspiring-gauss-6h8f42`).
- **Umfang:** bekannte Großschäden, Brutto-Zahlungen. Keine Renten, Rückversicherung, IBNR-Anzahl; steht unter Grenzen.
- **Größe** wird in Schäden gemessen, nicht in Beitrag: verschiedene Schäden mit offener Reserve in den Pools.
- **Maß:** Fehler der Summe gegen den wahren Best Estimate.

## Phasen

- [x] Vorarbeiten lesen, R und sicr einrichten
- [x] Theorie und Funktionen, Tests
- [x] `analyse/plan.md`, danach Hauptsimulation
- [x] Beispieldaten und Rückvergleich
- [x] Paper, README, Workflows
- [x] [Draft-PR](https://github.com/56eli/aktuar10/pull/2), Review beantwortet, CI
- [x] Runde 1: Zahlen und Code (`pruefung/befund1.md`)

**Nächster Schritt:** Runde 2 mit `/aktuar-resume https://github.com/56eli/aktuar10/pull/2` in einer neuen Sitzung. Aus Runde 1 offen: Die Regel „mischen nur, wenn der Test schweigt“ an neuen Seeds prüfen. Das PDF ist lokal aus derselben Quelle gebaut; das Artefakt `paper` der CI war aus der Sitzung nicht ladbar.

**Vorläufige Antwort:** keine harte Schwelle; rund 150 Schäden in den Pools für 20 % Fehler, rund 600 für 10 %, dazu mindestens 20 Jahre Geschichte. Kleinere Bestände: eigenes und fremdes Ergebnis nach Genauigkeit mischen (ab rund 150 eigenen Schäden nur, wenn der Test nicht anschlägt), bei kurzer Geschichte nur fremde Pools mal Faktor.

## Ausgeschieden

- Einfachere Verfahren für kleine Bestände: bei keiner Größe in allen Welten besser.
- Leere Pools mit dem Nachbarjahr füllen: kein Gewinn.
- Früherer Tail für junge Unternehmen: bei 6 bis 10 Jahren große Überschätzung.
- Eigene und fremde Zeilen zusammenlegen, nur Lücken füllen, den Test entscheiden lassen: meist schlechter als Mischen.

## Einrichten

Wie in `aktuar/SKILL.md`, Abschnitt Setup. openxlsx2 und sicr (`c0ad2ad`) von GitHub installieren. Aufrufe immer aus dem Repo-Verzeichnis.
