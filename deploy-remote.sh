#!/bin/bash
# Usage : bash deploy-remote.sh   (lit ./deploy.conf)
set -e

CONF="$(dirname "${BASH_SOURCE[0]}")/deploy.conf"
[ -f "$CONF" ] || { echo "ERREUR: deploy.conf absent (copie deploy.conf.example)"; exit 1; }
source "$CONF"

REMOTE_TMP="/tmp/deploy-vitalis"
APP_DIR="/var/www/vitalis"
PORT="${VPS_PORT:-22}"
TARGET="${VPS_USER}@${VPS_HOST}"

# FILES=(deploy-vitalis.sh docker-compose.yml .env Dockerfile .dockerignore docker-entrypoint.sh nginx-vitalis.conf "$BACKUP_SQL")
FILES=(deploy-vitalis.sh docker-compose.yml .env Dockerfile .dockerignore docker-entrypoint.sh nginx-vitalis.conf)

echo "==> Vérification des fichiers locaux"
for f in "${FILES[@]}"; do
    [ -f "$f" ] || { echo "ERREUR: $f introuvable"; exit 1; }
done

# Script exécuté sur le VPS (généré localement, variables déjà résolues)
cat > .remote-run.sh <<EOF
#!/bin/bash
set -e
cd $REMOTE_TMP
sed -i 's/\r\$//' deploy-vitalis.sh docker-entrypoint.sh nginx-vitalis.conf .env
mkdir -p $APP_DIR
if [ -d "$APP_DIR/.git" ]; then
    git -C $APP_DIR pull
else
    git clone $REPO $APP_DIR
fi
bash deploy-vitalis.sh
EOF

echo "==> Envoi des fichiers"
ssh -p "$PORT" "$TARGET" "mkdir -p $REMOTE_TMP && chmod 700 $REMOTE_TMP"
scp -P "$PORT" "${FILES[@]}" .remote-run.sh "$TARGET:$REMOTE_TMP/"
rm -f .remote-run.sh

echo "==> Déploiement sur le VPS (sudo demandera le mot de passe)"
ssh -t -p "$PORT" "$TARGET" "chmod 600 $REMOTE_TMP/.env && sudo bash $REMOTE_TMP/.remote-run.sh"

echo "==> Terminé"
echo "Nettoyage conseillé : ssh -p $PORT $TARGET 'rm -rf $REMOTE_TMP'"
