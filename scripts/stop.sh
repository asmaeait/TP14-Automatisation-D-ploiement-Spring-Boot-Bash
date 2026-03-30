#!/bin/bash
# ════════════════════════════════════════════════════════════
# stop.sh — Arrête proprement l'application Spring Boot
# Usage : ./scripts/stop.sh
# ════════════════════════════════════════════════════════════

LOGS_DIR="$(cd "$(dirname "$0")/.." && pwd)/logs"
PID_FILE="$LOGS_DIR/app.pid"

echo "Arrêt de ENS-SpringBash..."

# Méthode 1 : utilise le fichier PID sauvegardé par run.sh
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
        echo "   PID trouvé dans $PID_FILE : $PID"
        kill -15 "$PID"          # SIGTERM : arrêt propre d'abord
        sleep 2
        # Si encore vivant, force avec SIGKILL
        if kill -0 "$PID" 2>/dev/null; then
            kill -9 "$PID"
            echo "   ⚡ Processus forcé (SIGKILL)"
        fi
        rm -f "$PID_FILE"
        echo " Processus $PID arrêté."
        exit 0
    else
        echo "   Fichier PID trouvé mais processus déjà terminé."
        rm -f "$PID_FILE"
    fi
fi

# Méthode 2 (fallback) : recherche par nom dans la liste des processus
# ps aux   : liste tous les processus
# grep     : filtre ceux liés à spring-boot:run
# grep -v  : exclut la ligne grep elle-même
# awk      : extrait la colonne PID (2ème champ)
PID=$(ps aux | grep 'spring-boot:run' | grep -v grep | awk '{print $2}')

if [ -z "$PID" ]; then
    echo "  Aucun processus Spring Boot en cours d'exécution."
else
    kill -9 $PID
    echo " Processus $PID arrêté via recherche système."
fi