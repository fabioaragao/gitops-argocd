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
