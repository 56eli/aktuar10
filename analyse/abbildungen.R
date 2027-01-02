# Abbildungen des Papers, nach auswertung.R starten (braucht ggplot2)
invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8")); suppressMessages(library(ggplot2)); E <- "analyse/ergebnisse/"; dir.create("paper/abb", FALSE, TRUE); lies <- function(n) read.csv(paste0(E, n, ".csv"))
ink <- "#191919"; mut <- "#666666"; F3 <- c("#2a78d6", "#1baf7a", "#eda100", "#4a3aa7")
th <- theme_minimal(base_size = 9) + theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#e7e7e7", linewidth = .3),
   axis.text = element_text(colour = mut), axis.title = element_text(colour = mut), strip.text = element_text(colour = ink, face = "bold", hjust = 0),
   legend.position = "top", legend.justification = "left", legend.title = element_text(colour = mut), legend.margin = margin(0, 0, 0, 0), panel.spacing = unit(12, "pt"))
sp <- function(n, p, h) ggsave(paste0("paper/abb/", n, ".pdf"), p, width = 6.3, height = h, device = cairo_pdf)
nx <- scale_x_log10(breaks = c(30, 100, 300, 1000, 3000))

# 1 Fehler über die Zahl der Schäden, je Welt, mit Faustregel
g <- lies("sim_groesse"); k <- lies("sim_faustregel")$c; g$w <- paste("Welt", g$welt); l <- data.frame(x = 10^seq(1.45, 3.45, .05)); l$y <- k / sqrt(l$x)
sp("fehler", ggplot(g, aes(schaeden, fehler, colour = w, shape = w)) + geom_line(data = l, aes(x, y), inherit.aes = FALSE, colour = mut, linetype = 2, linewidth = .5) + geom_line(linewidth = .6) + geom_point(size = 1.8) +
   annotate("text", x = 2000, y = k / sqrt(2000) * 1.45, label = "Faustregel", colour = mut, size = 2.8) + nx + scale_y_log10(breaks = c(3, 5, 10, 20, 50, 100)) + scale_colour_manual(NULL, values = F3) + scale_shape_discrete(NULL) +
   labs(x = "verschiedene Schäden mit offener Reserve in den Pools", y = "Fehler der Summe in % (RMSE)") + th, 3)

# 2 eigene, fremde, gemischte Pools
n <- lies("sim_groesse_kurz"); f <- lies("sim_fremd"); la <- c(gleich = "fremde Pools passen genau", tau0.2 = "Unternehmen streuen mit 20 %", tau0.4 = "Unternehmen streuen mit 40 %", andere_welt = "andere Abwicklung")
v <- c(sicr = "eigene Pools", fremd = "fremde Pools", kombi = "gemischt nach Credibility"); f <- f[f$fall %in% names(la), ]
z <- do.call(rbind, lapply(names(v), function(i) data.frame(x = n$schaeden[match(f$m, n$m)], fall = f$fall, v = i, y = f[[i]]))); z$fall <- factor(z$fall, names(la), la); z$v <- factor(z$v, names(v), v)
sp("fremd", ggplot(z, aes(x, y, colour = v, shape = v)) + geom_line(linewidth = .6) + geom_point(size = 1.6) + facet_wrap(~fall) + nx + scale_y_log10(breaks = c(5, 10, 20, 50)) + scale_colour_manual(NULL, values = F3) + scale_shape_discrete(NULL) +
   labs(x = "verschiedene Schäden mit offener Reserve in den eigenen Pools", y = "Fehler der Summe in % (RMSE)") + th, 4)
