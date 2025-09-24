#!/bin/bash

# Complete Deployment Script for Clients API
# This script deploys the entire Clients API stack to Kubernetes

set -e

echo "🚀 Starting Clients API deployment..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed or not in PATH"
    exit 1
fi

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cannot connect to Kubernetes cluster"
    exit 1
fi

echo "✅ Kubernetes cluster is accessible"

# Create namespace first
echo "📦 Creating namespace..."
kubectl apply -f k8s/namespace.yaml

# Install cert-manager if not already installed
echo "🔐 Installing cert-manager..."
if ! kubectl get namespace cert-manager &> /dev/null; then
    kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.2/cert-manager.yaml
    echo "⏳ Waiting for cert-manager to be ready..."
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=cert-manager -n cert-manager --timeout=120s
else
    echo "✅ Cert-manager already installed"
fi

# Install NGINX Ingress Controller if not already installed
echo "🌐 Installing NGINX Ingress Controller..."
if ! kubectl get namespace ingress-nginx &> /dev/null; then
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
    echo "⏳ Waiting for NGINX Ingress Controller to be ready..."
    kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=120s
else
    echo "✅ NGINX Ingress Controller already installed"
fi

# Apply MongoDB resources
echo "🍃 Deploying MongoDB..."
kubectl apply -f k8s/mongodb-secret.yaml
kubectl apply -f k8s/mongodb-pvc.yaml
kubectl apply -f k8s/mongodb-deployment.yaml
kubectl apply -f k8s/services.yaml

# Wait for MongoDB to be ready
echo "⏳ Waiting for MongoDB to be ready..."
kubectl wait --for=condition=ready pod -l app=mongodb -n clients-api --timeout=120s

# Apply certificate issuer
echo "🔒 Setting up Let's Encrypt issuer..."
kubectl apply -f k8s/cert-manager-issuer.yaml

# Apply certificate
echo "📜 Creating SSL certificate..."
kubectl apply -f k8s/certificate.yaml

# Apply Clients API deployment
echo "🚀 Deploying Clients API..."
kubectl apply -f k8s/deployment.yaml

# Apply Load Balancer
echo "⚖️ Setting up Load Balancer..."
kubectl apply -f k8s/loadbalancer.yaml

# Apply Ingress
echo "🌐 Setting up Ingress..."
kubectl apply -f k8s/ingress.yaml

# Wait for Clients API to be ready
echo "⏳ Waiting for Clients API to be ready..."
kubectl wait --for=condition=ready pod -l app=clients-api -n clients-api --timeout=120s

# Display deployment status
echo ""
echo "🎉 Deployment completed successfully!"
echo ""
echo "📊 Deployment Status:"
kubectl get pods -n clients-api
echo ""
kubectl get services -n clients-api
echo ""
kubectl get ingress -n clients-api
echo ""
kubectl get certificates -n clients-api

# Get Load Balancer IP
echo ""
echo "🌐 Load Balancer Information:"
kubectl get service clients-api-loadbalancer -n clients-api

echo ""
echo "✅ Clients API is now deployed and accessible!"
echo "🔗 API Endpoint: https://clients.api.deltacapita.com"
echo "📋 To check certificate status: kubectl describe certificate clients-api-tls -n clients-api"
