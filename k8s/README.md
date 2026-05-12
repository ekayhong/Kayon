# Déploiement Kubernetes - Kayon

## Prérequis
- Kubernetes cluster (minikube, Docker Desktop, etc.)
- kubectl configuré
- Docker

## Déploiement rapide

### Windows:
```powershell
.\k8s\deploy.ps1
```

### Linux/Mac:
```bash
chmod +x k8s/deploy.sh
./k8s/deploy.sh
```

## Déploiement manuel

1. **Créer le namespace:**
```bash
kubectl apply -f k8s/namespace.yaml
```

2. **Déployer MongoDB:**
```bash
kubectl apply -f k8s/mongodb-config.yaml
kubectl apply -f k8s/mongodb.yaml
```

3. **Build et déployer l'API:**
```bash
cd Kayon.Backend
docker build -t kayon-api:latest -f Kayon.Api/Dockerfile .
cd ..
kubectl apply -f k8s/kayon-api.yaml
```

## Accès aux services

### API Kayon:
```bash
kubectl port-forward service/kayon-api-service 5000:80 -n kayon
```
API disponible sur: http://localhost:5000/api

### MongoDB (debug):
```bash
kubectl port-forward service/mongodb-service 27017:27017 -n kayon
```

### Services locaux (Docker Compose)
Ce guide Kubernetes ne deploie pas RabbitMQ ni Mongo Express. En local via Docker Compose:
- RabbitMQ UI: http://localhost:15672 (admin: kayon / kayon)
- Mongo Express: http://localhost:8082 (kayon / kayon)

## Vérification du déploiement

```bash
# Status des pods
kubectl get pods -n kayon

# Logs de l'API
kubectl logs -f deployment/kayon-api -n kayon

# Logs MongoDB
kubectl logs -f deployment/mongodb -n kayon
```

## Configuration Flutter

Mettre à jour `api_constants.dart`:
```dart
static const String baseUrl = 'http://localhost:5000/api';
```

## Nettoyage

```bash
./k8s/cleanup.sh
```

## Architecture déployée

- **MongoDB**: Base de données avec données de test
- **Kayon API**: 2 réplicas avec load balancer
- **Persistent Volume**: Stockage MongoDB persistant
- **Secrets**: JWT token sécurisé
- **Health Checks**: Monitoring automatique