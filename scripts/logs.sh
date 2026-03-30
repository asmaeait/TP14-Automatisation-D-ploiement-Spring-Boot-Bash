#!/bin/bash
# ════════════════════════════════════════════════════════════
# logs.sh — Affiche et suit les logs de l'application
# Usage : ./scripts/logs.sh [nb_lignes] [-f]
#   -f : mode suivi temps réel (comme tail -f)
# ════════════════════════════════════════════════════════════

LOGS_DIR="$(cd "$(dirname "$0")/.." && pwd)/logs"
LOG_FILE="$LOGS_DIR/app.log"

# Nombre de lignes à afficher (paramètre optionnel, défaut : 50)
NB_LIGNES="${1:-50}"

# Vérifie l'existence du fichier de logs
if [ ! -f "$LOG_FILE" ]; then
    echo " Fichier de logs introuvable : $LOG_FILE"
    echo "   L'application a-t-elle été démarrée avec run.sh ?"
    exit 1
fi

# Mode suivi temps réel si -f est passé en argument
if [ "$2" = "-f" ] || [ "$1" = "-f" ]; then
    echo " Suivi en temps réel des logs (Ctrl+C pour quitter) :"
    echo "────────────────────────────────────────────────────────"
    tail -f "$LOG_FILE"
else
    echo " Dernières $NB_LIGNES lignes de $LOG_FILE :"
    echo "────────────────────────────────────────────────────────"
    # tail -n N : affiche les N dernières lignes
    tail -n "$NB_LIGNES" "$LOG_FILE"
fi