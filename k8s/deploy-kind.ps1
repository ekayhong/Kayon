# Déploiement avec Kind (Kubernetes in Docker)
Write-Host "🐳 Création cluster Kind..." -ForegroundColor Green

# Créer cluster Kind
kind create cluster --config k8s/kind-config.yaml

# Build et load image dans Kind
Write-Host "📦 Build et chargement de l'image..." -ForegroundColor Yellow
Set-Location Kayon.Backend
docker build -t kayon-api:latest -f Kayon.Api/Dockerfile .
Set-Location ..
kind load docker-image kayon-api:latest --name kayon-cluster

# Déployer
Write-Host "🚀 Déploiement..." -ForegroundColor Yellow
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/mongodb-config.yaml
kubectl apply -f k8s/mongodb.yaml
kubectl apply -f k8s/kayon-api.yaml

Write-Host "✅ API disponible sur http://localhost:5000/api" -ForegroundColor Green