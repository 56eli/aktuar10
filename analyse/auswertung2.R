# Runde 2: wertet die neuen Bestände aus (analyse/plan.md, Runde 2). Eingaben: teile/fenster_*.rds (sim_fenster.R), teile/r2_*.rds (pruefung/befund2_sim.R), teile/fensterbsp.rds (beispiel_fenster.R)
# Werte: RMSE in %, Mittel der vier Welten. SE: Bootstrap über Seeds, gemeinsam für alle Welten. "besser": mindestens 1 Punkt und mindestens 2 SE
E <- "analyse/ergebnisse/"; options(width = 200)
aus <- function(x, n) { write.csv(x, paste0(E, n, ".csv"), row.names = FALSE); cat("\n", n, "\n"); print(x, digits = 3, row.names = FALSE) }
lies <- function(p) do.call(rbind, lapply(list.files(paste0(E, "teile"), p, full.names = TRUE), readRDS))
# x: eine Zelle in Breitform (welt, seed, Spalten mit Fehlern in %)
paar <- function(x, a, b) { S <- sort(unique(x$seed)); M <- function(v) { m <- matrix(NA, length(S), 4); m[cbind(match(x$seed, S), match(x$welt, LETTERS))] <- v^2; m }; ma <- M(x[[a]]); mb <- M(x[[b]])
  f <- function(k) { w <- sqrt(colMeans(ma[k, ], na.rm = TRUE)) - sqrt(colMeans(mb[k, ], na.rm = TRUE)); c(mean(w), max(w)) }; set.seed(1); se <- sd(replicate(400, f(sample(length(S), replace = TRUE))[1])); p <- f(seq_along(S))
  data.frame(diff = p[1], se, schlimmste_welt = p[2], urteil = if (abs(p[1]) >= 1 && abs(p[1]) >= 2 * se) if (p[1] < 0) "besser" else "schlechter" else "gleich") }
mw <- function(x, v) mean(tapply(x[[v]], x$welt, function(e) sqrt(mean(e^2))))
je <- function(x, k, fun) do.call(rbind, lapply(split(x, x[k], drop = TRUE), function(y) data.frame(y[1, k, drop = FALSE], fun(y), row.names = NULL)))
breit <- function(x, v) { k <- c("welt", "seed", "m", "jahre", "fall"); x <- x[x$verfahren %in% v, ]; w <- reshape(x[c(k, "N", "N20", "z", "grenze", "verfahren", "e")], idvar = k, timevar = "verfahren", direction = "wide", v.names = "e"); names(w) <- sub("^e\\.", "", names(w)); w }

# 1 Zeitfenster
f <- lies("^fenster_[0-9]+\\.rds$"); for (v in c("j10", "j20", "regel")) f[[v]] <- 100 * f[[v]]; cat("Bestände je Welt, Fenster:", length(unique(f$seed)), " ohne z:", mean(is.na(f$z)), "\n")
g <- je(f, c("m", "fall"), function(y) { a <- paar(y, "regel", "j10"); b <- paar(y, "regel", "j20"); data.frame(schaeden = mean(y$N), schaeden20 = mean(y$N20), j10 = mw(y, "j10"), j20 = mw(y, "j20"), regel = mw(y, "regel"), alarm = 100 * mean(abs(y$z) > 2, na.rm = TRUE),
   gegen10 = a$diff, se10 = a$se, welt10 = a$schlimmste_welt, urteil10 = a$urteil, gegen20 = b$diff, se20 = b$se, urteil20 = b$urteil) }); aus(g[order(g$fall, g$m), ], "sim_fenster")
# Konstante der Faustregel aus Zellen ab 5 neuen Schäden je Jahr, N immer im 10-Jahres-Fenster
ce <- function(x, v) { x <- x[x$m >= 5, ]; k <- split(x, x[c("m", "welt")]); sqrt(mean(vapply(k, function(y) mean(y[[v]]^2) * mean(y$N), 0))) }
aus(do.call(rbind, lapply(split(f, f$fall), function(y) data.frame(fall = y$fall[1], j10 = ce(y, "j10"), j20 = ce(y, "j20"), regel = ce(y, "regel")))), "sim_fenster_c")

# 2 Gegenprobe
d <- lies("^r2_[0-9]+\\.rds$"); d$e <- 100 * d$e; d$grenze <- as.numeric(d$grenze); w <- breit(d[!d$fall %in% c("eigen", "schock", "trend"), ], c("eigen", "fremd", "faktor", "kombi", "empf", "still")); cat("Bestände je Welt, Gegenprobe:", length(unique(d$seed)), "\n")
v6 <- function(y) data.frame(schaeden = mean(y$N), t(vapply(c("eigen", "fremd", "faktor", "kombi", "empf"), function(v) mw(y, v), 0)))
a <- w[w$jahre == 54, ]
aus(je(a, c("fall", "m"), function(y) { p <- paar(y, "empf", "eigen"); q <- paar(y, "empf", "kombi"); data.frame(v6(y), gegen_eigen = p$diff, se = p$se, welt = p$schlimmste_welt, welt_immer = paar(y, "kombi", "eigen")$schlimmste_welt, gegen_kombi = q$diff, se_kombi = q$se) }), "sim2_regel")
aus(je(w[w$jahre < 54, ], c("fall", "m", "jahre"), function(y) { p <- paar(y, "faktor", "fremd"); q <- paar(y, "still", "kombi"); data.frame(v6(y), still = mw(y, "still"), faktor_gegen_fremd = p$diff, se_faktor = p$se, urteil_faktor = p$urteil, still_gegen_kombi = q$diff, se_still = q$se, urteil_still = q$urteil) }), "sim2_jung")
aus(je(a, c("fall", "m"), function(y) { abw <- abs(100 * (1 / (1 + y$fremd / 100) - 1)); u <- y$grenze < 20; data.frame(schaeden = mean(y$N), deckt = 100 * mean(abw <= y$grenze), unter20 = 100 * mean(u), davon_ueber20 = 100 * mean(abw[u] > 20), alarm = 100 * mean(abs(y$z) > 2)) }), "sim2_obergrenze")
s <- d[d$jahre == 54 & d$fall == "eigen" & d$verfahren == "sicr", ]; aus(data.frame(c = ce(s, "e")), "sim2_faustregel")
