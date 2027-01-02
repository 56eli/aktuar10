# Runde 2, Gegenprobe. Aufruf aus dem Repo: Rscript befund2_sim.R Ausgabeordner SeedVon SeedBis Kerne. Neue Seeds ab 5001. Regel wie im Paper, vorher festgelegt:
# empf = mischen, wenn N < 150 oder |z| <= 2, sonst eigene Pools.
# Faelle fuer fremde Pools (je Unternehmen und Welt eigenes u):
#   tau    Zahlungen mal exp(.2u - .02)                         (Modell, das der Korrekturfaktor genau trifft)
#   ablauf Zahlungen bis Jahr 8 mal exp(.2u), danach mal exp(-.2u)
#   reserve gleiche Zahlungen, eigene Einzelreserven mal exp(.2u - .02)
#   andere  fremde Pools aus anderer Welt;  gleich = passend
# Stoerungen fuer eigene Pools: schock = Kalenderjahresfaktor (sd 15 %) auf Zahlungen, trend = Zahlungen stiegen 2 % p.a. staerker als der Index
source("R/klassen_tail.R"); source("R/mindestbestand.R"); source("analyse/welten.R"); source("analyse/quote.R"); library(parallel)
a <- commandArgs(TRUE); dir <- a[1]; S <- as.integer(a[2]):as.integer(a[3]); g <- 1.03; eot <- 50; s <- 13; AND <- c(A = "B", B = "A", C = "A", D = "B")
summe <- function(f, cl) sum(be_per_claim(f, cl)); vol <- function(r, K) classes_volume(r$R[r$d <= eot], K)
quo <- function(r, s, cl) { q <- quote_be(r, s, eot, g); sum(cl$R * q[cl$d]) }
set.seed(1); alle <- lapply(c(A = "A", B = "B", C = "C", D = "D"), neue_welt)
frueh <- lapply(alle, function(W) { p <- W$pay; W$pay <- function(d, R) p(d, R) * (d <= 8); W$u <- wahrheit(W); W })   # Wert nur der Zahlungen bis Jahr 8
ein <- function(welt, seed) { set.seed(seed * 10 + match(welt, LETTERS)); W <- alle[[welt]]; u <- rnorm(1)
   fremd <- lapply(list(W, alle[[AND[[welt]]]]), function(w) { F <- neuer_bestand(w, 80); rc <- vol(F$rows, 5); list(rc = rc, rows = F$rows, fits = fremd_fits(F$rows, rc, s, eot, g, 20)) })
   G <- rbind(expand.grid(m = c(1, 2, 3, 5, 8, 12, 20, 40), jahre = 54), expand.grid(m = c(5, 20), jahre = c(6, 10, 14, 20, 30)))
   do.call(rbind, lapply(seq_len(nrow(G)), function(i) { m <- G$m[i]; jahre <- G$jahre[i]
      o <- neuer_bestand(W, m, years = 54, cohorts = jahre); cl <- o$claims[o$claims$d < eot, ]; lang <- o$rows; if (!nrow(cl)) return(NULL); r <- lang[lang$cal > -10, ]
      wahr <- sum(cl$v); vf <- sum(wahrer_wert(frueh[[welt]], cl$d, cl$R)); rc <- vol(r, 5); p <- bestand_pruefen(r, cl, rc, s, eot, g, B = 60); N <- p$groesse[["schaeden"]]
      Z <- function(fall, v, n = names(v), z = NA, grenze = NA) data.frame(welt, seed, m, jahre, N, se = p$se, fall, z, grenze, verfahren = n, e = unname(v) - 1, row.names = NULL)
      eig <- function(l, w) { r <- l[l$cal > -10, ]; r20 <- l[l$cal > -20, ]; c(sicr = summe(sicr_be(r, vol(r, 5), s, eot, g), cl), eine_klasse = summe(sicr_be(r, 1, s, eot, g), cl), quote = quo(r, s, cl),
         sicr5 = { q <- l[l$cal > -5, ]; summe(sicr_be(q, vol(q, 5), s, eot, g), cl) }, sicr20 = summe(sicr_be(r20, vol(r20, 5), s, eot, g), cl), sicr54 = summe(sicr_be(l, vol(l, 5), s, eot, g), cl),
         eine20 = summe(sicr_be(r20, 1, s, eot, g), cl), eine54 = summe(sicr_be(l, 1, s, eot, g), cl), einzelreserve = sum(cl$R)) / w }
      aus <- Z("eigen", eig(lang, wahr)); gr <- bestandsgroesse(lang[lang$cal > -20, ], eot)[[1]]; aus$N20 <- gr; aus$N54 <- bestandsgroesse(lang, eot)[[1]]; aus$N5 <- bestandsgroesse(lang[lang$cal > -5, ], eot)[[1]]
      if (jahre == 54) { l <- lang; sh <- exp(rnorm(54, 0, .15) - .15^2 / 2); l$Z <- l$Z * sh[1 - l$cal]; aus <- rbind(aus, cbind(Z("schock", eig(l, wahr)), N20 = gr, N54 = NA, N5 = NA))
         l <- lang; l$Z <- l$Z * 1.02^l$cal; aus <- rbind(aus, cbind(Z("trend", eig(l, wahr)), N20 = gr, N54 = NA, N5 = NA)) }
      fa <- list(gleich = list(1, 1, 1, 1), tau = list(1, exp(.2 * u - .02), exp(.2 * u - .02), 1), ablauf = list(1, exp(.2 * u), exp(-.2 * u), 1), reserve = list(1, 1, 1, exp(.2 * u - .02)), andere = list(2, 1, 1, 1))
      aus <- rbind(aus, do.call(rbind, lapply(names(fa), function(n) { x <- fa[[n]]; f <- fremd[[x[[1]]]]; k <- r; k$Z <- k$Z * ifelse(k$d <= 8, x[[2]], x[[3]]); k$R <- k$R * x[[4]]; k$X <- k$X * x[[4]]
         c2 <- cl; c2$R <- cl$R * x[[4]]; w <- x[[2]] * vf + x[[3]] * (wahr - vf); ei <- summe(sicr_be(k, rc * c(1, rep(x[[4]], length(rc) - 1)), s, eot, g), c2)
         t <- fremdpool_pruefen(k, f$rows, f$rc, s, eot, g, fits = f$fits); v <- summe(f$fits[[1]], c2); sf <- sd(vapply(f$fits[-1], summe, 0, c2)) / v
         km <- be_mischen(ei, p$se, v, .2, sf)$be; kf <- be_mischen(ei, p$se, v * t$faktor, .2, sf)$be; laut <- isTRUE(abs(t$z) > 2)
         cbind(Z(n, c(eigen = ei, fremd = v, faktor = v * t$faktor, kombi = km, still = if (laut) ei else km, empf = if (laut && N >= 150) ei else km) / w, z = t$z, grenze = t$grenze), N20 = gr, N54 = NA, N5 = NA) })))
      aus })) }
for (b in split(S, ceiling(seq_along(S) / 5))) { z <- sprintf("%s/r2_%05d.rds", dir, b[1]); if (file.exists(z)) next
   j <- expand.grid(seed = b, welt = names(alle), stringsAsFactors = FALSE); x <- mclapply(seq_len(nrow(j)), function(i) ein(j$welt[i], j$seed[i]), mc.cores = as.integer(a[4]), mc.preschedule = FALSE)
   stopifnot(all(vapply(x, is.data.frame, NA))); saveRDS(do.call(rbind, x), paste0(z, ".tmp")); file.rename(paste0(z, ".tmp"), z) }
