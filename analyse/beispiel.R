# Beispieldaten von sicr. Aufruf: Rscript analyse/beispiel.R teil|rueck. Ausgabe beispiel_*.csv
source("analyse/daten.R"); source("R/mindestbestand.R"); source("analyse/quote.R"); E <- "analyse/ergebnisse/"; was <- commandArgs(TRUE); s <- 13; eot <- 50
aus <- function(x, n) { write.csv(x, paste0(E, n, ".csv"), row.names = FALSE); cat("\n", n, "\n"); print(x, digits = 3) }
rc7 <- as.numeric(classes_optimal(rows$R, 7)); ids <- unique(c(rows$id, claims$id)); r0 <- rows[rows$d <= eot, ]
if ("teil" %in% was) {
   p <- bestand_pruefen(rows, claims, rc_vig, s, eot, growth, 400, level); aus(data.frame(t(p$groesse), offen = sum(claims$R >= 1), be = p$be / 1e6, se = p$se, leer = p$leer), "beispiel_ganz")
   # Teilbestände: 1/2 bis 1/16 der Schäden zufällig. Eigene Pools gegen die Pools aller Schäden, für dieselben offenen Schäden.
   voll <- sicr_be(rows, rc_vig, s, eot, growth)
   x <- do.call(rbind, mclapply(1:200, function(i) { set.seed(i); do.call(rbind, lapply(c(2, 4, 8, 16), function(t) { k <- sample(ids, length(ids) %/% t); r <- rows[rows$id %in% k, ]; cl <- claims[claims$id %in% k, ]
      fr <- rows[!rows$id %in% k, ]; rc <- classes_volume(r$R[r$d <= eot], 5); q <- bestand_pruefen(r, cl, rc, s, eot, growth, 60); a <- fremdpool_pruefen(r, fr, rc_vig, s, eot, growth, B = 15)
      data.frame(i, teil = t, t(q$groesse), se = q$se, leer = q$leer, e = 100 * (q$be / sum(be_per_claim(voll, cl)) - 1), z = a$z, abw = a$abweichung) })) }, mc.cores = KERNE <- 4))
   aus(do.call(rbind, lapply(split(x, x$teil), function(x) data.frame(teil = x$teil[1], schaeden = mean(x$schaeden), wirksam = mean(x$wirksam), se = mean(x$se), leer = mean(x$leer), mittel = mean(x$e), rmse = sqrt(mean(x$e^2)),
      z_sd = sd(x$z), alarm = 100 * mean(abs(x$z) > 2)))), "beispiel_teilbestaende")
}
if ("rueck" %in% was) {
   # Rückvergleich: Stichtage 2003..2018, Zahlungen der nächsten 5 Jahre aller offenen Schäden. Pools nur aus einem zufälligen Teil der Schäden,
   # und nur aus damals bekannten Zeilen. gruppe "gross"/"klein": eigenes Unternehmen hat nur Schäden mit hoher Anfangsreserve, das fremde nur solche mit niedriger.
   h <- 5; hist <- pool_rows(ecd, 1989:last, special)
   vor <- function(f, cl) { s <- length(f$trans); v <- 0; for (d0 in unique(cl$d[cl$d < eot])) { V <- numeric(nrow(f$V)); for (y in seq(min(eot, d0 + h), d0 + 1)) V <- f$pay[, y] + f$trans[[min(y, s)]] %*% V
      v <- v + sum(V[.klasse(cl$R[cl$d == d0], f$reserve_classes)]) }; v }
   vq <- function(r, s, cl) { f <- sicr_be(r, 1, s, eot); k <- r$R >= 1; y <- pmin(r$d, s); v <- 0      # Quote je Reserve, h Jahre
      p <- q <- numeric(s); for (j in 2:s) { i <- k & y == j & r$d <= eot; if (any(i)) { p[j] <- sum(r$Z[i] / tail_f(r$d[i], s, eot)) / sum(r$R[i]); q[j] <- sum(r$X[i]) / sum(r$R[i]) } else q[j] <- 1 }
      for (d0 in unique(cl$d[cl$d < eot])) { a <- 0; for (y in seq(min(eot, d0 + h), d0 + 1)) a <- p[min(y, s)] * tail_f(y, s, eot) + q[min(y, s)] * a; v <- v + a * sum(cl$R[cl$d == d0]) }; v }
   x <- do.call(rbind, mclapply(2003:2018, function(t) { e <- ecd[ecd$Large_since <= t, ]; r <- pool_rows(e, (t - 9):t, special); cl <- current_claims(e, t); cl <- cl[cl$R >= 1 & !cl$id %in% special, ]
      z <- hist[hist$cal > t & hist$cal <= t + h & hist$id %in% cl$id, ]; id <- unique(r$id); a <- r[order(r$d), ]; a <- a[!duplicated(a$id), ]; hoch <- a$id[a$R >= median(a$R)]
      do.call(rbind, lapply(1:30, function(i) { set.seed(1000 * i + t); do.call(rbind, lapply(c(1, 2, 4, 8, 16), function(te) {
         k <- sample(id, length(id) %/% te); q <- r[r$id %in% k, ]; rc <- classes_volume(q$R[q$d <= eot], 5)
         ns <- length(unique(q$id[q$R >= 1 & q$d <= eot])); y <- data.frame(lage = "zufall", schaeden = ns, verfahren = c("sicr", "sicr_grob", "eine_klasse", "quote", "quote_s3"), v = c(vor(sicr_be(q, rc, s, eot), cl), vor(sicr_be(q, classes_volume(q$R[q$d <= eot], 3), 8, eot), cl), vor(sicr_be(q, 1, s, eot), cl), vq(q, s, cl), vq(q, 3, cl)) / sum(z$Z) - 1)
         if (te > 1) { te2 <- te / 2; k <- sample(hoch, length(hoch) %/% te2); q <- r[r$id %in% k, ]; fr <- r[!r$id %in% hoch, ]; ch <- cl[!cl$id %in% setdiff(a$id, hoch), ]; zi <- sum(z$Z[z$id %in% ch$id])
            rc <- classes_volume(q$R[q$d <= eot], 5); rf <- classes_volume(fr$R[fr$d <= eot], 5); ei <- vor(sicr_be(q, rc, s, eot), ch); ff <- fremd_fits(fr, rf, s, eot, 1, 15); f <- vapply(ff, vor, 0, ch)
            b <- vapply(1:40, function(j) vor(sicr_be(q, rc, s, eot, 1, claim_weights(q)), ch), 0); m <- be_mischen(ei, 100 * sd(b) / ei, f[1], .2, sd(f[-1]) / f[1]); an <- fremdpool_pruefen(q, fr, rf, s, eot, 1, fits = ff)
            y <- rbind(y, data.frame(lage = "hohe Reserven", schaeden = length(unique(q$id[q$R >= 1 & q$d <= eot])), verfahren = c("eigen", "fremd", "kombi", "z"), v = c(c(ei, f[1], m$be) / zi - 1, an$z))) }
         data.frame(t, i, teil = te, y) })) })) }, mc.cores = 4))
   a <- aggregate(v ~ teil + lage + verfahren, x, function(v) c(mittel = 100 * mean(v), rmse = 100 * sqrt(mean(v^2)))); a <- data.frame(a[1:3], a$v); n <- aggregate(schaeden ~ teil + lage, x, mean); a <- merge(a, n)
   i <- a$verfahren == "z"; zz <- x[x$verfahren == "z", ]; al <- aggregate(v ~ teil, zz, function(v) 100 * mean(abs(v) > 2)); names(al)[2] <- "alarm"
   aus(a[!i, ][order(a$lage[!i], a$teil[!i], a$verfahren[!i]), ], "beispiel_rueckvergleich"); aus(al, "beispiel_rueck_alarm")
   b <- x[x$verfahren != "z", ]; aus(aggregate(v ~ teil + lage + verfahren, aggregate(v ~ t + teil + lage + verfahren, b, mean), function(v) 100 * sd(v)), "beispiel_rueck_stichtage")
}
