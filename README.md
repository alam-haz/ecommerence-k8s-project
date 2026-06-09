# ecommerce-k8s-project

A microservices e-commerce platform deployed on Kubernetes using Kind for local development.

## Services

| Service | Port | Description |
|---------|------|-------------|
| user-service | 8001 | User registration & auth |
| product-service | 8002 | Product catalog |
| order-service | 8003 | Order management |

## Prerequisites

- Docker
- [Kind](https://kind.sigs.k8s.io/)
- kubectl
- Python 3.11+

## Quick Start

### Local (Docker Compose)

```bash
docker-compose up --build
```

### Kubernetes (Kind)

```bash
# Create cluster
kind create cluster --config kind-config.yaml

# Apply manifests in order
kubectl apply -f kubernetes/00-namespace.yaml
kubectl apply -f kubernetes/01-secrets.yaml
kubectl apply -f kubernetes/02-configmap.yaml
kubectl apply -f kubernetes/03-postgres/
kubectl apply -f kubernetes/04-services/
kubectl apply -f kubernetes/05-deployments/
kubectl apply -f kubernetes/06-autoscaling/
kubectl apply -f kubernetes/07-network-policies/
kubectl apply -f kubernetes/08-ingress/
kubectl apply -f kubernetes/09-monitoring/
```

## Project Structure

```
ecommerce-k8s-project/
├── .github/workflows/   # CI pipeline
├── services/            # Microservice source code
├── database/            # SQL schema and seed data
└── kubernetes/          # K8s manifests
```
