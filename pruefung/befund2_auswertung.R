# Runde 2: Auswertung der Gegenprobe. Aufruf: Rscript pruefung/befund2_auswertung.R Ordner
d <- do.call(rbind, lapply(list.files(commandArgs(TRUE)[1], "^r2_.*rds$", full.names = TRUE), readRDS)); d$e <- 100 * d$e; options(width = 200)
cat("Bestände je Welt:", length(unique(d$seed)), "\n")
rm2 <- function(x) sqrt(mean(x^2))
# Mittel der vier Welten-RMSE und gepaarte Differenz, SE: Bootstrap über Seeds (gemeinsam für alle Welten)
paar <- function(x, a, b) { A <- x[x$verfahren == a, ]; B <- x[x$verfahren == b, ]; i <- merge(A[c("welt", "seed", "e")], B[c("welt", "seed", "e")], by = c("welt", "seed")); S <- sort(unique(i$seed))
  M <- function(v) { m <- matrix(NA, length(S), 4); m[cbind(match(i$seed, S), match(i$welt, LETTERS))] <- v^2; m }; ma <- M(i$e.x); mb <- M(i$e.y)
  f <- function(k) { w <- sqrt(colMeans(ma[k, ], na.rm = TRUE)) - sqrt(colMeans(mb[k, ], na.rm = TRUE)); c(mean(w), w) }; set.seed(1); bs <- replicate(400, f(sample(length(S), replace = TRUE))); p <- f(seq_along(S)); round(c(diff = p[1], se = sd(bs[1, ]), ABCD = p[2:5]), 1) }
tab <- function(x, zeile) { a <- aggregate(x$e, list(z = x[[zeile]], v = x$verfahren, w = x$welt), rm2); round(tapply(a$x, a[c("z", "v")], mean), 1) }
alt <- d[d$jahre == 54, ]
cat("\n== N im 10-, 20-, 54-Jahres-Fenster\n"); print(round(aggregate(cbind(N5, N, N20, N54) ~ m, alt[alt$fall == "eigen", ], mean)))
for (f in c("eigen", "schock", "trend")) { x <- alt[alt$fall == f, ]; cat("\n== Eigene Daten,", f, ": RMSE, Mittel über Welten\n"); print(tab(x, "m")); cat("typisch (Median |e|)\n"); a <- aggregate(abs(x$e), list(z = x$m, v = x$verfahren), median); print(round(tapply(a$x, a[c("z", "v")], sum), 1)) 
  for (v in c("eine_klasse", "quote", "sicr20", "sicr54", "eine20", "eine54")) { cat("  sicr minus", v, "(plus: sicr schlechter)\n"); print(t(sapply(split(x, x$m), paar, "sicr", v))) } }
fr <- alt[alt$verfahren %in% c("eigen", "fremd", "faktor", "kombi", "still", "empf"), ]
for (f in c("gleich", "tau", "ablauf", "reserve", "andere")) { x <- fr[fr$fall == f, ]; cat("\n== Fremde Pools,", f, "\n"); print(tab(x, "m")); cat("  empf minus eigen\n"); print(t(sapply(split(x, x$m), paar, "empf", "eigen"))); cat("  empf minus kombi\n"); print(t(sapply(split(x, x$m), paar, "empf", "kombi")[1:2, ])) 
  cat("  Obergrenze überdeckt |Abweichung des BE| (Soll 95), und Anteil Obergrenze < 20\n"); y <- x[x$verfahren == "fremd", ]; y$abw <- abs(100 * (1 / (1 + y$e / 100) - 1)); print(round(sapply(split(y, y$m), function(y) c(deckt = 100 * mean(y$abw <= y$grenze), unter20 = 100 * mean(y$grenze < 20), davon_wahr_ueber20 = 100 * mean(y$abw[y$grenze < 20] > 20))), 0)) }
j <- d[d$jahre < 54 & d$verfahren %in% c("eigen", "fremd", "faktor", "kombi", "empf"), ]; j$z <- sprintf("m%02d %02d J", j$m, j$jahre)
for (f in c("tau", "ablauf", "reserve", "andere")) { x <- j[j$fall == f, ]; cat("\n== Jung,", f, "\n"); print(tab(x, "z")); cat("  faktor minus empf\n"); print(t(sapply(split(x, x$z), paar, "faktor", "empf"))) }
