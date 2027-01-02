# Runde 2: Rückvergleich mit 10, 20 Jahren und der Fensterregel aus plan.md. Dieselben Stichtage, Schäden und Teilbestände für alle drei. Ausgabe beispiel_fenster.csv
source("analyse/daten.R"); source("R/mindestbestand.R"); library(parallel); s <- 13; eot <- 50; h <- 5; g <- 1.03; hist <- pool_rows(ecd, 1989:last, special)
# Zahlung der nächsten h Jahre, aus analyse/beispiel.R übernommen
L <- parse("analyse/beispiel.R"); b <- L[[length(L)]][[3]]; for (x in as.list(b)[-1]) if (is.call(x) && as.character(x[[2]])[1] == "vor") eval(x)
x <- do.call(rbind, mclapply(2003:2018, function(t) { e <- ecd[ecd$Large_since <= t, ]; cl <- current_claims(e, t); cl <- cl[cl$R >= 1 & !cl$id %in% special, ]; z <- sum(hist$Z[hist$cal > t & hist$cal <= t + h & hist$id %in% cl$id])
   alle <- pool_rows(e, 1989:t, special); id <- unique(alle$id)
   do.call(rbind, lapply(1:20, function(i) { set.seed(800000 + 100 * i + t); do.call(rbind, lapply(c(1, 4, 16), function(te) { q <- alle[alle$id %in% sample(id, length(id) %/% te) & alle$cal > t - 20, ]; jung <- q[q$cal > t - 10, ]; alt <- q[q$cal <= t - 10, ]
      be <- function(r) 100 * (vor(sicr_be(r, classes_volume(r$R[r$d <= eot], 5), s, eot), cl) / z - 1)
      w <- tryCatch(fremdpool_pruefen(jung, alt, classes_volume(alt$R[alt$d <= eot], 5), s, eot, g, B = 20)$z, error = function(e) NA_real_)
      data.frame(t, i, teil = te, n = length(unique(jung$id[jung$R >= 1])), z = w, j10 = be(jung), j20 = be(q), regel = if (isTRUE(abs(w) > 2)) be(jung) else be(q)) })) })) }, mc.cores = 4)); stopifnot(is.data.frame(x))
a <- do.call(rbind, lapply(split(x, x$teil), function(y) data.frame(teil = y$teil[1], n = mean(y$n), alarm = 100 * mean(abs(y$z) > 2, na.rm = TRUE), rmse = t(sqrt(colMeans(y[c("j10", "j20", "regel")]^2))), mittel = t(colMeans(y[c("j10", "j20", "regel")])))))
write.csv(a, "analyse/ergebnisse/beispiel_fenster.csv", row.names = FALSE); print(a, digits = 3)
