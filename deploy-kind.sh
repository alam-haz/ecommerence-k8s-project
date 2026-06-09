#!/bin/bash

set -e

echo "======================================"
echo "E-commerce K8s Deployment on KIND"
echo "======================================"

# Step 1: Create KIND cluster
echo -e "\n[1/8] Creating KIND cluster..."
kind create cluster --config kind-config.yaml || echo "Cluster already exists, continuing..."

# Step 2: Install NGINX Ingress Controller
echo -e "\n[2/8] Installing NGINX Ingress..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
echo "Waiting for ingress controller..."
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=300s

# Step 3: Install Prometheus Stack (includes Grafana)
echo -e "\n[3/8] Installing Prometheus & Grafana..."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts || true
helm repo update
kubectl create namespace monitoring || true
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
  --set grafana.adminPassword=admin \
  --wait

# Step 4: Build and load Docker images into KIND
echo -e "\n[4/8] Building Docker images..."
docker build -t user-service:local ./services/user-service
docker build -t product-service:local ./services/product-service
docker build -t order-service:local ./services/order-service

echo "Loading images into KIND cluster..."
kind load docker-image user-service:local --name ecommerce
kind load docker-image product-service:local --name ecommerce
kind load docker-image order-service:local --name ecommerce

# Step 5: Apply Kubernetes manifests
echo -e "\n[5/8] Applying Kubernetes manifests..."
kubectl apply -f kubernetes/00-namespace.yaml
kubectl apply -f kubernetes/01-secrets.yaml
kubectl apply -f kubernetes/02-configmap.yaml
kubectl apply -f kubernetes/03-postgres/
echo "Waiting for Postgres to be ready..."
kubectl wait --namespace ecommerce \
  --for=condition=ready pod \
  --selector=app=postgres \
  --timeout=300s

kubectl apply -f kubernetes/04-services/
kubectl apply -f kubernetes/05-deployments/
echo "Waiting for services to be ready..."
kubectl wait --namespace ecommerce \
  --for=condition=ready pod \
  --selector=app=user-service \
  --timeout=300s

kubectl apply -f kubernetes/06-autoscaling/
kubectl apply -f kubernetes/08-ingress/
kubectl apply -f kubernetes/09-monitoring/

# Step 6: Initialize database schema
echo -e "\n[6/8] Initializing database..."
kubectl exec -n ecommerce deployment/postgres -- psql -U ecommerce -d ecommerce -c "$(cat database/schema.sql)" || true
kubectl exec -n ecommerce deployment/postgres -- psql -U ecommerce -d ecommerce -c "$(cat database/seed.sql)" || true

# Step 7: Port forward for access
echo -e "\n[7/8] Setting up port forwards..."
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80 > /dev/null 2>&1 &
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090 > /dev/null 2>&1 &

# Step 8: Display access info
echo -e "\n[8/8] ======================================"
echo "Deployment Complete!"
echo "======================================"
echo ""
echo "📊 GRAFANA:"
echo "   URL: http://localhost:3000"
echo "   Username: admin"
echo "   Password: admin"
echo ""
echo "📈 PROMETHEUS:"
echo "   URL: http://localhost:9090"
echo ""
echo "🌐 SERVICES (via Ingress - add to /etc/hosts):"
echo "   echo '127.0.0.1 ecommerce.local' >> /etc/hosts"
echo "   http://ecommerce.local/users/health"
echo "   http://ecommerce.local/products/health"
echo "   http://ecommerce.local/orders/health"
echo ""
echo "🔍 USEFUL COMMANDS:"
echo "   kubectl get pods -n ecommerce"
echo "   kubectl logs -n ecommerce deployment/user-service -f"
echo "   kubectl get svc -n monitoring"
echo ""
echo "🧹 CLEANUP:"
echo "   kind delete cluster --name ecommerce"
echo "======================================"
