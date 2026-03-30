#!/bin/bash
# ════════════════════════════════════════════════════════════
# deploy.sh — Compile et déploie une nouvelle version du JAR
# Usage : ./scripts/deploy.sh
# ════════════════════════════════════════════════════════════

PROJET_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOGS_DIR="$PROJET_DIR/logs"
DEPLOY_LOG="$LOGS_DIR/deploy.log"
TARGET_DIR="$PROJET_DIR/target"

mkdir -p "$LOGS_DIR"

echo " Compilation du projet (Maven clean package)..."
echo "   Les tests sont ignorés pour accélérer le déploiement."
echo ""

# mvn clean package : nettoie target/, compile, package en JAR
# -DskipTests       : ignore les tests unitaires
# -f                : spécifie le pom.xml à utiliser
mvn -f "$PROJET_DIR/pom.xml" clean package -DskipTests

# Vérifie que Maven s'est terminé sans erreur (code retour = 0)
if [ $? -ne 0 ]; then
    echo " Échec de la compilation. Consultez les logs Maven ci-dessus."
    exit 1
fi

echo ""
echo " Compilation réussie. Recherche du JAR..."

# Cherche le JAR généré dans target/ (exclut les *-sources.jar)
JAR_FILE=$(find "$TARGET_DIR" -name "*.jar" ! -name "*sources*" | head -1)

if [ -z "$JAR_FILE" ]; then
    echo " Aucun JAR trouvé dans $TARGET_DIR"
    exit 1
fi

echo "   JAR trouvé : $(basename $JAR_FILE)"
echo ""
echo " Déploiement en cours..."

# Lance le JAR en arrière-plan, redirige les logs
# java -jar : exécute l'application autonome Spring Boot
nohup java -jar "$JAR_FILE" \
    > "$DEPLOY_LOG" 2>&1 &

DEPLOY_PID=$!
echo " Déploiement terminé (PID : $DEPLOY_PID)"
echo "   Logs de déploiement : $DEPLOY_LOG"
echo "   Accès : http://localhost:8085/api/etudiants"