#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="portfolio"
NAMESPACE="argocd"
RELEASE_NAME="argocd"
CHART="argo/argo-cd"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

log()  { echo -e "${GREEN}[INFO]${NC} $1"; }
err()  { echo -e "${RED}[ERROR]${NC} $1" >&2; exit 1; }

# 1. Verificar dependências
log "Verificando dependências..."
for cmd in helm kubectl kind; do
  command -v "$cmd" &>/dev/null || err "$cmd não encontrado. Instale antes de continuar."
done
log "Dependências OK."

# 2. Criar cluster Kind (idempotente)
if kind get clusters 2>/dev/null | grep -q "^${CLUSTER_NAME}$"; then
  log "Cluster Kind '${CLUSTER_NAME}' já existe. Pulando criação."
else
  log "Criando cluster Kind '${CLUSTER_NAME}'..."
  kind create cluster --name "$CLUSTER_NAME"
fi

# 3. Adicionar repo Helm argo
log "Configurando Helm repos..."
helm repo add argo https://argoproj.github.io/argo-helm 2>/dev/null || true
helm repo update

# 4. Instalar ArgoCD via Helm (idempotente)
log "Instalando ArgoCD no namespace '${NAMESPACE}'..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install "$RELEASE_NAME" "$CHART" \
  --namespace "$NAMESPACE" \
  --values "${PROJECT_DIR}/argocd/install-values.yaml" \
  --wait \
  --timeout 8m

# 5. Aguardar ArgoCD server ficar pronto
log "Aguardando ArgoCD server ficar pronto..."
kubectl rollout status deployment/argocd-server -n "$NAMESPACE" --timeout=3m

# 6. Aplicar Root App (App of Apps)
log "Aplicando Root App..."
kubectl apply -f "${PROJECT_DIR}/apps/root-app.yaml"

# 7. Obter senha inicial do admin
ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" 2>/dev/null | base64 -d 2>/dev/null || echo "admin123")

# 8. Instruções finais
echo ""
echo "=============================================="
echo " GitOps com ArgoCD — Setup Concluído!"
echo "=============================================="
echo ""
echo "Port-forward para ArgoCD UI:"
echo "  kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo ""
echo "Acesso: http://localhost:8080"
echo "Usuário: admin"
echo "Senha:   ${ARGOCD_PASSWORD}"
echo ""
echo "Port-forward para podinfo (após sync):"
echo "  kubectl port-forward svc/podinfo -n podinfo-dev 9898:9898"
echo "  kubectl port-forward svc/podinfo -n podinfo-staging 9899:9898"
echo "  kubectl port-forward svc/podinfo -n podinfo-prod 9900:9898"
echo ""
echo "Verificar status das apps:"
echo "  kubectl get applications -n argocd"
echo "  kubectl get pods -n podinfo-dev"
echo "  kubectl get pods -n podinfo-staging"
echo "  kubectl get pods -n podinfo-prod"
echo "=============================================="
