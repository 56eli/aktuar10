# Hauptsimulation. Aufruf: Rscript analyse/sim.R Welt ersterSeed letzterSeed. Ein Block = eine Datei in analyse/ergebnisse/teile.
# Eine Zeile je Bestand und Verfahren: e = relativer Fehler der Summe gegen den wahren Best Estimate. Plan: analyse/plan.md
source("R/klassen_tail.R"); source("R/mindestbestand.R"); source("analyse/welten.R"); source("analyse/quote.R")
a <- commandArgs(TRUE); welt <- a[1]; seeds <- as.integer(a[2]):as.integer(a[3]); ziel <- sprintf("analyse/ergebnisse/teile/%s_%05d.rds", welt, seeds[1])
if (file.exists(ziel)) quit()
g <- 1.03; eot <- 50; s <- 13; GR <- c(1, 2, 3, 5, 8, 12, 20, 40, 80); ANDERE <- c(A = "B", B = "A", C = "A", D = "B")
set.seed(1); W <- neue_welt(welt); W2 <- neue_welt(ANDERE[[welt]])
summe <- function(f, cl) sum(be_per_claim(f, cl))
quote <- function(r, s, cl) { q <- quote_be(r, s, eot, g); i <- cl$d < eot; sum(cl$R[i] * q[cl$d[i]]) }
luecken <- function(r, fr, rc, n) { z <- function(x) paste(.klasse(x$R, rc), pmin(x$d, s)); t <- table(z(r)); dick <- names(t)[t >= n]
   fr$id <- -fr$id; rbind(r[z(r) %in% dick, ], fr[!z(fr) %in% dick, ]) }
lauf <- function(seed) {
   set.seed(seed); F1 <- neuer_bestand(W, 80); F2 <- neuer_bestand(W2, 80); u <- rnorm(1); aus <- list(); pr <- list()
   fremd <- lapply(list(F1, F2), function(F) { rc <- classes_volume(F$rows$R[F$rows$d <= eot], 5); list(rows = F$rows, rc = rc, fits = fremd_fits(F$rows, rc, s, eot, g, 20)) })
   for (m in GR) {
      o <- neuer_bestand(W, m); cl <- o$claims; cl <- cl[cl$d < eot, ]; r <- o$rows; wahr <- sum(cl$v); R <- r$R[r$d <= eot]
      rc5 <- classes_volume(R, 5); rc3 <- classes_volume(R, 3); p <- bestand_pruefen(r, cl, rc5, s, eot, g, B = 60)
      e <- c(sicr = p$be, sicr_fuellen = summe(sicr_be(r, rc5, s, eot, g, fill = TRUE), cl), sicr_grob = summe(sicr_be(r, rc3, 8, eot, g), cl),
             eine_klasse = summe(sicr_be(r, 1, s, eot, g), cl), quote = quote(r, s, cl), quote_s3 = quote(r, 3, cl)) / wahr - 1
      pr[[length(pr) + 1]] <- data.frame(welt, seed, m, t(p$groesse), offen = nrow(cl), se = p$se, leer = p$leer, n_leer = nrow(p$leere_pools), e = e[["sicr"]])
      # fremde Pools: Zahlungen des eigenen Bestands mal k. Gleiche Welt: k = 1 (gleich), feste Abweichungen, zufällige (tau); andere Welt: k = 1
      faelle <- c(list(list(1, 1, "gleich")), lapply(c(.7, .8, .9, 1.1, 1.2, 1.3, 1.5), function(k) list(1, k, paste0("fest", k))),
                  lapply(c(.1, .2, .4), function(t) list(1, exp(t * u - t^2 / 2), paste0("tau", t))), list(list(2, 1, "andere_welt")))
      fr <- do.call(rbind, lapply(faelle, function(x) { f <- fremd[[x[[1]]]]; k <- x[[2]]; rk <- r; rk$Z <- k * r$Z; w <- k * wahr
         t <- fremdpool_pruefen(rk, f$rows, f$rc, s, eot, g, fits = f$fits); v <- summe(f$fits[[1]], cl)
         voll <- !startsWith(x[[3]], "fest") || k %in% c(.8, 1.2)
         fm <- f$rows; fm$id <- -fm$id
         sf <- sd(vapply(f$fits[-1], summe, 0, cl)) / v; mi <- be_mischen(p$be * k, p$se, v, .2, sf)
         y <- c(fremd = v, kombi = mi$be, fremd_faktor = v * t$faktor, fremd_voll = v * (1 + t$abweichung / 100), test_dann = if (isTRUE(abs(t$z) > 2)) e[["sicr"]] * w + w else v,
                misch = if (voll) summe(sicr_be(rbind(rk, fm), f$rc, s, eot, g, fill = TRUE), cl) else NA,
                luecken = if (voll) summe(sicr_be(luecken(rk, f$rows, f$rc, 10), f$rc, s, eot, g, fill = TRUE), cl) else NA) / w - 1
         data.frame(fall = x[[3]], verfahren = names(y), e = y, k, z = t$z, abw = t$abweichung, se = t$se, gewicht = t$gewicht, row.names = NULL) }))
      aus[[length(aus) + 1]] <- data.frame(welt, seed, m, rbind(data.frame(fall = "eigen", verfahren = names(e), e = e, k = 1, z = NA, abw = NA, se = NA, gewicht = NA, row.names = NULL), fr))
   }
   list(do.call(rbind, aus), do.call(rbind, pr))
}
x <- lapply(seeds, lauf); saveRDS(list(fehler = do.call(rbind, lapply(x, `[[`, 1)), pruefung = do.call(rbind, lapply(x, `[[`, 2))), paste0(ziel, ".tmp")); file.rename(paste0(ziel, ".tmp"), ziel)
