# Runde 2: weitere Auswertungen. Aufruf: Rscript pruefung/befund2_extra.R Ordner
d <- do.call(rbind, lapply(list.files(commandArgs(TRUE)[1], "^r2_.*rds$", full.names = TRUE), readRDS)); d$e <- 100*d$e
paar <- function(x, a, b) { A <- x[x$verfahren == a, c("welt","seed","e")]; B <- x[x$verfahren == b, c("welt","seed","e")]; i <- merge(A, B, by = c("welt","seed")); S <- sort(unique(i$seed)); f <- function(k) { w <- sapply(LETTERS[1:4], function(l) { j <- i[i$welt == l, ]; j <- j[match(k, j$seed), ]; sqrt(mean(j$e.x^2, na.rm = TRUE)) - sqrt(mean(j$e.y^2, na.rm = TRUE)) }); c(mean(w), w) }; set.seed(1); b <- replicate(200, f(sample(S, replace = TRUE))); p <- f(S); round(c(diff = p[1], se = sd(b[1, ]), p[-1]), 1) }
cat("Jung: faktor minus fremd\n"); j <- d[d$jahre < 20, ]
for (f in c("tau","ablauf","reserve","andere")) { x <- j[j$fall == f, ]; cat(f, "\n"); print(t(sapply(split(x, paste(x$m, x$jahre)), paar, "faktor", "fremd"))) }
cat("Faustregel: c aus N im 10-Jahres-Fenster, Mittel der Welten-RMSE\n"); e <- d[d$jahre == 54 & d$m >= 5 & d$verfahren %in% c("sicr","sicr20","sicr54","sicr5") & d$fall %in% c("eigen","schock","trend"), ]
a <- aggregate(cbind(N, q = e^2) ~ welt + m + verfahren + fall, transform(e, q = e^2)[c("welt","m","verfahren","fall","N","e")], mean, na.rm = TRUE) 
a <- aggregate(e^2 ~ welt + m + verfahren + fall, e, mean); names(a)[5] <- "q"; n <- aggregate(N ~ welt + m, e, mean); a <- merge(a, n); print(round(tapply(a$q * a$N, a[c("verfahren","fall")], function(x) sqrt(mean(x))), 0))
cat("empf minus kombi, 20 neue Schäden je Jahr, 20 und 30 Jahre Geschichte\n")
for (f in c("tau","ablauf","reserve","andere")) { x <- d[d$fall == f & d$m == 20 & d$jahre %in% c(20, 30), ]; cat(f, "\n"); print(t(sapply(split(x, x$jahre), paar, "empf", "kombi"))) }
cat("Anzeige gegen wirklich, 54 Jahre, quadratisches Mittel\n"); x <- d[d$jahre == 54 & d$fall == "eigen" & d$verfahren == "sicr", ]; x <- x[!is.na(x$se), ]
print(round(sapply(split(x, cut(x$se, c(0,5,10,15,20,30,50,Inf))), function(y) c(n = nrow(y), angezeigt = sqrt(mean(y$se^2)), wirklich = sqrt(mean(y$e^2)))), 1))
cat("Test, passende Pools: Anteil |z|>2 je Groesse\n"); x <- d[d$jahre == 54 & d$fall == "gleich" & d$verfahren == "eigen", ]; print(round(100 * tapply(abs(x$z) > 2, x$m, mean, na.rm = TRUE)))
cat("Empfehlung gegen eigen, groesster Verlust einer Welt, alle Abweichungen\n"); x <- d[d$jahre == 54 & d$verfahren %in% c("eigen","empf","kombi"), ]
for (v in c("kombi","empf")) print(round(sapply(sort(unique(x$m)), function(m) max(sapply(c("gleich","tau","ablauf","reserve","andere"), function(f) max(paar(x[x$m == m & x$fall == f, ], v, "eigen")[3:6])))), 1))
