# Runde 3, Auswertung (rund 1 min). Eingaben: befund3_haupt.rds, befund3_klein.rds, befund3_vierzig.rds (befund3_sim.R), analyse/ergebnisse/teile (Hauptsimulation, fenster_*).
# Ausgaben: pruefung/befund3_*.csv. Fehler in %, Unterschiede in Punkten; se = Bootstrap über ganze Seeds.
R <- function(e) 100*sqrt(mean(e^2)); aus <- function(x, n) { i <- vapply(x, is.numeric, NA); x[i] <- lapply(x[i], round, 2); write.csv(x, paste0("pruefung/befund3_", n, ".csv"), row.names=FALSE) }
ohne <- function(e, n) if (n==0) e else e[order(-abs(e))[-seq_len(n)]]
diff <- function(seed, a, b) { n <- split(seq_along(seed), seed); set.seed(1)
  c(d=R(a)-R(b), se=sd(replicate(200, { j <- unlist(sample(n, replace=TRUE)); R(a[j])-R(b[j]) }))) }
L <- list.files("analyse/ergebnisse/teile", full.names=TRUE)
# 1. Mindestgröße: was heißt 20 % Fehler, und woran hängen die Zahlen?
P <- do.call(rbind, lapply(L, function(f) { x <- readRDS(f); if (!is.data.frame(x)) x$pruefung })); P <- P[P$seed>1000,]
aus(do.call(rbind, lapply(split(P, P$m), function(y) { e <- abs(y$e); data.frame(m=y$m[1], schaeden=mean(y$schaeden), bestaende=nrow(y), rmse=R(y$e), rmse_ohne10=R(ohne(y$e,10)), median=100*median(e), q90=100*quantile(e,.9), in10=100*mean(e<.1), in20=100*mean(e<.2), mehr50=100*mean(e>.5)) })), "groesse")
aus(do.call(rbind, lapply(c(0,1,10,40), function(n) { N <- tapply(P$schaeden,P$m,mean); r <- tapply(P$e,P$m,function(e) R(ohne(e,n))); q <- function(z) exp(approx(log(r),log(N),log(z))$y); data.frame(ohne=n, fuer20=q(20), fuer10=q(10)) })), "ausreisser")
# 2. 10 oder 20 Kalenderjahre, nur eigene Daten: dieselben Bestände ohne die zehn schlimmsten, und der Median
F <- do.call(rbind, lapply(grep("fenster", L, value=TRUE), readRDS))
aus(do.call(rbind, lapply(split(F, list(F$m,F$fall), drop=TRUE), function(y) { o <- order(-pmax(abs(y$j10),abs(y$j20)))[-(1:10)]
  data.frame(fall=y$fall[1], m=y$m[1], schaeden=mean(y$N), rmse10=R(y$j10), rmse20=R(y$j20), ohne10_10=R(y$j10[o]), ohne10_20=R(y$j20[o]), median10=100*median(abs(y$j10)), median20=100*median(abs(y$j20))) })), "fenster")
# 3. Neue Bestände, mit fremden Pools
x <- rbind(cbind(teil="haupt", readRDS("pruefung/befund3_haupt.rds")), cbind(teil="klein", readRDS("pruefung/befund3_klein.rds")), cbind(teil="vierzig", readRDS("pruefung/befund3_vierzig.rds")))
x$still <- ifelse(is.na(x$z) | abs(x$z)<=2, x$mix, x$eigen); k <- interaction(x$teil,x$jahre,x$fall,x$m,drop=TRUE)
aus(do.call(rbind, lapply(split(x, k), function(y) { a <- y[y$lab==10,]; b <- y[y$lab==20,]; stopifnot(a$seed==b$seed, a$welt==b$welt)
  v <- function(s, t) diff(a$seed, s, t); m <- v(b$mix,a$mix); e <- v(b$eigen,a$eigen); s <- v(a$still,a$mix); f <- v(a$mix,a$fremd)
  data.frame(teil=a$teil[1], jahre=a$jahre[1], fall=a$fall[1], m=a$m[1], schaeden=mean(a$N), eigen10=R(a$eigen), eigen20=R(b$eigen), eigen_d=e[1], eigen_se=e[2], mix10=R(a$mix), mix20=R(b$mix), mix_d=m[1], mix_se=m[2], fremd=R(a$fremd), mix_fremd_d=f[1], mix_fremd_se=f[2], still10=R(a$still), still_mix_d=s[1], still_mix_se=s[2], obergrenze_unter20=100*mean(a$grenze<20), mix0=R(a$mix0)) })), "misch")
# 4. Kurze Geschichte, je Welt: Verzerrung und Fehler der eigenen Pools, Mischen, Regel, nur fremd
y <- x[x$lab==10 & x$m>=5 & x$teil!="klein",]
aus(do.call(rbind, lapply(split(y, list(y$welt,y$m,y$jahre,y$fall), drop=TRUE), function(a) data.frame(fall=a$fall[1], jahre=a$jahre[1], m=a$m[1], schaeden=mean(a$N), welt=a$welt[1], eigen_mittel=100*mean(a$eigen), eigen=R(a$eigen), mix=R(a$mix), still=R(a$still), fremd=R(a$fremd), se_angezeigt=median(a$se)))), "geschichte")
# 5. Mischen gegen eigene Pools je Welt, andere Welt als Quelle
y <- x[x$teil=="haupt" & x$jahre==54 & x$fall=="andere" & x$lab==10,]
aus(do.call(rbind, lapply(split(y, list(y$welt,y$m)), function(a) data.frame(welt=a$welt[1], m=a$m[1], eigen=R(a$eigen), mix=R(a$mix), faktor=R(a$mix)/R(a$eigen), still=R(a$still)))), "verdoppeln")
