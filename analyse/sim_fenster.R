# Zeitfenster der eigenen Pools: 10 oder 20 Kalenderjahre, oder 20 nur, wenn die aelteren zehn Jahre zu den juengeren passen (Regel: plan.md, Runde 2).
# Aufruf: Rscript analyse/sim_fenster.R SeedVon SeedBis [Kerne]. Bloecke nach analyse/ergebnisse/teile/fenster_*.rds
# Faelle: eigen = ohne Aenderung; trend: Zahlungen stiegen je Jahr 2 oder 4 % staerker bzw. 2 % schwaecher als der Index; sprung = seit fuenf Jahren 30 % hoehere Zahlungen.
# Die Wahrheit ist immer das heutige Niveau.
source("R/klassen_tail.R"); source("R/mindestbestand.R"); source("analyse/welten.R"); library(parallel)
a <- commandArgs(TRUE); S <- as.integer(a[1]):as.integer(a[2]); K <- if (length(a) > 2) as.integer(a[3]) else 4L; g <- 1.03; eot <- 50; s <- 13
set.seed(1); alle <- lapply(c(A = "A", B = "B", C = "C", D = "D"), neue_welt)
faelle <- list(eigen = function(cal) 1, trend_2 = function(cal) 1.02^cal, trend_4 = function(cal) 1.04^cal, trend_minus2 = function(cal) .98^cal, sprung = function(cal) ifelse(cal > -5, 1, 1 / 1.3))
be <- function(r, cl) sum(be_per_claim(sicr_be(r, classes_volume(r$R[r$d <= eot], 5), s, eot, g), cl))
ein <- function(welt, seed) { set.seed(seed * 10 + match(welt, LETTERS))
   do.call(rbind, lapply(c(1, 2, 3, 5, 8, 12, 20, 40), function(m) { o <- neuer_bestand(alle[[welt]], m, years = 20); cl <- o$claims[o$claims$d < eot, ]; if (!nrow(cl)) return(NULL); wahr <- sum(cl$v)
      do.call(rbind, lapply(names(faelle), function(f) { l <- o$rows[o$rows$cal > -20, ]; l$Z <- l$Z * faelle[[f]](l$cal); jung <- l[l$cal > -10, ]; alt <- l[l$cal <= -10, ]
         z <- tryCatch(fremdpool_pruefen(jung, alt, classes_volume(alt$R[alt$d <= eot], 5), s, eot, g, B = 20)$z, error = function(e) NA_real_)
         e10 <- be(jung, cl) / wahr - 1; e20 <- be(l, cl) / wahr - 1
         data.frame(welt, seed, m, fall = f, N = bestandsgroesse(jung, eot)[[1]], N20 = bestandsgroesse(l, eot)[[1]], z, j10 = e10, j20 = e20, regel = if (isTRUE(abs(z) > 2)) e10 else e20, row.names = NULL) })) })) }
for (b in split(S, ceiling(seq_along(S) / 5))) { z <- sprintf("analyse/ergebnisse/teile/fenster_%05d.rds", b[1]); if (file.exists(z)) next
   j <- expand.grid(seed = b, welt = names(alle), stringsAsFactors = FALSE); x <- mclapply(seq_len(nrow(j)), function(i) ein(j$welt[i], j$seed[i]), mc.cores = K, mc.preschedule = FALSE)
   stopifnot(all(vapply(x, is.data.frame, NA))); saveRDS(do.call(rbind, x), paste0(z, ".tmp")); file.rename(paste0(z, ".tmp"), z) }
