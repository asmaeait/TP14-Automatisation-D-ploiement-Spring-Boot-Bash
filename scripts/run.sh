#!/bin/bash
# ════════════════════════════════════════════════════════════
# run.sh — Démarre l'application Spring Boot en arrière-plan
# Usage : ./scripts/run.sh
# ════════════════════════════════════════════════════════════

# Répertoire racine du projet (relatif au script)
PROJET_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOGS_DIR="$PROJET_DIR/logs"
LOG_FILE="$LOGS_DIR/app.log"
PID_FILE="$LOGS_DIR/app.pid"

# Crée le dossier logs s'il n'existe pas
mkdir -p "$LOGS_DIR"

# Vérifie si l'application tourne déjà
if [ -f "$PID_FILE" ]; then
    PID_EXISTANT=$(cat "$PID_FILE")
    if kill -0 "$PID_EXISTANT" 2>/dev/null; then
        echo "  L'application tourne déjà (PID : $PID_EXISTANT)"
        echo "   Utilisez ./scripts/stop.sh pour l'arrêter d'abord."
        exit 1
    fi
fi

echo " Démarrage de ENS-SpringBash..."
echo "   Port    : 8085"
echo "   Logs    : $LOG_FILE"
echo ""

# Lance Maven en arrière-plan, redirige stdout + stderr vers le log
# nohup : ignore le signal HUP (fermeture du terminal)
# &      : exécution en arrière-plan
nohup mvn -f "$PROJET_DIR/pom.xml" spring-boot:run \
    > "$LOG_FILE" 2>&1 &

# Récupère le PID du processus lancé et le sauvegarde
APP_PID=$!
echo "$APP_PID" > "$PID_FILE"

echo " Application démarrée (PID : $APP_PID)"
echo "   Accès : http://localhost:8085/api/etudiants"
echo "   Logs  : ./scripts/logs.sh"