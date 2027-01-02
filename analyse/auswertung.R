# Wertet die Blöcke der Hauptsimulation nach analyse/plan.md aus. Ausgabe sim_*.csv
E <- "analyse/ergebnisse/"; T <- paste0(E, "teile/")
aus <- function(x, n) { write.csv(x, paste0(E, n, ".csv"), row.names = FALSE); cat("\n", n, "\n"); print(x, digits = 3, row.names = FALSE) }
B <- lapply(list.files(T, "^[A-D]_[0-9]+\\.rds$", full.names = TRUE), readRDS)
f <- do.call(rbind, lapply(B, `[[`, 1)); p <- do.call(rbind, lapply(B, `[[`, 2)); f$e <- 100 * f$e; p$e <- 100 * p$e
ab <- p[p$seed <= 100, ]; p <- p[p$seed > 1000, ]; f <- f[f$seed > 1000, ]; rmse <- function(e) sqrt(mean(e^2))
cat("Bestände zur Auswertung je Welt:", tapply(p$seed, p$welt, function(x) length(unique(x))), " zum Abstimmen:", tapply(ab$seed, ab$welt, function(x) length(unique(x))), "\n")
je <- function(x, k, fun) do.call(rbind, lapply(split(x, x[k], drop = TRUE), function(y) data.frame(y[1, k, drop = FALSE], fun(y), row.names = NULL)))
# gepaarter Vergleich a gegen b: Differenz der RMSE, Standardfehler aus 400 Bootstrap-Ziehungen der Seeds, Urteil nach der Regel
paar <- function(a, b) { i <- is.finite(a) & is.finite(b); a <- a[i]; b <- b[i]; if (!length(a)) return(data.frame(diff = NA, se = NA, urteil = NA)); d <- rmse(a) - rmse(b); set.seed(1)
   s <- sd(replicate(400, { j <- sample(length(a), replace = TRUE); rmse(a[j]) - rmse(b[j]) })); data.frame(diff = d, se = s, urteil = if (abs(d) >= 1 && abs(d) >= 2 * s) if (d < 0) "besser" else "schlechter" else "gleich") }
breit <- function(f, fall) { x <- f[f$fall %in% c(fall, "eigen"), ]; w <- reshape(x[c("welt", "seed", "m", "verfahren", "e")], idvar = c("welt", "seed", "m"), timevar = "verfahren", direction = "wide"); names(w) <- sub("^e\\.", "", names(w)); w }

m4 <- function(y, n) sqrt(mean(vapply(split(y[[n]], y$welt), function(e) mean(e^2), 0)))   # alle Welten gleich gewichtet

# 1 Größe
g <- je(p, c("m", "welt"), function(y) data.frame(schaeden = mean(y$schaeden), wirksam = mean(y$wirksam), offen = mean(y$offen), fehler = rmse(y$e), mittel = mean(y$e), se_mittel = sd(y$e) / sqrt(nrow(y)), se_boot = sqrt(mean(y$se^2, na.rm = TRUE)), leer = mean(y$leer), ohne_se = mean(!is.finite(y$se))))
g$c <- g$fehler * sqrt(g$schaeden); aus(g, "sim_groesse")
aus(je(g, "m", function(y) data.frame(schaeden = mean(y$schaeden), wirksam = mean(y$wirksam), offen = mean(y$offen), fehler_min = min(y$fehler), fehler_max = max(y$fehler), fehler = sqrt(mean(y$fehler^2)), mittel = mean(y$mittel), leer = mean(y$leer))), "sim_groesse_kurz")

# 2 Faustregel: c aus den Abstimm-Seeds (Zellen mit höchstens 1 % leeren Pools), geprüft auf den Auswertungs-Seeds
a <- je(ab, c("m", "welt"), function(y) data.frame(schaeden = mean(y$schaeden), fehler = rmse(y$e), leer = mean(y$leer))); a <- a[a$leer <= 1, ]
k <- exp(mean(log(a$fehler * sqrt(a$schaeden)))); q <- g[g$leer <= 1, ]; fit <- lm(log(fehler) ~ log(schaeden) + welt, q)
cw <- exp(tapply(log(q$c), q$welt, mean))
aus(data.frame(c = k, exponent = coef(fit)[[2]], se_exponent = coef(summary(fit))[2, 2], n10 = (k / 10)^2, n15 = (k / 15)^2, n20 = (k / 20)^2, c_min = min(cw), c_max = max(cw), daneben_min = min(k / sqrt(q$schaeden) / q$fehler), daneben_max = max(k / sqrt(q$schaeden) / q$fehler)), "sim_faustregel")
aus(data.frame(welt = names(cw), c = as.numeric(cw), n10 = (cw / 10)^2, n15 = (cw / 15)^2, n20 = (cw / 20)^2), "sim_faustregel_welt")

# 3 sicr gegen einfache Verfahren auf eigenen Daten
w <- breit(f, "gleich"); einf <- c("sicr_grob", "eine_klasse", "quote", "quote_s3", "sicr_fuellen")
v <- do.call(rbind, lapply(einf, function(n) je(w, c("m", "welt"), function(y) data.frame(gegner = n, sicr = rmse(y$sicr), gegner_fehler = rmse(y[[n]]), paar(y[[n]], y$sicr))))); aus(v, "sim_einfach")
aus(je(v, c("gegner", "m"), function(y) data.frame(besser = sum(y$urteil == "besser"), gleich = sum(y$urteil == "gleich"), schlechter = sum(y$urteil == "schlechter"), fehler = sqrt(mean(y$gegner_fehler^2)))), "sim_einfach_kurz")

aus(je(f[f$fall == "eigen", ], c("m", "verfahren"), function(y) data.frame(rmse = m4(y, "e"), median = median(abs(y$e)), ueber20 = 100 * mean(abs(y$e) > 20), ueber50 = 100 * mean(abs(y$e) > 50), groesster = max(y$e))), "sim_ausreisser")

# 4 Schnellprüfung: Bootstrap-Fehler gegen wirklichen Fehler
b <- g; b$verhaeltnis <- b$se_boot / b$fehler; aus(b[c("m", "welt", "schaeden", "leer", "fehler", "se_boot", "verhaeltnis", "ohne_se")], "sim_bootstrap")
p$topf <- cut(p$se, c(0, 5, 10, 15, 20, 30, 50, Inf), right = FALSE); aus(je(p[!is.na(p$topf), ], "topf", function(y) data.frame(n = nrow(y), schaeden = median(y$schaeden), angezeigt = sqrt(mean(y$se^2)), wirklich = rmse(y$e), drin = 100 * mean(abs(y$e) <= 2 * y$se))), "sim_bootstrap_topf")

# 5 fremde Pools, 6 Test
faelle <- unique(f$fall[f$fall != "eigen"]); vf <- c("sicr", "fremd", "kombi", "fremd_faktor", "fremd_voll", "test_dann", "misch", "luecken")
W <- lapply(setNames(faelle, faelle), function(n) breit(f, n))
aus(do.call(rbind, lapply(faelle, function(n) je(W[[n]], "m", function(y) data.frame(fall = n, t(vapply(vf, function(i) m4(y, i), 0)))))), "sim_fremd")
aus(do.call(rbind, lapply(faelle, function(n) je(W[[n]], c("m", "welt"), function(y) data.frame(fall = n, t(vapply(vf, function(i) rmse(y[[i]]), 0)))))), "sim_fremd_welt")
z <- f[f$verfahren == "fremd", ]; aus(je(z, c("m", "fall"), function(y) data.frame(alarm = 100 * mean(abs(y$z) > 2, na.rm = TRUE), se_z = median(y$se, na.rm = TRUE), abw = median(y$abw, na.rm = TRUE), ohne = mean(!is.finite(y$z)))), "sim_test")
gg <- list(c("fremd", "sicr"), c("kombi", "sicr"), c("kombi", "fremd"), c("kombi", "test_dann"), c("kombi", "misch"), c("kombi", "luecken"), c("kombi", "fremd_faktor"))
h <- do.call(rbind, lapply(faelle, function(n) do.call(rbind, lapply(gg, function(i) je(W[[n]], "m", function(y) data.frame(fall = n, a = i[1], b = i[2], paar(y[[i[1]]], y[[i[2]]])))))))
h <- h[!is.na(h$diff), ]; aus(h, "sim_paare")

# Runde 1: Mischen je Welt, Streuung des RMSE selbst, Obergrenze. kombi_still = mischen, wenn |z| <= 2, sonst eigene Pools (nachträglich gesehen, siehe Plan)
zz <- setNames(z$z, paste(z$fall, z$welt, z$seed, z$m))
mw <- do.call(rbind, lapply(faelle, function(n) je(W[[n]], c("m", "welt"), function(y) { a <- abs(zz[paste(n, y$welt, y$seed, y$m)]); still <- ifelse(is.finite(a) & a > 2, y$sicr, y$kombi)
   data.frame(fall = n, sicr = rmse(y$sicr), kombi = rmse(y$kombi), kombi_still = rmse(still), paar(y$kombi, y$sicr)) }))); aus(mw, "sim_mischen_welt")
aus(je(mw, c("m", "fall"), function(y) data.frame(sicr = sqrt(mean(y$sicr^2)), kombi = sqrt(mean(y$kombi^2)), kombi_still = sqrt(mean(y$kombi_still^2)), verlust_max = max(y$kombi - y$sicr), verlust_max_still = max(y$kombi_still - y$sicr),
   besser = sum(y$urteil == "besser"), schlechter = sum(y$urteil == "schlechter"))), "sim_mischen_kurz")
bse <- function(e) { set.seed(1); sd(replicate(400, rmse(sample(e, replace = TRUE)))) }
ms <- je(p, c("m", "welt"), function(y) data.frame(schaeden = mean(y$schaeden), fehler = rmse(y$e), se = bse(y$e), ohne_groessten = rmse(y$e[-which.max(abs(y$e))]))); ms <- rbind(ms, je(p, "m", function(y) { set.seed(1); w <- split(y$e, y$welt); data.frame(welt = "alle", schaeden = mean(y$schaeden), fehler = rmse(y$e),
   se = sd(replicate(400, rmse(unlist(lapply(w, sample, replace = TRUE))))), ohne_groessten = rmse(y$e[-which.max(abs(y$e))])) })[names(ms)]); aus(ms, "sim_groesse_se")
zg <- z[z$fall == "gleich", ]; zg$grenze <- abs(zg$abw) + qnorm(.95) * zg$se; aus(je(zg, "m", function(y) data.frame(unter20 = 100 * mean(y$grenze < 20, na.rm = TRUE), median = median(y$grenze, na.rm = TRUE), ohne = mean(!is.finite(y$grenze)))), "sim_obergrenze")

# 7 junge Unternehmen
j <- do.call(rbind, lapply(list.files(T, "^jung_[A-D]_[0-9]+\\.rds$", full.names = TRUE), readRDS)); if (!is.null(j)) { j$e <- 100 * j$e
   aus(je(j, c("s", "jahre", "m"), function(y) data.frame(schaeden = mean(y$schaeden), fehler = rmse(y$e), mittel = mean(y$e), se_boot = sqrt(mean(y$se^2, na.rm = TRUE)), leer = mean(y$leer))), "sim_jung") }
