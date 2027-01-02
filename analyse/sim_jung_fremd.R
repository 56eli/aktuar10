# Junge Unternehmen mit fremden Pools (Nachtrag im Plan, H9). Aufruf: Rscript analyse/sim_jung_fremd.R [Kerne]. Ausgabe sim_jung_fremd.csv, sim_jung_fremd_paare.csv
source("R/klassen_tail.R"); source("R/mindestbestand.R"); source("analyse/welten.R"); library(parallel)
a <- commandArgs(TRUE); g <- 1.03; eot <- 50; s <- 13; ANDERE <- c(A = "B", B = "A", C = "A", D = "B"); summe <- function(f, cl) sum(be_per_claim(f, cl))
set.seed(1); alle <- lapply(c(A = "A", B = "B", C = "C", D = "D"), neue_welt)
lauf <- function(welt, seed) { set.seed(seed); u <- rnorm(1)
   fremd <- lapply(list(alle[[welt]], alle[[ANDERE[[welt]]]]), function(W) { F <- neuer_bestand(W, 80); rc <- classes_volume(F$rows$R[F$rows$d <= eot], 5); list(rows = F$rows, rc = rc, fits = fremd_fits(F$rows, rc, s, eot, g, 20)) })
   do.call(rbind, lapply(c(5, 20), function(m) do.call(rbind, lapply(c(6, 10, 14, 20, 30, 54), function(jahre) {
      o <- neuer_bestand(alle[[welt]], m, cohorts = jahre); cl <- o$claims[o$claims$d < eot, ]; r <- o$rows; rc <- classes_volume(r$R[r$d <= eot], 5); p <- bestand_pruefen(r, cl, rc, s, eot, g, B = 60)
      do.call(rbind, lapply(list(list(1, exp(.2 * u - .02), "tau0.2"), list(2, 1, "andere_welt")), function(x) { f <- fremd[[x[[1]]]]; k <- x[[2]]; rk <- r; rk$Z <- k * r$Z
         t <- fremdpool_pruefen(rk, f$rows, f$rc, s, eot, g, fits = f$fits); v <- summe(f$fits[[1]], cl); sf <- sd(vapply(f$fits[-1], summe, 0, cl)) / v
         data.frame(welt, seed, m, jahre, fall = x[[3]], schaeden = p$groesse[["schaeden"]], leer = p$leer, z = t$z, t(100 * (c(sicr = p$be * k, fremd = v, kombi = be_mischen(p$be * k, p$se, v, .2, sf)$be, fremd_faktor = v * t$faktor) / (k * sum(cl$v)) - 1))) })) })))) }
w <- expand.grid(seed = 3001:3100, welt = names(alle), stringsAsFactors = FALSE)
x <- do.call(rbind, mclapply(seq_len(nrow(w)), function(i) lauf(w$welt[i], w$seed[i]), mc.cores = if (length(a)) as.integer(a[1]) else 4, mc.preschedule = FALSE)); stopifnot(nrow(x) == nrow(w) * 24)
rmse <- function(e) sqrt(mean(e^2)); V <- c("sicr", "fremd", "kombi", "fremd_faktor"); G <- split(x, x[c("jahre", "m", "fall")]); E <- "analyse/ergebnisse/"
r <- do.call(rbind, lapply(G, function(y) data.frame(y[1, c("fall", "m", "jahre")], schaeden = mean(y$schaeden), leer = mean(y$leer), alarm = 100 * mean(abs(y$z) > 2, na.rm = TRUE), t(vapply(V, function(v) rmse(y[[v]]), 0)), sicr_mittel = mean(y$sicr))))
p <- do.call(rbind, lapply(G, function(y) do.call(rbind, lapply(list(c("fremd", "sicr"), c("fremd", "kombi"), c("fremd", "fremd_faktor"), c("kombi", "sicr")), function(i) { A <- y[[i[1]]]; B <- y[[i[2]]]; d <- rmse(A) - rmse(B); set.seed(1); nach <- split(seq_len(nrow(y)), y$seed)   # ganze Seeds ziehen: der Faktor u ist in allen Welten derselbe
   se <- sd(replicate(400, { j <- unlist(sample(nach, replace = TRUE)); rmse(A[j]) - rmse(B[j]) })); data.frame(y[1, c("fall", "m", "jahre")], a = i[1], b = i[2], diff = d, se, urteil = if (abs(d) >= 1 && abs(d) >= 2 * se) if (d < 0) "besser" else "schlechter" else "gleich") }))))
write.csv(r, paste0(E, "sim_jung_fremd.csv"), row.names = FALSE); write.csv(p, paste0(E, "sim_jung_fremd_paare.csv"), row.names = FALSE); print(r, digits = 3, row.names = FALSE); print(p, digits = 3, row.names = FALSE)
