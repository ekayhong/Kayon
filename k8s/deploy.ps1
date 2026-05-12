# Déploiement Kayon sur Kubernetes
Write-Host "🚀 Déploiement Kayon sur Kubernetes" -ForegroundColor Green

# Build Docker image
Write-Host "📦 Construction de l'image Docker..." -ForegroundColor Yellow
Set-Location Kayon.Backend
docker build -t kayon-api:latest -f Kayon.Api/Dockerfile .
Set-Location ..

# Apply Kubernetes manifests
Write-Host "🔧 Application des manifests Kubernetes..." -ForegroundColor Yellow
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/mongodb-config.yaml
kubectl apply -f k8s/mongodb.yaml
kubectl apply -f k8s/kayon-api.yaml

# Wait for deployments
Write-Host "⏳ Attente du déploiement..." -ForegroundColor Yellow
kubectl wait --for=condition=available --timeout=300s deployment/mongodb -n kayon
kubectl wait --for=condition=available --timeout=300s deployment/kayon-api -n kayon

# Get service info
Write-Host "📋 Informations des services:" -ForegroundColor Cyan
kubectl get services -n kayon

Write-Host "✅ Déploiement terminé!" -ForegroundColor Green
Write-Host "🌐 API accessible via: kubectl port-forward service/kayon-api-service 5000:80 -n kayon" -ForegroundColor Cyan