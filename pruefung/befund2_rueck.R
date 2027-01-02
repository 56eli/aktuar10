# Runde 2, Gegenprobe Rueckvergleich: anderes Fenster, Sonderschaeden nicht im Nachhinein entfernt. Neue Ziehungen.
source("analyse/daten.R"); source("R/mindestbestand.R"); s <- 13; eot <- 50; h <- 5
L <- parse("analyse/beispiel.R"); b <- L[[length(L)]][[3]]; for (x in as.list(b)[-1]) if (is.call(x) && as.character(x[[2]])[1] %in% c("vor", "vq")) eval(x)
x <- do.call(rbind, lapply(c("ohne", "mit"), function(so) { weg <- if (so == "ohne") special else character(0); hist <- pool_rows(ecd, 1989:last, weg)
  do.call(rbind, mclapply(2003:2018, function(t) { e <- ecd[ecd$Large_since <= t, ]; cl <- current_claims(e, t); cl <- cl[cl$R >= 1 & !cl$id %in% weg, ]; z <- sum(hist$Z[hist$cal > t & hist$cal <= t + h & hist$id %in% cl$id])
    do.call(rbind, lapply(c(5, 10, 15, 20, 30), function(fe) { r <- pool_rows(e, max(1989, t - fe + 1):t, weg); id <- unique(pool_rows(e, 1989:t, weg)$id)
      do.call(rbind, lapply(1:20, function(i) { set.seed(700000 + 100 * i + t); do.call(rbind, lapply(c(1, 4, 16), function(te) { k <- sample(id, length(id) %/% te); q <- r[r$id %in% k, ]; rc <- classes_volume(q$R[q$d <= eot], 5)
         data.frame(so, fenster = fe, t, i, teil = te, n = length(unique(q$id[q$R >= 1])), verfahren = c("sicr", "eine_klasse", "quote"), e = 100 * (c(vor(sicr_be(q, rc, s, eot), cl), vor(sicr_be(q, 1, s, eot), cl), vq(q, s, cl)) / z - 1)) })) })) })) }, mc.cores = 2)) }))
saveRDS(x, paste0(commandArgs(TRUE)[1], "/rueck.rds")); a <- aggregate(cbind(e, n) ~ verfahren + fenster + teil + so, x, mean); a$rmse <- aggregate(e ~ verfahren + fenster + teil + so, x, function(e) sqrt(mean(e^2)))$e; print(a, digits = 3)
