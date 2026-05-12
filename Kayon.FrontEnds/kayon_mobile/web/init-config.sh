#!/bin/sh
# Script d'init pour choisir le bon fichier de config selon l'environnement
# Usage : ./init-config.sh [local|prod]

if [ "$1" = "local" ]; then
  cp /usr/share/nginx/html/config.local.js /usr/share/nginx/html/config.js
  echo "Config locale appliquée."
else
  cp /usr/share/nginx/html/config.js /usr/share/nginx/html/config.js
  echo "Config prod appliquée."
fi
