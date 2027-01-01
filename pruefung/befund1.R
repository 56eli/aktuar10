# Zahlen zu Befund 1, 2 und 5 aus den vorhandenen Blöcken. Aufruf: Rscript pruefung/befund1.R
B <- lapply(list.files("analyse/ergebnisse/teile", "^[A-D]_[0-9]+\\.rds$", full.names = TRUE), readRDS)
f <- do.call(rbind, lapply(B, `[[`, 1)); f <- f[f$seed > 1000, ]; f$e <- 100 * f$e; id <- function(x) paste(x$welt, x$seed, x$m)
rmse <- function(e) sqrt(mean(e^2)); s <- f[f$verfahren == "sicr", ]; q <- do.call(rbind, lapply(B, `[[`, 2)); q <- q[q$seed > 1000, ]; n <- round(tapply(q$schaeden, q$m, mean)); set.seed(1)
se <- function(f) sd(replicate(400, f()))

cat("1. Mischen gegen eigene Pools, je Welt: RMSE eigen, gemischt, Verlust, SE\n")
k <- f[f$verfahren == "kombi", ]; k$s <- s$e[match(id(k), id(s))]
r <- do.call(rbind, lapply(split(k, k[c("m", "welt", "fall")], drop = TRUE), function(y) data.frame(y[1, c("fall", "welt", "m")], eigen = rmse(y$s), gemischt = rmse(y$e),
   verlust = rmse(y$e) - rmse(y$s), se = se(function() { j <- sample(nrow(y), replace = TRUE); rmse(y$e[j]) - rmse(y$s[j]) }))))
r <- r[order(-r$verlust), ]; print(head(r, 12), digits = 3, row.names = FALSE)
cat("größter Verlust je Fall:\n"); print(round(tapply(r$verlust, r$fall, max), 1))

cat("\n2. Anteil der passenden Bestände mit Obergrenze unter 20 %, Median der Obergrenze\n")
p <- f[f$fall == "gleich" & f$verfahren == "fremd", ]; g <- abs(p$abw) + 1.645 * p$se
print(rbind(schaeden = n, anteil = round(100 * tapply(g < 20, p$m, mean, na.rm = TRUE)), median = round(tapply(g, p$m, median, na.rm = TRUE), 1)))

cat("\n3. Monte-Carlo-Standardfehler des RMSE (sicr, eigene Pools), je Welt und gesamt\n")
t <- do.call(rbind, lapply(split(s, s$m), function(y) { h <- function(z) sprintf("%.1f (%.1f)", rmse(z), se(function() rmse(sample(z, replace = TRUE))))
   data.frame(m = y$m[1], schaeden = n[[as.character(y$m[1])]], t(tapply(y$e, y$welt, h)), alle = h(y$e)) })); print(t, row.names = FALSE)
