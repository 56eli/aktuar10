# Rückvergleich: einzelne Stichtage, ohne einflussreichste Schäden; Ausgabe 10 gegen 20 Jahre
source("analyse/daten.R"); source("R/mindestbestand.R"); s<-13; eot<-50; h<-5; hist<-pool_rows(ecd,1989:last,special)
L<-parse("analyse/beispiel.R"); b<-L[[length(L)]][[3]]; for(x in as.list(b)[-1]) if(is.call(x)&&as.character(x[[2]])[1]=="vor") eval(x)
f<-function(aus) t(sapply(2003:2018,function(t){ e<-ecd[ecd$Large_since<=t,]; cl<-current_claims(e,t); cl<-cl[cl$R>=1&!cl$id%in%c(special,aus),]; z<-hist[hist$cal>t&hist$cal<=t+h&hist$id%in%cl$id,]
 be<-function(j){ r<-pool_rows(e,max(1989,t-j+1):t,special); r<-r[!r$id%in%aus,]; 100*(vor(sicr_be(r,classes_volume(r$R[r$d<=eot],5),s,eot),cl)/sum(z$Z)-1)}
 c(t=t,jahre20=min(20,t-1988),j10=be(10),j20=be(20)) }))
a<-f(character(0)); print(round(a,1)); R<-function(x) sqrt(mean(x^2)); cat("rmse",R(a[,3]),R(a[,4]),"mittel",mean(a[,3]),mean(a[,4]),"\n"); v<-a[a[,2]==20,]; cat("nur volle 20 Jahre",R(v[,3]),R(v[,4]),"\n")
zz<-sort(tapply(hist$Z,hist$id,sum),decreasing=TRUE); b<-f(names(zz)[1:10]); cat("ohne 10 teuerste: rmse",R(b[,3]),R(b[,4]),"mittel",mean(b[,3]),mean(b[,4]),"\n")
