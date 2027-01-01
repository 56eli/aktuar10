# Kopie von quote_be() aus 56eli/aktuar8, Commit 228f67e, R/klassen_je_jahr.R, unverändert.
#' Zahlungsquote je Jahr mal Reserve, ganz ohne Klassen. Liefert a_d: Best Estimate = R * a_d.
#' Ein Jahr ohne offene Zeilen zählt wie ein leerer Pool: keine Zahlung, die Reserve bleibt.
quote_be <- function(rows, s, end_of_tail, growth = 1) {
   r <- rows[rows$R >= 1 & rows$d <= end_of_tail, ]; y <- factor(pmin(r$d, s), 2:s); sm <- function(x) as.numeric(tapply(x, y, sum, default = 0))
   R <- pmax(sm(r$R), 1e-9); p <- sm(r$Z / tail_f(r$d, s, end_of_tail)) / R; q <- sm(r$X) / R; q[table(y) == 0] <- 1
   a <- numeric(end_of_tail)
   for (y in seq(end_of_tail, 2)) { i <- min(y, s) - 1L; a[y - 1L] <- growth * (p[i] * tail_f(y, s, end_of_tail) + q[i] * a[y]) }
   a
}
