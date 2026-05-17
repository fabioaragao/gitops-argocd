# GitOps com ArgoCD — Design Document

**Data:** 2026-05-17
**Projeto:** projeto-02-gitops-argocd
**Abordagem escolhida:** App of Apps + ApplicationSet com Directory Generator

---

## Objetivo

Demonstrar GitOps profissional com ArgoCD em um cluster Kind local. Um único repositório Git é a fonte da verdade: qualquer mudança commitada é automaticamente sincronizada pelo ArgoCD. O projeto usa o pattern App of Apps para bootstrapping e ApplicationSet com directory generator para gerenciar múltiplos ambientes (dev/staging/prod) de forma automática e escalável.

---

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
   ApplicationSet
   apps/children/appset-podinfo.yaml
   generator: git directory → environments/*/podinfo/
        │
        ├──▶ Application: podinfo-dev      → namespace: podinfo-dev
        ├──▶ Application: podinfo-staging  → namespace: podinfo-staging
        └──▶ Application: podinfo-prod     → namespace: podinfo-prod
```

**Fluxo GitOps:**
1. `setup.sh` cria cluster Kind `portfolio`, instala ArgoCD via Helm
2. `root-app.yaml` é aplicado manualmente uma única vez (`kubectl apply`)
3. ArgoCD detecta `apps/children/` → cria o `ApplicationSet`
4. `ApplicationSet` escaneia `environments/*/podinfo/` → cria 3 `Application`
5. Cada `Application` deploya `podinfo` no namespace correspondente
6. Qualquer mudança em `environments/*/values.yaml` → ArgoCD sincroniza automaticamente

---

## Estrutura de Repositório

```
projeto-02-gitops-argocd/
├── openspec/
│   └── changes/gitops-argocd/
│       ├── proposal.md
│       ├── design.md
│       ├── tasks.md
│       └── specs/
│           ├── argocd-setup/spec.md
│           ├── app-of-apps/spec.md
│           └── applicationset/spec.md
├── argocd/
│   └── install-values.yaml
├── apps/
│   ├── root-app.yaml
│   └── children/
│       └── appset-podinfo.yaml
├── environments/
│   ├── dev/
│   │   └── podinfo/
│   │       ├── Chart.yaml
│   │       └── values.yaml
│   ├── staging/
│   │   └── podinfo/
│   │       ├── Chart.yaml
│   │       └── values.yaml
│   └── prod/
│       └── podinfo/
│           ├── Chart.yaml
│           └── values.yaml
├── scripts/
│   └── setup.sh
├── docs/
│   ├── superpowers/specs/
│   └── adding-environments.md
└── README.md
```

---

## Componentes

### ArgoCD (`argocd/install-values.yaml`)

- Instalado via `helm upgrade --install` no namespace `argocd`
- Chart: `argo/argo-cd`
- `server.insecure: true` — TLS desabilitado para acesso local sem certificado
- Resources reduzidos para Kind
- Admin password configurada via Helm values
- UI acessível em `localhost:8080` via port-forward

### Root App (`apps/root-app.yaml`)

- Tipo: `Application` ArgoCD
- Source: `apps/children/` no próprio repositório
- Destination: cluster local, namespace `argocd`
- Sync policy: `automated` com `selfHeal: true` e `prune: true`
- Único recurso aplicado manualmente — tudo mais é gerenciado pelo ArgoCD

### ApplicationSet (`apps/children/appset-podinfo.yaml`)

- Generator: `git directory` — escaneia `environments/*/podinfo/`
- Cria uma `Application` por diretório encontrado automaticamente
- Parametriza: nome da app, namespace destino, path do Helm chart
- Template de namespace: `podinfo-{{path.basename}}` (ex: `podinfo-dev`)
- Sync policy: `automated` com `selfHeal: true` e `CreateNamespace: true`

### Podinfo por ambiente

| Ambiente | Namespace      | Versão  | Replicas |
|----------|----------------|---------|----------|
| dev      | podinfo-dev    | v6.0.0  | 1        |
| staging  | podinfo-staging| v6.3.0  | 2        |
| prod     | podinfo-prod   | v6.7.0  | 3        |

Chart source: `ghcr.io/stefanprodan/charts` (podinfo chart oficial)

### `scripts/setup.sh`

- Idempotente — executável múltiplas vezes sem erro
- Verifica dependências: `helm`, `kubectl`, `kind`
- Cria cluster Kind `portfolio` (idempotente: skip se já existir)
- Adiciona repo Helm `argo` + `helm repo update`
- Instala ArgoCD via `helm upgrade --install --wait`
- Aguarda ArgoCD ficar healthy (`kubectl rollout status`)
- Aplica `apps/root-app.yaml` via `kubectl apply`
- Exibe instruções de port-forward ao final

---

## Specs de Requisitos

### argocd-setup

- ArgoCD SHALL ser instalado via Helm no namespace `argocd`
- ArgoCD SHALL estar acessível em `localhost:8080` via port-forward
- `setup.sh` SHALL ser idempotente
- `setup.sh` SHALL verificar dependências e encerrar com erro se ausentes

### app-of-apps

- Root App SHALL apontar para `apps/children/` no repositório
- Root App SHALL ter sync policy `automated` com `selfHeal: true`
- Root App SHALL ser o único recurso aplicado manualmente

### applicationset

- ApplicationSet SHALL usar directory generator apontando para `environments/*/podinfo/`
- ApplicationSet SHALL criar uma Application por ambiente encontrado
- Cada Application SHALL deployar no namespace `podinfo-<ambiente>`
- Cada Application SHALL criar o namespace automaticamente (`CreateNamespace: true`)
- Sync SHALL ser `automated` com `selfHeal: true`

---

## Demonstração GitOps

Para mostrar o ciclo completo GitOps no README:

```bash
# Simular promoção de staging para prod
# Editar environments/prod/podinfo/values.yaml
# Mudar image.tag: v6.7.0 → v6.7.3
git add environments/prod/podinfo/values.yaml
git commit -m "chore: promote podinfo v6.7.3 to prod"
git push

# ArgoCD detecta a mudança e sincroniza automaticamente
# UI mostra Application podinfo-prod em "OutOfSync" → "Synced"
```

---

## Documentação

- `docs/adding-environments.md` — guia: criar pasta em `environments/`, commitar, ver ArgoCD criar app automaticamente
- `README.md` — pré-requisitos, arquitetura, uso do `setup.sh`, acesso UI, demo GitOps

---

## Cleanup

Após push para GitHub:
```bash
kind delete cluster --name portfolio
```
Código e specs preservados localmente.

---

## GitHub

- Repositório: `gitops-argocd`
- Topics: `argocd`, `gitops`, `kubernetes`, `kind`, `helm`, `app-of-apps`, `applicationset`, `portfolio`, `devops`
