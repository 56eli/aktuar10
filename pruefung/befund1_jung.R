# Zu Befund 1.6: Standardfehler je Seed statt je Bestand. x = Rohdaten aus analyse/sim_jung_fremd.R; dort vor den Auswertungszeilen saveRDS(x, Datei) einfügen.
# Aufruf: Rscript pruefung/befund1_jung.R Datei
x<-readRDS(commandArgs(TRUE)[1]); rm<-function(e)sqrt(mean(e^2)); set.seed(1)
cat("Korr. fremd-Fehler zwischen Welten:",round(mean(cor(sapply(split(x[x$fall=="tau0.2"&x$m==20&x$jahre==20,],x$welt[x$fall=="tau0.2"&x$m==20&x$jahre==20]),`[[`,"fremd"))[upper.tri(diag(4))]),2),"\n")
cat("u: sd",sd(sapply(3001:3100,function(s){set.seed(s);rnorm(1)})),"\n")
r<-NULL;for(n in c("tau0.2","andere_welt"))for(m in c(5,20))for(j in c(6,10,14,20,30,54)){y<-x[x$fall==n&x$m==m&x$jahre==j,];L<-split(seq_len(nrow(y)),y$seed)
 for(p in list(c("fremd","sicr"),c("fremd","kombi"),c("fremd_faktor","fremd"),c("fremd_faktor","kombi"))){A<-y[[p[1]]];B<-y[[p[2]]];d<-rm(A)-rm(B)
 s1<-sd(replicate(400,{i<-sample(nrow(y),replace=TRUE);rm(A[i])-rm(B[i])}));s2<-sd(replicate(400,{i<-unlist(L[sample(100,replace=TRUE)]);rm(A[i])-rm(B[i])}))
 u<-function(s)if(abs(d)>=1&&abs(d)>=2*s)if(d<0)"besser"else"schlechter" else"gleich"; r<-rbind(r,data.frame(n,m,j,a=p[1],b=p[2],d,s1,s2,u1=u(s1),u2=u(s2)))}}
cat("Verhaeltnis SE Cluster/einfach:",quantile((r$s2/r$s1)[r$n=="tau0.2"]),"\n"); print(r[r$u1!=r$u2,],digits=2,row.names=FALSE); print(r[r$n=="tau0.2"&r$j<20&r$a=="fremd_faktor",],digits=2,row.names=FALSE)
