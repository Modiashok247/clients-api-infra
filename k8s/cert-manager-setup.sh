# Cert-Manager Installation Script
# This script installs cert-manager for Let's Encrypt certificate management

# Install cert-manager
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.2/cert-manager.yaml

# Wait for cert-manager to be ready
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=cert-manager -n cert-manager --timeout=120s

# Verify installation
kubectl get pods -n cert-manager
kubectl get crd | grep cert-manager

echo "Cert-manager installed successfully!"
echo "You can now apply the ClusterIssuer manifests."
