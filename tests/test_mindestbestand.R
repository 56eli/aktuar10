# Aufruf aus dem Repo-Verzeichnis: Rscript tests/test_mindestbestand.R. Mit SICR_TEST=pflicht ist ein fehlendes sicr ein Fehler.
source("R/klassen_tail.R"); source("R/mindestbestand.R"); source("analyse/welten.R")
KERNE <- if (.Platform$OS.type == "windows") 1L else max(1L, min(4L, parallel::detectCores()))
ok <- function(x, text) { if (!isTRUE(x)) stop("FEHLER: ", text, call. = FALSE); cat("ok:", text, "\n") }
s <- 13; eot <- 50; g <- 1.03; rc <- c(1, 2e5, 4e5, 7e5, 1.4e6)
set.seed(1); W <- neue_welt("A"); o <- neuer_bestand(W, 4); f <- neuer_bestand(W, 40)

# 1. Größe von Hand
q <- data.frame(id = c(1, 1, 2, 3), d = c(2, 3, 2, 2), R = c(100, 100, 200, 0), Z = 0, X = c(100, 0, 0, 0))
ok(all.equal(bestandsgroesse(q), c(schaeden = 2, wirksam = 2, zeilen = 3)), "Größe: zwei gleich schwere Schäden zählen als zwei")
q$R[3] <- 400; ok(all.equal(bestandsgroesse(q)[["wirksam"]], 600^2 / (200^2 + 400^2)), "wirksame Zahl von Hand: 1,8")

# 2. Besuche: Zahlungen mal Besuche = Best Estimate (ohne Inflation), unabhängiger Rechenweg vorwärts statt rückwärts
b1 <- sicr_be(o$rows, rc, s, eot); ok(all.equal(sum(besuche(b1, o$claims) * b1$pay), sum(be_per_claim(b1, o$claims))), "vorwärts = rückwärts")

# 3. Satz 1: Differenz zweier Best Estimates = Besuche mal mittleres Jahresergebnis, auch mit leeren Pools
zerlegung <- function(eigen, fremd, claims, growth, soll_leer) {
   fe <- sicr_be(eigen, rc, s, eot, growth); ff <- sicr_be(fremd, rc, s, eot, growth, fill = TRUE); K <- length(rc) + 1
   # Besuche, abgezinst bzw. aufgezinst vom Startjahr aus: je Startjahr getrennt
   sum(vapply(unique(claims$d[claims$d < eot]), function(d0) { q <- besuche(fe, claims[claims$d == d0, ]); x <- 0
      for (y in (d0 + 1):eot) for (k in 1:K) if (q[k, y] > 0) { j <- min(y, s)
         # mittleres Jahresergebnis der eigenen Zeilen, bewertet im Jahr y; Tailzahlungen auf das Jahr y umgerechnet
         z <- eigen[.klasse(eigen$R, rc) == k & pmin(eigen$d, s) == j & eigen$d <= eot, ]
         D <- if (nrow(z)) mean(growth * (z$Z / tail_f(z$d, s, eot) * tail_f(y, s, eot) + ff$V[cbind(.klasse(z$X, rc), y)])) else growth * ff$V[k, y]
         x <- x + growth^(y - d0 - 1) * q[k, y] * (D - ff$V[k, y - 1]) }
      x }, 0))
}
for (gr in c(1, g)) { d <- sum(be_per_claim(sicr_be(o$rows, rc, s, eot, gr), o$claims)) - sum(be_per_claim(sicr_be(f$rows, rc, s, eot, gr, fill = TRUE), o$claims))
   ok(abs(zerlegung(o$rows, f$rows, o$claims, gr) - d) < 1e-8 * abs(d), paste("Satz 1, Inflation", gr)) }
ok(any(sicr_be(o$rows, rc, s, eot)$n == 0), "  dabei gab es leere Pools")

# 4. leere Pools: von Hand. Jahr 3 fehlt, der Schaden bleibt stehen und wird im Jahr 4 mit 7 bezahlt und geschlossen
q <- data.frame(id = 1:2, d = c(2, 4), R = 1000, Z = c(10, 7), X = c(1000, 0)); cl <- data.frame(id = 9, d = 1, R = 1000)
p <- bestand_pruefen(q, cl, 1, 5, 6, B = 2); ok(all.equal(p$be, 17) && all.equal(p$leer, 100 / 3) && identical(p$leere_pools$Jahr, 3L), "ein leerer Pool von drei Schadenjahren")

# 5. Passende fremde Pools: eigene = fremde Zeilen ergibt vor dem Tail genau null; Zahlungen mal 1,3 ergibt 30 %
v <- f$rows[f$rows$d < s, ]
a <- fremdpool_pruefen(v, f$rows, rc, s, eot, g, B = 0); ok(abs(a$abweichung) < 1e-8 && nrow(a$je_klasse) == 5 && all(abs(a$je_klasse$abweichung) < 1e-8), "eigene Zeilen gegen sich selbst: 0")
v$Z <- 1.3 * v$Z; a <- fremdpool_pruefen(v, f$rows, rc, s, eot, g, B = 0); ok(abs(a$abweichung - 30) < 1e-8, "eigene Zahlungen 30 % höher: 30 %")
ok(all.equal(a$faktor, 1 + a$gewicht * .3) && all.equal(a$gewicht, .04 / (.04 + (a$se / 100)^2)), "Gewicht und Faktor")

# 6. Bootstrap-Fehler: bei einer einzigen Klasse und einem Jahr gleich dem bekannten Fehler eines Mittelwerts
set.seed(2); n <- 400; q <- data.frame(id = 1:n, d = 2, R = 1000, Z = rexp(n, .01), X = 0); p <- bestand_pruefen(q, cl, 1, 3, 3, B = 2000)
ok(abs(p$se / (100 * sd(q$Z) / sqrt(n) / mean(q$Z)) - 1) < .06, "Bootstrap = sd / sqrt(n)")

# 6b. Mischen: kleinste Varianz, wenn das fremde Mittel mit tau streut; geprüft durch Ausprobieren aller Gewichte
m <- be_mischen(100, 30, 120, .2); w <- seq(0, 1, .0001); ok(abs(w[which.min(w^2 * 30^2 + (1 - w)^2 * (.2 * 120)^2)] - m$gewicht) < 1e-3 && all.equal(m$be, 120 - 20 * m$gewicht), "Credibility-Gewicht ist das beste Gewicht")

# 6c. Randfälle: ein Schaden, kurze Geschichte, nur Schäden hinter dem Tail, leere fremde Gruppe, geschlossene Schäden
e1 <- data.frame(id = 1, d = 2:4, R = 1000, Z = 10, X = 1000); p <- bestand_pruefen(e1, cl, 1, 5, 6, B = 5)
ok(is.na(p$se) && be_mischen(p$be, p$se, 100)$gewicht == 0 && p$jahre == 4, "ein einziger Schaden: Fehler unbekannt, Gewicht 0; älteste Zeile Jahr 4")
fr <- data.frame(id = 1:20, d = rep(2:6, 4), R = 1000, Z = rep(c(5, 15), 10), X = 1000)
a <- fremdpool_pruefen(e1, fr, 1, 5, 6, B = 5); ok(is.na(a$se) && a$gewicht == 0 && a$faktor == 1, "ein eigener Schaden: Faktor 1 statt NA")
ok(inherits(try(bestand_pruefen(q, data.frame(id = 9, d = 3, R = 1000), 1, 3, 3, B = 2), silent = TRUE), "try-error"), "nur Schäden am Ende des Tails: Fehlermeldung statt NaN")
e2 <- data.frame(id = 1:4, d = 2, R = c(1000, 1000, 5000, 0), Z = c(8, 12, 50, 0), X = 0)
a <- fremdpool_pruefen(e2, fr, c(1, 2000), 5, 6, B = 0)
ok(is.na(a$je_klasse$abweichung[2]) && !any(is.nan(a$je_klasse$z), is.infinite(a$je_klasse$abweichung)), "Klasse ohne fremdes Gegenstück: NA")
ok(a$je_jahr$schaeden == 3, "je Jahr zählen nur offene Schäden")

# 6d. Kernformeln von Hand nachgerechnet: Standardfehler, Obergrenze, Schätzfehler der fremden Pools, gefüllte Lücken
e3 <- data.frame(id = 1:4, d = 2, R = 1000, Z = c(8, 12, 20, 4), X = 0); a <- fremdpool_pruefen(e3, fr, 1, 5, 6, B = 0); ff <- fremd_fits(fr, 1, 5, 6, 1, 20)
D <- e3$Z - ff[[1]]$V[2, 1]; soll <- ff[[1]]$pay[2, 2]; A <- mean(D) / soll; h <- D - A * soll
ok(all.equal(a$abweichung, 100 * A) && all.equal(a$se, 100 * sqrt(4 / 3 * sum(h^2)) / (4 * soll)), "Abweichung und Standardfehler von Hand")
ok(abs((a$grenze - abs(a$abweichung)) / a$se - qnorm(.95)) < 1e-3, "Obergrenze: einseitig 95 %")
v <- var(vapply(ff[-1], function(b) (mean(e3$Z) - b$V[2, 1]) / b$pay[2, 2], 0)); b <- fremdpool_pruefen(e3, fr, 1, 5, 6, fits = ff)
ok(v > 0 && all.equal(b$se^2, a$se^2 + 1e4 * v), "Schätzfehler der fremden Pools kommt hinzu")
m <- be_mischen(100, 30, 120, .2, .15); ok(all.equal(m$gewicht, .0625 / (.0625 + .0625)), "se_fremd im Gewicht: .2^2 + .15^2 gegen (30 / 120)^2")
lu <- fr[fr$d != 3, ]; x <- fremd_fits(lu, 1, 5, 6, 1, 0)[[1]]; ok(x$n[2, 2] == 0 && x$pay[2, 3] > 0, "leerer fremder Pool wird gefüllt und bleibt erkennbar")
# Runde 1: geschlossene Schäden zählen nicht zur Geschichte; leer nur über offene Zeilen; Preisniveau kürzt sich im Fehler; NA
g1 <- data.frame(id = c(1, 2, 3, 3), d = c(2, 3, 2, 31), R = c(1000, 1000, 1000, 0), Z = c(10, 20, 10, 0), X = c(1000, 0, 0, 0)); g2 <- data.frame(id = 9, d = 1, R = 1000)
ok(bestand_pruefen(g1, g2, 1, 5, 50, B = 2)$jahre == 3, "jahre zählt nur offene Schäden")
set.seed(1); u <- bestand_pruefen(g1, g2, 1, 5, 50, B = 20); set.seed(1); v <- bestand_pruefen(g1, g2, 1, 5, 50, B = 20, level = 2)
ok(u$se > 0 && all.equal(v$be, 2 * u$be) && all.equal(v$se, u$se), "Preisniveau ändert be, nicht se")
lx <- fr[fr$d != 3, ]; e4 <- data.frame(id = 1:4, d = c(2, 2, 3, 3), R = c(1000, 1000, 1000, 0), Z = c(8, 12, 10, 0), X = 0)
ok(all.equal(fremdpool_pruefen(e4, lx, 1, 5, 6, B = 0)$leer, 100 / 3), "leer: Anteil an den offenen Poolzeilen")
# Runde 2: Die Obergrenze gilt für die bisherigen Zahlungen, nicht für den Best Estimate. Früh wie fremd, spät doppelt so hoch: kein Alarm, wahre Abweichung weit über der Obergrenze
set.seed(2); reihe <- function(ids, spaet, jahre) do.call(rbind, lapply(ids, function(i) { q <- pmax(0, rnorm(jahre, .1, .02)) * c(rep(1, 3), rep(spaet, 3))[seq_len(jahre)]; data.frame(id = i, d = seq_len(jahre) + 1, R = 1000, Z = 1000 * q, X = 1000) }))
fp <- reihe(1:400, 1, 6); ep <- reihe(1:200, 2, 3); voll <- reihe(1:400, 2, 6); cl0 <- data.frame(id = 1, d = 4, R = 1000); a <- fremdpool_pruefen(ep, fp, 1, 5, 7, B = 0)
be0 <- function(r) sum(be_per_claim(sicr_be(r, 1, 5, 7), cl0)); ok(abs(a$z) < 2 && a$grenze < 10 && 100 * (be0(voll) / be0(fp) - 1) > 30, "Obergrenze deckt späte Abweichungen nicht")
na <- function(x) { m <- try(x, silent = TRUE); inherits(m, "try-error") && grepl("fehlende Werte", m) }; g3 <- g1; g3$Z[1] <- NA; g4 <- fr; g4$R[1] <- NA
ok(na(bestand_pruefen(g3, g2, 1, 5, 50, B = 2)) && na(fremdpool_pruefen(g3, fr, 1, 5, 6, B = 2)) && na(fremd_fits(g4, 1, 5, 6)) && na(bestand_pruefen(g1, transform(g2, R = NA), 1, 5, 50, B = 2)), "NA: klare Meldung statt stummem NA")

# 7. unverändertes sicr 1.1.1
da <- requireNamespace("sicr", quietly = TRUE)
if (!da && Sys.getenv("SICR_TEST") == "pflicht") stop("sicr ist nicht installiert")
if (!da) cat("ÜBERSPRUNGEN: Abgleich mit sicr, das Paket ist nicht installiert\n")
if (da) {
   source("analyse/daten.R"); set.seed(3); alle <- current_claims(ecd, last, first); ids <- unique(ecd$Claim_id)
   klein <- sample(ids, length(ids) %/% 12); e <- ecd[ecd$Claim_id %in% klein, ]; fr <- ecd[!ecd$Claim_id %in% klein, ]
   attributes(e)[c("threshold", "index_year")] <- attributes(fr)[c("threshold", "index_year")] <- attributes(ecd)[c("threshold", "index_year")]
   l <- generate_claims_list(e, first, last); h <- generate_history_per_claim(e, "Cl_payment_cal", first, last); cl <- alle[alle$id %in% klein, ]
   rechne <- function(quelle, text) {
      p <- generate_pools(quelle, rc_vig, years, s, eot, -Inf, Inf, pool_of_annuities_xmpl)
      v <- sum(be_per_claim(sicr_be(pool_rows(quelle, years), rc_vig, s, eot, growth), cl, level))
      y <- unlist(parallel::mclapply(1:20, function(i) sum(sicr(large_claims_list = l, first_orig_year = first, last_orig_year = last, pools = p, indices = indices_xmpl,
         history = h, progress = FALSE, summary = FALSE, n = 50, seed = i)[, , "Claim_payments"][l$Claim_id, ]), mc.cores = KERNE)); stopifnot(is.numeric(y), length(y) == 20)
      z <- (mean(y) - v) / (sd(y) / sqrt(20)); cat(text, ": sicr", mean(y) / 1e6, "exakt", v / 1e6, "z =", z, "\n"); ok(abs(z) < 3, paste("sicr 1.1.1 =", text)) }
   rechne(e, "kleiner Bestand mit eigenen Pools"); ok(any(sicr_be(pool_rows(e, years), rc_vig, s, eot)$n == 0), "  dabei gab es leere Pools"); rechne(fr, "kleiner Bestand mit fremden Pools")
}
# 8. Codebeispiel aus dem README
if (da && file.exists("README.md") && any(grepl("```r", readLines("README.md"), fixed = TRUE))) {
   z <- readLines("README.md", encoding = "UTF-8"); a <- which(z == "```r")[1]; b <- a + which(z[-seq_len(a)] == "```")[1]; stopifnot(!is.na(b))
   u <- new.env(); options(warn = 2); eval(parse(text = z[(a + 1):(b - 1)], encoding = "UTF-8"), u); options(warn = 0)
   ok(abs(u$be_sicr / u$be_exakt - 1) < .05, "Codebeispiel im README: sicr mit fremden Pools = exakter Wert")
}
cat("alle Tests bestanden\n")
