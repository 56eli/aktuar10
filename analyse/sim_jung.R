# Junge Unternehmen: genug Schäden, aber kurze Geschichte. Aufruf: Rscript analyse/sim_jung.R Welt Seed1 Seed2
source("R/klassen_tail.R"); source("R/mindestbestand.R"); source("analyse/welten.R"); source("analyse/quote.R")
a <- commandArgs(TRUE); ziel <- sprintf("analyse/ergebnisse/teile/jung_%s_%05d.rds", a[1], as.integer(a[2])); if (file.exists(ziel)) quit()
g <- 1.03; eot <- 50; set.seed(1); W <- neue_welt(a[1])
x <- do.call(rbind, lapply(as.integer(a[2]):as.integer(a[3]), function(seed) { set.seed(seed)
   do.call(rbind, lapply(c(20, 60), function(m) do.call(rbind, lapply(c(6, 10, 14, 20, 30, 54), function(jahre) {
      o <- neuer_bestand(W, m, cohorts = jahre); cl <- o$claims[o$claims$d < eot, ]; rc <- classes_volume(o$rows$R, 5)
      do.call(rbind, lapply(c(13, 8, 5), function(s) { p <- bestand_pruefen(o$rows, cl, rc, s, eot, g, B = 60)
         data.frame(welt = a[1], seed, m, jahre, s, schaeden = p$groesse[["schaeden"]], e = p$be / sum(cl$v) - 1, se = p$se, leer = p$leer) })) })))) }))
saveRDS(x, paste0(ziel, ".tmp")); invisible(file.rename(paste0(ziel, ".tmp"), ziel))
