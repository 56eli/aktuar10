# Reicht der eigene Bestand für sicr 1.1.1, und passen fremde Pools? Nur base R, braucht R/klassen_tail.R.
# Herleitung: paper/mindestbestand.pdf. sicr selbst wird nicht verändert.
# rows = Ausgabe von pool_rows(), claims = Ausgabe von current_claims(), reserve_classes / start_of_tail / end_of_tail wie in sicr,
# growth = 1 + künftige Inflation.

.klasse <- function(R, reserve_classes) findInterval(R, reserve_classes) + 1L      # 1 = geschlossen (Klasse 0 in sicr)


#' Größe eines Bestands: das, was den Schätzfehler bestimmt
#'
#' @returns schaeden = verschiedene Schäden mit offener Reserve in den Pools; wirksam = (sum S)^2 / sum S^2, S = Summe der
#'   Eingangsreserven eines Schadens über alle seine Poolzeilen (Näherung); zeilen = offene Poolzeilen.
bestandsgroesse <- function(rows, end_of_tail = Inf) {
   r <- rows[rows$R >= 1 & rows$d <= end_of_tail, ]; S <- rowsum(r$R, r$id)[, 1]
   c(schaeden = length(S), wirksam = sum(S)^2 / sum(S^2), zeilen = nrow(r))
}


#' Erwartete Besuche: Wie viele Schäden des Bestands ziehen im Jahr y aus dem Pool der Klasse k?
#' @param fit Ausgabe von sicr_be()
#' @returns Matrix [Klasse + 1, Jahr], Spalte 1 ist leer
besuche <- function(fit, claims) {
   eot <- fit$end_of_tail; K <- nrow(fit$V); s <- length(fit$trans); q <- matrix(0, K, eot); cl <- claims[claims$d < eot, ]
   a <- table(factor(.klasse(cl$R, fit$reserve_classes), seq_len(K)), factor(cl$d + 1, seq_len(eot)))
   for (y in 2:eot) q[, y] <- a[, y] + if (y > 2) crossprod(fit$trans[[min(y - 1, s)]], q[, y - 1])[, 1] else 0
   q
}


# Fehlende Werte würden die Ergebnisse stumm zu NA machen
.ohne_na <- function(x, spalten) if (anyNA(x[spalten])) stop("fehlende Werte (NA) in den Spalten ", toString(spalten[vapply(x[spalten], anyNA, NA)]), call. = FALSE)


#' Schnelle Prüfung des eigenen Bestands
#'
#' @param B Ziehungen des Bootstraps über ganze Schäden. Bestand und Klassengrenzen bleiben fest.
#' @param level Preisniveau, siehe be_per_claim()
#' @returns Liste: groesse (siehe bestandsgroesse()), be = Best Estimate, se = Bootstrap-Standardfehler in Prozent von be
#'   (NA bei nur einem Schaden in den Pools; 0, wenn alle Schäden gleich verlaufen sind, das ist keine Genauigkeit), jahre = ältestes Entwicklungsjahr eines offenen Schadens in den Pools: unter 20 sind
#'   eigene Pools ungeeignet, auch bei kleinem se, leer = Anteil der erwarteten offenen Schadenjahre, die auf einen leeren Pool treffen (sicr zahlt dort nichts), in Prozent,
#'   leere_pools = diese Pools (Klasse, Jahr; Jahr = start_of_tail steht für den Tail).
bestand_pruefen <- function(rows, claims, reserve_classes, start_of_tail, end_of_tail, growth = 1, B = 200, level = 1) {
   .ohne_na(rows, c("id", "d", "R", "Z", "X")); .ohne_na(claims, c("d", "R")); claims <- claims[claims$R >= 1, ]; rows <- rows[rows$d <= end_of_tail, ]
   stopifnot("keine offenen Schäden vor end_of_tail" = any(claims$d < end_of_tail), "keine offenen Poolzeilen" = any(rows$R >= 1))
   f <- sicr_be(rows, reserve_classes, start_of_tail, end_of_tail, growth); be <- sum(be_per_claim(f, claims, level))
   bs <- vapply(seq_len(B), function(b) sum(be_per_claim(sicr_be(rows, reserve_classes, start_of_tail, end_of_tail, growth, claim_weights(rows)), claims, level)), 0)
   q <- besuche(f, claims)[-1, -1, drop = FALSE]; col <- pmin(seq(2, end_of_tail), start_of_tail) - 1L
   n0 <- f$n[-1, col, drop = FALSE] == 0; w <- which(rowsum(t(q * n0), col) > 1e-9, arr.ind = TRUE)
   list(groesse = bestandsgroesse(rows, end_of_tail), be = be, se = if (length(unique(rows$id)) > 1) 100 * sd(bs) / be else NA_real_, jahre = max(rows$d[rows$R >= 1]),
        leer = 100 * sum(q[n0]) / sum(q),
        leere_pools = data.frame(Klasse = unname(w[, 2]), Jahr = unname(w[, 1]) + 1L))
}


#' Jahresergebnisse des eigenen Bestands gegen fremde Pools
#'
#' D = growth * (Zahlung + Wert am Jahresende) - Wert am Jahresanfang, Werte aus den fremden Pools. Passen die fremden Pools,
#' ist D im Mittel null (Satz 1).
#' @returns rows mit k (Klasse), soll = erwartete Zahlung, D
jahresergebnisse <- function(rows, fit, growth = 1) {
   r <- rows[rows$d <= fit$end_of_tail, ]; r$k <- .klasse(r$R, fit$reserve_classes) - 1L
   r$soll <- growth * fit$pay[cbind(r$k + 1L, r$d)]
   r$D <- growth * (r$Z + fit$V[cbind(.klasse(r$X, fit$reserve_classes), r$d)]) - fit$V[cbind(r$k + 1L, r$d - 1L)]
   r
}


#' Werte aus den fremden Pools: Liste aus der Schätzung und B Bootstrap-Ziehungen über fremde Schäden. Leere Pools vor dem Tail
#' werden mit dem nächsten Jahr gefüllt.
fremd_fits <- function(fremd, reserve_classes, start_of_tail, end_of_tail, growth = 1, B = 50) { .ohne_na(fremd, c("id", "d", "R", "Z", "X"))
   lapply(0:B, function(b) sicr_be(fremd, reserve_classes, start_of_tail, end_of_tail, growth, if (b > 0) claim_weights(fremd), fill = TRUE)) }


#' Passen fremde Pools zum eigenen Bestand?
#'
#' @param rows eigene Poolzeilen, @param fremd fremde Poolzeilen (gleiches Preisniveau, gleiche Schadendefinition)
#' @param reserve_classes Klassen der fremden Pools
#' @param tau angenommene Standardabweichung zwischen Unternehmen (0.2 = 20 %). Annahme, nicht aus Daten.
#' @param B Bootstrap-Ziehungen über fremde Schäden, 0 = Unsicherheit der fremden Pools weglassen
#' @param fits Ausgabe von fremd_fits(), wenn dieselben fremden Pools mehrfach gebraucht werden
#' @returns Liste: abweichung = Summe D / Summe erwartete Zahlung in Prozent (positiv: eigene Schäden sind teurer als die fremden Pools),
#'   se, z = abweichung / se; grenze = |abweichung| + 1.645 se: so groß kann die Abweichung der bisherigen Zahlungen noch sein,
#'   nicht die des Best Estimate (bei anderem Ablauf in späten Jahren kann sie größer sein);
#'   gewicht = tau^2 / (tau^2 + se^2); faktor = 1 + gewicht * abweichung: Zu- oder Abschlag auf den Best Estimate aus fits[[1]], nur sinnvoll, wenn die Abweichung in allen Jahren gleich ist;
#'   bei nur einem eigenen Schaden ist se = NA, gewicht = 0 und faktor = 1;
#'   je_klasse, je_jahr = dieselbe Abweichung je Klasse (nur offene Schäden) und Jahresgruppe, NA ohne erwartete fremde Zahlung;
#'   schaeden = verschiedene offene Schäden; leer = Poolzeilen ohne fremdes Gegenstück in Prozent.
fremdpool_pruefen <- function(rows, fremd, reserve_classes, start_of_tail, end_of_tail, growth = 1, tau = 0.2, B = 50,
                              fits = fremd_fits(fremd, reserve_classes, start_of_tail, end_of_tail, growth, B)) {
   f <- fits[[1]]; .ohne_na(rows, c("id", "d", "R", "Z", "X")); r <- jahresergebnisse(rows, f, growth); stopifnot("keine erwarteten Zahlungen" = sum(r$soll) > 0)
   abw <- function(D, soll, id) { if (sum(soll) <= 0) return(c(abweichung = NA, se = NA)); a <- sum(D) / sum(soll); e <- rowsum(D - a * soll, id)[, 1]; n <- length(e)
      c(abweichung = a, se = if (n > 1) sqrt(n / (n - 1) * sum(e^2)) / sum(soll) else NA) }
   a <- abw(r$D, r$soll, r$id)
   vf <- if (length(fits) > 2) var(vapply(fits[-1], function(b) { x <- jahresergebnisse(rows, b, growth); sum(x$D) / sum(x$soll) }, 0)) else 0
   se <- sqrt(a[["se"]]^2 + vf); z <- if (is.na(se)) 0 else tau^2 / (tau^2 + se^2)
   teil <- function(r, g) { x <- t(vapply(split(r, g, drop = TRUE), function(x) c(schaeden = length(unique(x$id[x$k > 0])), 100 * abw(x$D, x$soll, x$id)), numeric(3)))
      data.frame(gruppe = rownames(x), x, z = x[, 2] / x[, 3], row.names = NULL) }
   n0 <- f$n[cbind(r$k + 1L, pmin(r$d, start_of_tail) - 1L)] == 0; offen <- r$k > 0
   list(abweichung = 100 * a[["abweichung"]], se = 100 * se, z = a[["abweichung"]] / se, grenze = 100 * (abs(a[["abweichung"]]) + 1.645 * se),
        gewicht = z, faktor = 1 + z * a[["abweichung"]], je_klasse = teil(r[offen, ], r$k[offen]),
        je_jahr = teil(r, cut(r$d, unique(c(2, 4, 7, 10, start_of_tail, end_of_tail + 1)), right = FALSE)), leer = 100 * mean(n0[offen]))
}


#' Eigenen und fremden Best Estimate nach Credibility mischen
#'
#' @param eigen,se be und se (Prozent) aus bestand_pruefen(), @param fremd Best Estimate desselben Bestands mit fremden Pools
#' @param tau angenommene Standardabweichung zwischen Unternehmen, @param se_fremd Schätzfehler der fremden Pools, relativ
#' @returns Liste: gewicht des eigenen Best Estimate und be
be_mischen <- function(eigen, se, fremd, tau = 0.2, se_fremd = 0) {
   a <- tau^2 + se_fremd^2; w <- if (is.na(se)) 0 else a / (a + (se / 100 * eigen / fremd)^2)
   list(gewicht = w, be = w * eigen + (1 - w) * fremd)
}
