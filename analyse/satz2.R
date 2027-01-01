# Zahlenprobe zu Satz 2: kleine Markov-Kette mit 3 Klassen, 5 Jahren, jedes Jahr eigener Pool. Ausgabe satz2.csv
# Mittlerer Fehler des geschätzten Best Estimate = mittlerer Beitrag der leeren Pools; Varianz = Summe der Jahresvarianzen.
source("R/klassen_tail.R"); source("R/mindestbestand.R"); g <- 1.03; eot <- 6; s <- 6; rc <- c(1, 100, 1000); rep_R <- c(0, 50, 500, 5000)
P <- rbind(c(1, 0, 0, 0), c(.3, .65, .05, 0), c(.05, .35, .5, .1), c(0, .1, .4, .5)); mu <- c(0, 5, 60, 400)
V <- matrix(0, 4, eot); for (y in eot:2) V[, y - 1] <- g * (mu + P %*% V[, y])
Vq <- matrix(0, 4, eot)   # E[(Z + V(X))^2]
x <- do.call(rbind, parallel::mclapply(c(3, 6, 12, 25, 50, 100), function(n) { set.seed(n); cl <- data.frame(id = 0, d = 1, R = c(50, 500, 5000))
   y <- t(vapply(seq_len(4000), function(i) { k <- sample(2:4, n, TRUE, c(.5, .35, .15)); r <- vector("list", eot)
      for (j in 2:eot) { u <- runif(n); ne <- 1L + rowSums(u > t(apply(P, 1, cumsum))[k, 1:3, drop = FALSE]); r[[j]] <- data.frame(id = 1:n, d = j, R = rep_R[k], Z = mu[k] * rexp(n), X = rep_R[ne]); k <- ne }
      f <- sicr_be(do.call(rbind, r), rc, s, eot, g); leer <- 0
      for (j in 2:eot) { q <- g^(j - 2) * besuche(f, cl)[, j]; l <- f$n[, j - 1] == 0; leer <- leer + sum(q[l] * (g * V[l, j] - V[l, j - 1])) }
      c(fehler = sum(be_per_claim(f, cl)) - sum(V[2:4, 1]), leer = leer) }, c(0, 0)))
   data.frame(n, wahr = sum(V[2:4, 1]), fehler = mean(y[, 1]), leer = mean(y[, 2]), z = mean(y[, 1] - y[, 2]) / (sd(y[, 1] - y[, 2]) / sqrt(nrow(y))), sd = sd(y[, 1]), sd_mal_wurzel_n = sd(y[, 1]) * sqrt(n)) }, mc.cores = 4))
write.csv(x, "analyse/ergebnisse/satz2.csv", row.names = FALSE); print(x, digits = 3)
