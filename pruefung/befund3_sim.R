# Runde 3: 20 Kalenderjahre + fremde Pools + Regel, neue Seeds
source("R/klassen_tail.R"); source("R/mindestbestand.R"); source("analyse/welten.R"); library(parallel)
# Aufruf aus dem Wurzelordner: Rscript pruefung/befund3_sim.R AUSGABE.rds teil von bis kerne
# teil "haupt": reife Bestände und 20 bis 30 Jahre Geschichte (Seeds 7001-7120); teil "klein": wenige Schäden, 20 bis 40 Jahre (7201-7300); teil "vierzig": größere Bestände mit 40 Jahren (7301-7400)
AG <- commandArgs(TRUE); haupt <- AG[2]=="haupt"; vierzig <- AG[2]=="vierzig"; seeds <- as.integer(AG[3]):as.integer(AG[4]); g<-1.03; eot<-50; s<-13; ANDERE <- c(A="B",B="A",C="A",D="B"); summe<-function(f,cl) sum(be_per_claim(f,cl))
set.seed(1); alle <- lapply(c(A="A",B="B",C="C",D="D"), neue_welt)
lauf <- function(welt, seed) { set.seed(seed); u <- rnorm(1)
  fr <- lapply(list(alle[[welt]], alle[[ANDERE[[welt]]]]), function(W) { F <- neuer_bestand(W,80); rc <- classes_volume(F$rows$R[F$rows$d<=eot],5); list(rows=F$rows, rc=rc, fits=fremd_fits(F$rows,rc,s,eot,g,20)) })
  ein <- function(r, cl, lab) { rc <- classes_volume(r$R[r$d<=eot],5); p <- bestand_pruefen(r,cl,rc,s,eot,g,B=60)
    do.call(rbind, lapply(list(list(1,1,"gleich"),list(1,exp(.2*u-.02),"tau0.2"),list(2,1,"andere")), function(x) { f<-fr[[x[[1]]]]; k<-x[[2]]; rk<-r; rk$Z<-k*r$Z
      t <- fremdpool_pruefen(rk,f$rows,f$rc,s,eot,g,fits=f$fits); v<-summe(f$fits[[1]],cl); sf<-sd(vapply(f$fits[-1],summe,0,cl))/v; w<-k*sum(cl$v)
      data.frame(welt,seed,lab,fall=x[[3]],N=p$groesse[["schaeden"]],se=p$se,z=t$z,grenze=t$grenze,eigen=p$be*k/w-1,fremd=v/w-1,mix=be_mischen(p$be*k,p$se,v,.2,sf)$be/w-1,mix0=be_mischen(p$be*k,p$se,v,.2)$be/w-1) })) }
  a <- do.call(rbind, lapply(if (haupt) c(1,2,3,5,8,12,20) else numeric(0), function(m) { o<-neuer_bestand(alle[[welt]],m,years=20); cl<-o$claims[o$claims$d<eot,]; if (nrow(cl)==0) return(NULL)
     do.call(rbind, lapply(c(10,20), function(j) cbind(m=m, typ="alt", jahre=54, ein(o$rows[o$rows$cal > -j,],cl,j)))) }))
  b <- do.call(rbind, lapply(if (haupt) c(5,20,40) else if (vierzig) c(12,20,40) else c(1,2,3,5), function(m) do.call(rbind, lapply(if (haupt) c(20,25,30) else if (vierzig) 40 else c(20,30,40), function(h) { o<-neuer_bestand(alle[[welt]],m,years=20,cohorts=h); cl<-o$claims[o$claims$d<eot,]
     do.call(rbind, lapply(c(10,20), function(j) cbind(m=m, typ="jung", jahre=h, ein(o$rows[o$rows$cal > -j,],cl,j)))) }))))
  rbind(a,b) }
w <- expand.grid(seed=seeds, welt=names(alle), stringsAsFactors=FALSE)
x <- mclapply(seq_len(nrow(w)), function(i) try(lauf(w$welt[i],w$seed[i])), mc.cores=as.integer(AG[5]), mc.preschedule=FALSE)
b <- vapply(x, inherits, NA, "try-error"); cat("Fehler:", sum(b), "\n"); if (any(b)) print(x[b][[1]])
saveRDS(do.call(rbind,x[!b]), AG[1])
