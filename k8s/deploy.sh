#!/bin/bash

echo "🚀 Déploiement Kayon sur Kubernetes"

# Build Docker image
echo "📦 Construction de l'image Docker..."
cd Kayon.Backend
docker build -t kayon-api:latest -f Kayon.Api/Dockerfile .
cd ..

# Apply Kubernetes manifests
echo "🔧 Application des manifests Kubernetes..."
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/mongodb-config.yaml
kubectl apply -f k8s/mongodb.yaml
kubectl apply -f k8s/kayon-api.yaml

# Wait for deployments
echo "⏳ Attente du déploiement..."
kubectl wait --for=condition=available --timeout=300s deployment/mongodb -n kayon
kubectl wait --for=condition=available --timeout=300s deployment/kayon-api -n kayon

# Get service info
echo "📋 Informations des services:"
kubectl get services -n kayon

echo "✅ Déploiement terminé!"
echo "🌐 API accessible via: kubectl port-forward service/kayon-api-service 5000:80 -n kayon"