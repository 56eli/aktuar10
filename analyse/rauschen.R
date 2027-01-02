# Wie weit liegt die tatsächliche Abwicklung vom wahren Best Estimate entfernt, wenn dieser bekannt wäre? Ausgabe rauschen.csv
source("R/klassen_tail.R"); source("analyse/welten.R"); g <- 1.03
x <- do.call(rbind, parallel::mclapply(c("A", "B", "C", "D"), function(n) { set.seed(1); W <- neue_welt(n); set.seed(7)
   b <- neuer_bestand(W, 400)$claims; z <- numeric(nrow(b)); R <- b$R; d <- b$d                    # ein großer Bestand, jeder Schaden einmal abgewickelt
   for (t in 1:53) for (y in unique(d[R > 0 & d + t <= 54]) + t) { i <- which(d + t == y & R > 0); k <- length(i); if (!k) next
      z[i] <- z[i] + g^t * R[i] * W$pay(y, R[i]) * (runif(k) >= W$zero[y]) / (1 - W$zero[y]) * rgamma(k, .5, .5); R[i] <- schritt(W, y, R[i]) }
   # relativer Fehler der Summe bei m neuen Schäden je Jahr: sqrt(m * v1) / (m * e1)
   e1 <- sum(b$v) / 400; v1 <- sum((z - b$v)^2) / 400
   data.frame(welt = n, m = c(1, 2, 3, 5, 8, 12, 20, 40, 80), offen_je_m = nrow(b) / 400, mittel = sum(z) / sum(b$v) - 1, rauschen = 100 * sqrt(v1) / e1 / sqrt(c(1, 2, 3, 5, 8, 12, 20, 40, 80))) }, mc.cores = 4))
write.csv(x, "analyse/ergebnisse/rauschen.csv", row.names = FALSE); print(x[x$m == 20, ])
