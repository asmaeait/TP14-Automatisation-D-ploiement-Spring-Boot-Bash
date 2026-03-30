#!/bin/bash
# ════════════════════════════════════════════════════════════
# healthcheck.sh — Vérifie la disponibilité du service
# Usage : ./scripts/healthcheck.sh
# ════════════════════════════════════════════════════════════

HEALTH_URL="http://localhost:8085/api/actuator/health"
API_URL="http://localhost:8085/api/etudiants"
MAX_TENTATIVES=5
DELAI=3  # secondes entre chaque tentative

echo " Vérification de santé du service ENS-SpringBash"
echo "   URL : $HEALTH_URL"
echo ""

# Boucle de tentatives (utile quand l'app vient juste de démarrer)
for i in $(seq 1 $MAX_TENTATIVES); do
    echo "   Tentative $i/$MAX_TENTATIVES..."

    # curl -s : silencieux (pas de barre de progression)
    # -o      : redirige le corps vers un fichier temporaire
    # -w      : retourne le code HTTP
    HTTP_CODE=$(curl -s -o /tmp/health_response.json \
        -w "%{http_code}" "$HEALTH_URL")

    if [ "$HTTP_CODE" = "200" ]; then
        echo ""
        echo "Service opérationnel (HTTP $HTTP_CODE)"
        echo ""
        echo "── Détails ──────────────────────────────────────────"
        # Affiche la réponse JSON formatée si jq est disponible
        if command -v jq &>/dev/null; then
            cat /tmp/health_response.json | jq .
        else
            cat /tmp/health_response.json
        fi
        echo ""
        echo "── Test API ─────────────────────────────────────────"
        echo "   GET $API_URL"
        curl -s "$API_URL" | head -c 300
        echo ""
        exit 0
    else
        echo "    Service non disponible (HTTP $HTTP_CODE), attente $DELAI s..."
        sleep $DELAI
    fi
done

echo ""
echo " Le service ne répond pas après $MAX_TENTATIVES tentatives."
echo "   Vérifiez les logs avec : ./scripts/logs.sh"
exit 1