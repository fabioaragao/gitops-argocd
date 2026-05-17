# GitOps com ArgoCD — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deploy ArgoCD em Kind com App of Apps + ApplicationSet (directory generator) gerenciando podinfo nos ambientes dev/staging/prod, demonstrando o ciclo GitOps completo.

**Architecture:** ArgoCD instalado via Helm no Kind. Um Root App (App of Apps) aponta para `apps/children/`. O ApplicationSet nessa pasta usa directory generator para escanear `environments/*/podinfo/` e criar automaticamente uma Application por ambiente. Cada Application deploya podinfo com versão e replicas específicas via subchart Helm.

**Tech Stack:** Kind, ArgoCD v2.13 (chart `argo/argo-cd`), ApplicationSet (built-in no ArgoCD v2+), podinfo chart (`https://stefanprodan.github.io/podinfo`), bash, kubectl, helm v3

---

## Mapa de Arquivos

| Arquivo | Responsabilidade |
|---------|-----------------|
| `argocd/install-values.yaml` | Helm values do ArgoCD: TLS off, resources para Kind |
| `apps/root-app.yaml` | App of Apps: Application que aponta para `apps/children/` |
| `apps/children/appset-podinfo.yaml` | ApplicationSet com directory generator |
| `environments/dev/podinfo/Chart.yaml` | Subchart declaration: podinfo v6.0.0 |
| `environments/dev/podinfo/values.yaml` | 1 replica, tag v6.0.0 |
| `environments/staging/podinfo/Chart.yaml` | Subchart declaration: podinfo v6.3.0 |
| `environments/staging/podinfo/values.yaml` | 2 replicas, tag v6.3.0 |
| `environments/prod/podinfo/Chart.yaml` | Subchart declaration: podinfo v6.7.0 |
| `environments/prod/podinfo/values.yaml` | 3 replicas, tag v6.7.0 |
| `scripts/setup.sh` | Setup idempotente: Kind + ArgoCD + root-app |
| `docs/adding-environments.md` | Guia: adicionar novo ambiente via pasta |
| `README.md` | Pré-requisitos, arquitetura, uso, demo GitOps |
| `openspec/changes/gitops-argocd/` | Specs e tasks do projeto |

---

## Task 1: Inicialização do Projeto

**Files:**
- Create: `openspec/changes/gitops-argocd/proposal.md`
- Create: `openspec/changes/gitops-argocd/design.md`
- Create: `openspec/changes/gitops-argocd/tasks.md`
- Create: `openspec/changes/gitops-argocd/specs/argocd-setup/spec.md`
- Create: `openspec/changes/gitops-argocd/specs/app-of-apps/spec.md`
- Create: `openspec/changes/gitops-argocd/specs/applicationset/spec.md`

- [ ] **Step 1: Verificar que está na pasta certa**

```bash
ls /home/fabio/DevOps/Projetos/Portifolio/
# Deve mostrar: projeto-01-k8s-monitoring  projeto-02-gitops-argocd
```

- [ ] **Step 2: Inicializar git no projeto 2**

```bash
cd /home/fabio/DevOps/Projetos/Portifolio/projeto-02-gitops-argocd
git init
git config user.name "Fabio Aragao"
git config user.email "fabioaragaoti@gmail.com"
```

Expected: `Initialized empty Git repository in .../projeto-02-gitops-argocd/.git/`

- [ ] **Step 3: Criar estrutura de diretórios**

```bash
mkdir -p argocd
mkdir -p apps/children
mkdir -p environments/dev/podinfo
mkdir -p environments/staging/podinfo
mkdir -p environments/prod/podinfo
mkdir -p scripts
mkdir -p docs/superpowers/plans
mkdir -p docs/superpowers/specs
mkdir -p openspec/changes/gitops-argocd/specs/argocd-setup
mkdir -p openspec/changes/gitops-argocd/specs/app-of-apps
mkdir -p openspec/changes/gitops-argocd/specs/applicationset
```

- [ ] **Step 4: Inicializar OpenSpec**

```bash
cd /home/fabio/DevOps/Projetos/Portifolio/projeto-02-gitops-argocd
~/.local/bin/openspec init --tools claude
```

Expected: cria `openspec/` com estrutura base. Se já existir (a pasta foi criada no step anterior), o comando deve completar sem erro.

- [ ] **Step 5: Criar change gitops-argocd no OpenSpec**

```bash
~/.local/bin/openspec new change "gitops-argocd"
```

Expected: cria `openspec/changes/gitops-argocd/` com arquivos base.

- [ ] **Step 6: Escrever `openspec/changes/gitops-argocd/proposal.md`**

```markdown
# Proposal: GitOps com ArgoCD

## Visão Geral

Projeto de portfólio demonstrando GitOps profissional com ArgoCD em cluster Kind local.
Usa o pattern App of Apps para bootstrapping e ApplicationSet com directory generator
para gerenciar múltiplos ambientes automaticamente.

## Stack

- Kind (cluster local)
- ArgoCD v2.13 via Helm
- ApplicationSet (built-in)
- podinfo chart (stefanprodan) como app demo
- Ambientes: dev / staging / prod

## Objetivos

- Demonstrar o ciclo GitOps: push no Git → ArgoCD sincroniza automaticamente
- Mostrar App of Apps pattern para bootstrapping
- Mostrar ApplicationSet para multi-environment automation
- Setup 100% reproduzível via script idempotente
```

- [ ] **Step 7: Escrever `openspec/changes/gitops-argocd/tasks.md`**

```markdown
## 1. ArgoCD

- [ ] 1.1 Criar `argocd/install-values.yaml` com TLS off e resources para Kind

## 2. App of Apps

- [ ] 2.1 Criar `apps/root-app.yaml` com sync automated + selfHeal
- [ ] 2.2 Criar `apps/children/appset-podinfo.yaml` com directory generator

## 3. Environments

- [ ] 3.1 Criar `environments/dev/podinfo/Chart.yaml` e `values.yaml` (v6.0.0, 1 replica)
- [ ] 3.2 Criar `environments/staging/podinfo/Chart.yaml` e `values.yaml` (v6.3.0, 2 replicas)
- [ ] 3.3 Criar `environments/prod/podinfo/Chart.yaml` e `values.yaml` (v6.7.0, 3 replicas)

## 4. Script de Setup

- [ ] 4.1 Criar `scripts/setup.sh` idempotente com verificação de dependências
- [ ] 4.2 Adicionar criação do cluster Kind
- [ ] 4.3 Adicionar instalação do ArgoCD via Helm
- [ ] 4.4 Adicionar apply do root-app.yaml
- [ ] 4.5 Exibir instruções de port-forward ao final

## 5. Documentação

- [ ] 5.1 Criar `docs/adding-environments.md`
- [ ] 5.2 Criar `README.md`

## 6. Validação

- [ ] 6.1 Criar repo GitHub e push do código
- [ ] 6.2 Executar `./scripts/setup.sh` e confirmar todos os pods Running
- [ ] 6.3 Confirmar ArgoCD UI em `localhost:8080` com 3 apps Synced/Healthy
- [ ] 6.4 Demonstrar GitOps: mudar tag em prod → push → ArgoCD sincroniza
- [ ] 6.5 Cleanup: `kind delete cluster --name portfolio`
```

- [ ] **Step 8: Escrever specs de requisitos**

Criar `openspec/changes/gitops-argocd/specs/argocd-setup/spec.md`:

```markdown
### Requirement: argocd-helm-install

O ArgoCD SHALL ser instalado via Helm no namespace `argocd`.

#### Scenario: ArgoCD acessível

WHEN port-forward está ativo em `localhost:8080`
THEN a UI do ArgoCD SHALL estar disponível sem TLS error

### Requirement: idempotent-setup

O `scripts/setup.sh` SHALL ser idempotente.

#### Scenario: re-execução sem erro

WHEN `./scripts/setup.sh` é executado novamente
THEN SHALL completar sem erros usando `helm upgrade --install`

### Requirement: dependency-check

O `setup.sh` SHALL verificar dependências antes de executar.

#### Scenario: dependência ausente

WHEN `helm`, `kubectl` ou `kind` não estão instalados
THEN o script SHALL exibir erro claro e encerrar com código não-zero
```

Criar `openspec/changes/gitops-argocd/specs/app-of-apps/spec.md`:

```markdown
### Requirement: root-app-bootstrap

O Root App SHALL ser o único recurso aplicado manualmente.

#### Scenario: bootstrapping completo

WHEN `kubectl apply -f apps/root-app.yaml` é executado
THEN o ArgoCD SHALL criar automaticamente o ApplicationSet em `apps/children/`

### Requirement: automated-sync

O Root App SHALL ter sync policy automated com selfHeal.

#### Scenario: drift detectado

WHEN um recurso em `apps/children/` é modificado manualmente no cluster
THEN o ArgoCD SHALL restaurar o estado definido no Git
```

Criar `openspec/changes/gitops-argocd/specs/applicationset/spec.md`:

```markdown
### Requirement: directory-generator

O ApplicationSet SHALL usar git directory generator apontando para `environments/*/podinfo/`.

#### Scenario: nova pasta detectada

WHEN uma nova pasta `environments/canary/podinfo/` é criada e commitada
THEN o ArgoCD SHALL criar automaticamente uma Application `podinfo-canary`

### Requirement: namespace-per-env

Cada Application SHALL deployar no namespace `podinfo-<ambiente>` com CreateNamespace=true.

#### Scenario: namespace criado automaticamente

WHEN a Application `podinfo-dev` é criada pelo ApplicationSet
THEN o namespace `podinfo-dev` SHALL ser criado automaticamente
```

- [ ] **Step 9: Commit inicial**

```bash
git add .
git commit -m "chore: initialize project structure and openspec"
```

---

## Task 2: ArgoCD Helm Values

**Files:**
- Create: `argocd/install-values.yaml`

- [ ] **Step 1: Validar que o arquivo não existe ainda**

```bash
ls argocd/
```

Expected: pasta vazia ou inexistente (apenas o diretório criado no Task 1).

- [ ] **Step 2: Criar `argocd/install-values.yaml`**

```yaml
# ArgoCD Helm values para Kind local — TLS desabilitado, resources reduzidos
configs:
  params:
    server.insecure: "true"

server:
  resources:
    requests:
      memory: "128Mi"
      cpu: "50m"
    limits:
      memory: "256Mi"
      cpu: "200m"

controller:
  resources:
    requests:
      memory: "256Mi"
      cpu: "100m"
    limits:
      memory: "512Mi"
      cpu: "500m"

repoServer:
  resources:
    requests:
      memory: "128Mi"
      cpu: "50m"
    limits:
      memory: "256Mi"
      cpu: "200m"

applicationSet:
  resources:
    requests:
      memory: "64Mi"
      cpu: "25m"
    limits:
      memory: "128Mi"
      cpu: "100m"

dex:
  enabled: false

notifications:
  enabled: false

redis:
  resources:
    requests:
      memory: "64Mi"
      cpu: "25m"
    limits:
      memory: "128Mi"
      cpu: "100m"
```

- [ ] **Step 3: Validar sintaxe YAML**

```bash
python3 -c "import yaml; yaml.safe_load(open('argocd/install-values.yaml')); print('VALID')"
```

Expected: `VALID`

- [ ] **Step 4: Commit**

```bash
git add argocd/install-values.yaml
git commit -m "feat: add ArgoCD Helm values for Kind"
```

---

## Task 3: Root App (App of Apps)

**Files:**
- Create: `apps/root-app.yaml`

- [ ] **Step 1: Criar `apps/root-app.yaml`**

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: root-app
  namespace: argocd
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  project: default
  source:
    repoURL: https://github.com/fabioaragao/gitops-argocd
    targetRevision: HEAD
    path: apps/children
  destination:
    server: https://kubernetes.default.svc
    namespace: argocd
  syncPolicy:
    automated:
      selfHeal: true
      prune: true
```

- [ ] **Step 2: Validar sintaxe YAML**

```bash
python3 -c "import yaml; yaml.safe_load(open('apps/root-app.yaml')); print('VALID')"
```

Expected: `VALID`

- [ ] **Step 3: Confirmar campos obrigatórios presentes**

```bash
python3 -c "
import yaml
doc = yaml.safe_load(open('apps/root-app.yaml'))
assert doc['apiVersion'] == 'argoproj.io/v1alpha1'
assert doc['kind'] == 'Application'
assert doc['spec']['source']['path'] == 'apps/children'
assert doc['spec']['syncPolicy']['automated']['selfHeal'] == True
assert doc['spec']['syncPolicy']['automated']['prune'] == True
print('ALL ASSERTIONS PASSED')
"
```

Expected: `ALL ASSERTIONS PASSED`

- [ ] **Step 4: Commit**

```bash
git add apps/root-app.yaml
git commit -m "feat: add root app (App of Apps)"
```

---

## Task 4: ApplicationSet com Directory Generator

**Files:**
- Create: `apps/children/appset-podinfo.yaml`

- [ ] **Step 1: Criar `apps/children/appset-podinfo.yaml`**

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: podinfo
  namespace: argocd
spec:
  generators:
    - git:
        repoURL: https://github.com/fabioaragao/gitops-argocd
        revision: HEAD
        directories:
          - path: environments/*/podinfo
  template:
    metadata:
      name: "podinfo-{{path[1]}}"
    spec:
      project: default
      source:
        repoURL: https://github.com/fabioaragao/gitops-argocd
        targetRevision: HEAD
        path: "{{path}}"
      destination:
        server: https://kubernetes.default.svc
        namespace: "podinfo-{{path[1]}}"
      syncPolicy:
        automated:
          selfHeal: true
          prune: true
        syncOptions:
          - CreateNamespace=true
```

**Nota sobre `path[1]`:** O directory generator preenche variáveis de path. Para `environments/dev/podinfo`:
- `{{path}}` = `environments/dev/podinfo` (usado no source.path)
- `{{path[1]}}` = `dev` (segmento índice 1, usado no nome e namespace)

- [ ] **Step 2: Validar sintaxe YAML**

```bash
python3 -c "import yaml; yaml.safe_load(open('apps/children/appset-podinfo.yaml')); print('VALID')"
```

Expected: `VALID`

- [ ] **Step 3: Confirmar campos do generator e template**

```bash
python3 -c "
import yaml
doc = yaml.safe_load(open('apps/children/appset-podinfo.yaml'))
assert doc['kind'] == 'ApplicationSet'
gen = doc['spec']['generators'][0]['git']
assert gen['directories'][0]['path'] == 'environments/*/podinfo'
tmpl = doc['spec']['template']['spec']
assert 'podinfo-{{path[1]}}' in doc['spec']['template']['metadata']['name']
assert tmpl['destination']['namespace'] == 'podinfo-{{path[1]}}'
assert tmpl['syncPolicy']['syncOptions'] == ['CreateNamespace=true']
print('ALL ASSERTIONS PASSED')
"
```

Expected: `ALL ASSERTIONS PASSED`

- [ ] **Step 4: Commit**

```bash
git add apps/children/appset-podinfo.yaml
git commit -m "feat: add ApplicationSet with directory generator"
```

---

## Task 5: Environment Charts (dev / staging / prod)

**Files:**
- Create: `environments/dev/podinfo/Chart.yaml`
- Create: `environments/dev/podinfo/values.yaml`
- Create: `environments/staging/podinfo/Chart.yaml`
- Create: `environments/staging/podinfo/values.yaml`
- Create: `environments/prod/podinfo/Chart.yaml`
- Create: `environments/prod/podinfo/values.yaml`

O ArgoCD roda `helm dependency update` automaticamente ao sincronizar um chart com dependências. Não é necessário commitar `Chart.lock` ou a pasta `charts/`.

- [ ] **Step 1: Criar `environments/dev/podinfo/Chart.yaml`**

```yaml
apiVersion: v2
name: podinfo-dev
description: podinfo deployment for dev environment
type: application
version: 1.0.0
dependencies:
  - name: podinfo
    version: "6.0.0"
    repository: "https://stefanprodan.github.io/podinfo"
```

- [ ] **Step 2: Criar `environments/dev/podinfo/values.yaml`**

```yaml
podinfo:
  replicaCount: 1
  image:
    tag: "6.0.0"
  resources:
    requests:
      memory: "32Mi"
      cpu: "10m"
    limits:
      memory: "64Mi"
      cpu: "100m"
```

- [ ] **Step 3: Criar `environments/staging/podinfo/Chart.yaml`**

```yaml
apiVersion: v2
name: podinfo-staging
description: podinfo deployment for staging environment
type: application
version: 1.0.0
dependencies:
  - name: podinfo
    version: "6.3.0"
    repository: "https://stefanprodan.github.io/podinfo"
```

- [ ] **Step 4: Criar `environments/staging/podinfo/values.yaml`**

```yaml
podinfo:
  replicaCount: 2
  image:
    tag: "6.3.0"
  resources:
    requests:
      memory: "32Mi"
      cpu: "10m"
    limits:
      memory: "64Mi"
      cpu: "100m"
```

- [ ] **Step 5: Criar `environments/prod/podinfo/Chart.yaml`**

```yaml
apiVersion: v2
name: podinfo-prod
description: podinfo deployment for prod environment
type: application
version: 1.0.0
dependencies:
  - name: podinfo
    version: "6.7.0"
    repository: "https://stefanprodan.github.io/podinfo"
```

- [ ] **Step 6: Criar `environments/prod/podinfo/values.yaml`**

```yaml
podinfo:
  replicaCount: 3
  image:
    tag: "6.7.0"
  resources:
    requests:
      memory: "32Mi"
      cpu: "10m"
    limits:
      memory: "64Mi"
      cpu: "100m"
```

- [ ] **Step 7: Validar todos os arquivos YAML**

```bash
for f in environments/*/podinfo/Chart.yaml environments/*/podinfo/values.yaml; do
  python3 -c "import yaml; yaml.safe_load(open('$f')); print('VALID: $f')"
done
```

Expected: 6 linhas `VALID: environments/.../...`

- [ ] **Step 8: Confirmar versões distintas por ambiente**

```bash
python3 -c "
import yaml
versions = {}
for env in ['dev', 'staging', 'prod']:
    chart = yaml.safe_load(open(f'environments/{env}/podinfo/Chart.yaml'))
    vals = yaml.safe_load(open(f'environments/{env}/podinfo/values.yaml'))
    version = chart['dependencies'][0]['version']
    replicas = vals['podinfo']['replicaCount']
    versions[env] = (version, replicas)
    print(f'{env}: podinfo v{version}, {replicas} replica(s)')

assert versions['dev'][0] == '6.0.0' and versions['dev'][1] == 1
assert versions['staging'][0] == '6.3.0' and versions['staging'][1] == 2
assert versions['prod'][0] == '6.7.0' and versions['prod'][1] == 3
print('ALL ASSERTIONS PASSED')
"
```

Expected:
```
dev: podinfo v6.0.0, 1 replica(s)
staging: podinfo v6.3.0, 2 replica(s)
prod: podinfo v6.7.0, 3 replica(s)
ALL ASSERTIONS PASSED
```

- [ ] **Step 9: Commit**

```bash
git add environments/
git commit -m "feat: add podinfo environment charts (dev/staging/prod)"
```

---

## Task 6: Script de Setup Idempotente

**Files:**
- Create: `scripts/setup.sh`

- [ ] **Step 1: Criar `scripts/setup.sh`**

```bash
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
```

- [ ] **Step 2: Tornar executável**

```bash
chmod +x scripts/setup.sh
```

- [ ] **Step 3: Validar sintaxe bash**

```bash
bash -n scripts/setup.sh && echo "SYNTAX OK"
```

Expected: `SYNTAX OK`

- [ ] **Step 4: Confirmar que o script tem todas as seções obrigatórias**

```bash
python3 -c "
content = open('scripts/setup.sh').read()
checks = [
    ('dependency check', 'command -v'),
    ('kind cluster creation', 'kind create cluster'),
    ('helm upgrade --install', 'helm upgrade --install'),
    ('idempotent namespace', '--dry-run=client'),
    ('root-app apply', 'kubectl apply'),
    ('port-forward instructions', 'port-forward'),
]
for name, pattern in checks:
    assert pattern in content, f'MISSING: {name} ({pattern})'
    print(f'OK: {name}')
print('ALL CHECKS PASSED')
"
```

Expected: 6 linhas `OK:` + `ALL CHECKS PASSED`

- [ ] **Step 5: Commit**

```bash
git add scripts/setup.sh
git commit -m "feat: add idempotent setup script"
```

---

## Task 7: Documentação

**Files:**
- Create: `docs/adding-environments.md`
- Create: `README.md`

- [ ] **Step 1: Criar `docs/adding-environments.md`**

```markdown
# Adicionando Novos Ambientes

O ApplicationSet detecta automaticamente novos ambientes via directory generator.
Para adicionar um novo ambiente (ex: `canary`), basta criar a estrutura de pastas e commitar.

## Passo a Passo

### 1. Criar a estrutura de pastas

```bash
mkdir -p environments/canary/podinfo
```

### 2. Criar `environments/canary/podinfo/Chart.yaml`

```yaml
apiVersion: v2
name: podinfo-canary
description: podinfo deployment for canary environment
type: application
version: 1.0.0
dependencies:
  - name: podinfo
    version: "6.7.3"
    repository: "https://stefanprodan.github.io/podinfo"
```

### 3. Criar `environments/canary/podinfo/values.yaml`

```yaml
podinfo:
  replicaCount: 1
  image:
    tag: "6.7.3"
  resources:
    requests:
      memory: "32Mi"
      cpu: "10m"
    limits:
      memory: "64Mi"
      cpu: "100m"
```

### 4. Commitar e fazer push

```bash
git add environments/canary/
git commit -m "feat: add canary environment"
git push
```

### 5. Observar o ArgoCD criar a nova Application automaticamente

```bash
# Aguardar ~30 segundos para o ApplicationSet detectar a mudança
kubectl get applications -n argocd --watch
```

Você verá uma nova Application `podinfo-canary` aparecer no namespace `argocd`
e começar a sincronizar o deployment no namespace `podinfo-canary`.

## Como Funciona

O `ApplicationSet` em `apps/children/appset-podinfo.yaml` usa um **git directory generator**
que escaneia periodicamente o repositório em busca de pastas que correspondam ao padrão
`environments/*/podinfo`. Para cada pasta encontrada, cria automaticamente uma `Application`
ArgoCD com o namespace `podinfo-<ambiente>`.

Isso significa que **adicionar um ambiente = criar uma pasta**. Nenhuma modificação manual
no ApplicationSet é necessária.
```

- [ ] **Step 2: Criar `README.md`**

```markdown
# GitOps com ArgoCD

Demonstração de GitOps profissional com ArgoCD em cluster Kind local.
Usa App of Apps + ApplicationSet com directory generator para gerenciar
múltiplos ambientes (dev/staging/prod) automaticamente a partir do Git.

## Arquitetura

```
Git Repository (fonte da verdade)
        │
        ▼
   ArgoCD (namespace: argocd)
        │
        ▼
   Root App (App of Apps)
   apps/root-app.yaml
        │
        ▼
   ApplicationSet (directory generator)
   apps/children/appset-podinfo.yaml
   escaneia: environments/*/podinfo/
        │
        ├──▶ podinfo-dev      (v6.0.0, 1 replica)  → namespace: podinfo-dev
        ├──▶ podinfo-staging  (v6.3.0, 2 replicas) → namespace: podinfo-staging
        └──▶ podinfo-prod     (v6.7.0, 3 replicas) → namespace: podinfo-prod
```

## Pré-requisitos

- [kind](https://kind.sigs.k8s.io/) >= 0.20
- [kubectl](https://kubernetes.io/docs/tasks/tools/) >= 1.28
- [helm](https://helm.sh/) >= 3.12

## Uso

```bash
# Clonar o repositório
git clone https://github.com/fabioaragao/gitops-argocd
cd gitops-argocd

# Executar o setup (idempotente)
./scripts/setup.sh
```

O script:
1. Cria o cluster Kind `portfolio`
2. Instala ArgoCD via Helm
3. Aplica o Root App — ArgoCD assume o controle de tudo a partir daqui

## Acessando as UIs

```bash
# ArgoCD
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Acesse: http://localhost:8080
# Usuário: admin  |  Senha: exibida no final do setup.sh

# podinfo dev
kubectl port-forward svc/podinfo -n podinfo-dev 9898:9898
# Acesse: http://localhost:9898

# podinfo staging
kubectl port-forward svc/podinfo -n podinfo-staging 9899:9898
# Acesse: http://localhost:9899

# podinfo prod
kubectl port-forward svc/podinfo -n podinfo-prod 9900:9898
# Acesse: http://localhost:9900
```

## Demonstração GitOps

### Promover versão no ambiente prod

```bash
# 1. Editar a tag da imagem em prod
# environments/prod/podinfo/values.yaml
# Mudar: tag: "6.7.0"  →  tag: "6.7.3"
# E em Chart.yaml: version: "6.7.0"  →  version: "6.7.3"

# 2. Commitar e fazer push
git add environments/prod/podinfo/
git commit -m "chore: promote podinfo v6.7.3 to prod"
git push

# 3. Observar o ArgoCD sincronizar automaticamente (~30s)
kubectl get applications -n argocd --watch
```

Na UI do ArgoCD, a Application `podinfo-prod` passará de `Synced` → `OutOfSync` → `Synced`.

### Adicionar novo ambiente

Ver: [docs/adding-environments.md](docs/adding-environments.md)

## Estrutura do Repositório

```
.
├── argocd/
│   └── install-values.yaml    # Helm values do ArgoCD
├── apps/
│   ├── root-app.yaml          # App of Apps (único apply manual)
│   └── children/
│       └── appset-podinfo.yaml # ApplicationSet com directory generator
├── environments/
│   ├── dev/podinfo/           # Chart.yaml + values.yaml (v6.0.0, 1 replica)
│   ├── staging/podinfo/       # Chart.yaml + values.yaml (v6.3.0, 2 replicas)
│   └── prod/podinfo/          # Chart.yaml + values.yaml (v6.7.0, 3 replicas)
├── scripts/
│   └── setup.sh               # Setup idempotente
└── docs/
    └── adding-environments.md # Como adicionar novos ambientes
```

## Limpeza

```bash
# Remover o cluster (preserva o código local)
kind delete cluster --name portfolio
```
```

- [ ] **Step 3: Validar arquivos criados**

```bash
ls -la docs/adding-environments.md README.md
wc -l docs/adding-environments.md README.md
```

Expected: ambos os arquivos existem com conteúdo (> 20 linhas cada).

- [ ] **Step 4: Commit**

```bash
git add docs/adding-environments.md README.md
git commit -m "docs: add README and adding-environments guide"
```

---

## Task 8: GitHub Push + Validação + Cleanup

**Pré-condição:** Todos os arquivos commitados localmente. Setup.sh funcional.

- [ ] **Step 1: Criar repositório público no GitHub**

Usar GitHub MCP ou CLI:

```bash
gh repo create gitops-argocd \
  --public \
  --description "GitOps com ArgoCD: App of Apps + ApplicationSet multi-environment (dev/staging/prod) em Kind" \
  --source=. \
  --remote=origin \
  --push
```

Expected: repositório criado em `https://github.com/fabioaragao/gitops-argocd` com todos os commits.

- [ ] **Step 2: Adicionar topics ao repositório**

```bash
gh repo edit fabioaragao/gitops-argocd \
  --add-topic argocd \
  --add-topic gitops \
  --add-topic kubernetes \
  --add-topic kind \
  --add-topic helm \
  --add-topic app-of-apps \
  --add-topic applicationset \
  --add-topic portfolio \
  --add-topic devops
```

- [ ] **Step 3: Verificar que o push foi para a branch main**

```bash
git log --oneline -8
git branch -a
```

Expected: todos os commits visíveis, branch `main` rastreando `origin/main`.

- [ ] **Step 4: Executar setup.sh**

```bash
./scripts/setup.sh
```

Expected: script completa sem erros, exibe instruções de port-forward com senha do ArgoCD.

- [ ] **Step 5: Verificar pods em Running nos 4 namespaces**

```bash
kubectl get pods -n argocd
kubectl get pods -n podinfo-dev
kubectl get pods -n podinfo-staging
kubectl get pods -n podinfo-prod
```

Expected: todos os pods em estado `Running`. ArgoCD ~6 pods. Cada namespace podinfo tem os pods correspondentes ao replicaCount (1/2/3).

- [ ] **Step 6: Verificar Applications via kubectl**

```bash
kubectl get applications -n argocd
```

Expected:
```
NAME              SYNC STATUS   HEALTH STATUS
root-app          Synced        Healthy
podinfo-dev       Synced        Healthy
podinfo-staging   Synced        Healthy
podinfo-prod      Synced        Healthy
```

- [ ] **Step 7: Acessar ArgoCD UI e confirmar 4 apps Synced/Healthy**

```bash
# Em background:
kubectl port-forward svc/argocd-server -n argocd 8080:443 &
# Abrir http://localhost:8080
# Login: admin / (senha exibida no setup.sh)
```

Expected: UI mostra root-app + 3 apps podinfo todas em `Synced` e `Healthy`.

- [ ] **Step 8: Demonstrar ciclo GitOps (promover versão em prod)**

```bash
# Editar environments/prod/podinfo/values.yaml
# Linha: tag: "6.7.0"  →  tag: "6.7.3"
# Editar environments/prod/podinfo/Chart.yaml  
# Linha: version: "6.7.0"  →  version: "6.7.3"

git add environments/prod/podinfo/
git commit -m "chore: promote podinfo v6.7.3 to prod"
git push

# Aguardar ~30s e verificar
kubectl get applications -n argocd --watch
```

Expected: `podinfo-prod` vai para `OutOfSync` e volta para `Synced` automaticamente.

- [ ] **Step 9: Validar PrometheusRule equivalente — verificar ApplicationSet criado**

```bash
kubectl get applicationsets -n argocd
```

Expected:
```
NAME      AGE
podinfo   Xm
```

- [ ] **Step 10: Matar port-forward e fazer cleanup**

```bash
# Matar port-forward em background
kill $(lsof -t -i:8080) 2>/dev/null || true

# Deletar cluster Kind (preserva código local)
kind delete cluster --name portfolio
```

Expected: `Deleting cluster "portfolio" ...` — cluster removido, código permanece.

- [ ] **Step 11: Confirmar que o código local está intacto**

```bash
ls /home/fabio/DevOps/Projetos/Portifolio/projeto-02-gitops-argocd/
git log --oneline
```

Expected: todos os arquivos presentes, histórico de commits intacto.

---

## Self-Review — Cobertura de Specs

| Requisito (spec) | Task que implementa |
|------------------|-------------------|
| ArgoCD via Helm no namespace argocd | Task 2 (values) + Task 6 (setup.sh) |
| ArgoCD acessível em localhost:8080 | Task 6 (port-forward instructions) + Task 8 (validação) |
| setup.sh idempotente | Task 6 |
| setup.sh verifica dependências | Task 6 |
| Root App aponta para apps/children/ | Task 3 |
| Root App automated + selfHeal | Task 3 |
| Root App único apply manual | Task 3 + Task 6 |
| ApplicationSet directory generator environments/*/podinfo | Task 4 |
| Application por ambiente encontrado | Task 4 + Task 5 |
| Namespace podinfo-<ambiente> com CreateNamespace | Task 4 |
| Sync automated + selfHeal por Application | Task 4 |
| Documentação adding-environments.md | Task 7 |
| GitHub push + topics | Task 8 |
| Cleanup infra local | Task 8 |
