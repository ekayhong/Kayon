#!/bin/bash

echo "🗑️ Suppression du déploiement Kayon"

kubectl delete -f k8s/kayon-api.yaml
kubectl delete -f k8s/mongodb.yaml  
kubectl delete -f k8s/mongodb-config.yaml
kubectl delete -f k8s/namespace.yaml

echo "✅ Nettoyage terminé!"