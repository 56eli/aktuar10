#!/bin/sh
# Alle Läufe auf 4 Kernen. Fertige Blöcke werden übersprungen.
{ for a in 1001 1011 1021 1031 1 11 1041 1051 1061 1071 21 31 1081 1091 1101 1111 1121 1131 1141 1151; do for w in A B C D; do echo "analyse/sim.R $w $a $((a+9))"; done; done
  for a in 2001 2026 2051 2076; do for w in A B; do echo "analyse/sim_jung.R $w $a $((a+24))"; done; done; } | xargs -P 4 -L 1 Rscript
