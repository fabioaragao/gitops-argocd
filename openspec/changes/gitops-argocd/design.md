# Design: GitOps com ArgoCD

## Arquitetura

```
Git Repository
└── apps/
│   ├── root-app.yaml          ← aplicado manualmente (bootstrap)
│   └── children/
│       └── appset-podinfo.yaml ← gerenciado pelo Root App
└── environments/
    ├── dev/podinfo/
    ├── staging/podinfo/
    └── prod/podinfo/
```

## Fluxo GitOps

1. Operador aplica `root-app.yaml` manualmente no cluster
2. ArgoCD detecta o Root App e sincroniza `apps/children/`
3. O ApplicationSet em `apps/children/` usa directory generator para escanear `environments/*/podinfo/`
4. Para cada ambiente encontrado, o ApplicationSet cria uma Application automaticamente
5. Cada Application sincroniza o Helm chart do respectivo ambiente

## Componentes

### ArgoCD
- Instalado via Helm no namespace `argocd`
- TLS desabilitado para acesso local via port-forward
- Resources reduzidos para cluster Kind local

### Root App (App of Apps)
- Aponta para `apps/children/` no repositório Git
- Sync policy: automated com selfHeal e prune
- Garante que qualquer mudança em `apps/children/` seja refletida no cluster

### ApplicationSet
- Generator: git directory apontando para `environments/*/podinfo/`
- Cria uma Application por ambiente automaticamente
- Namespace: `podinfo-<ambiente>` com CreateNamespace=true

### Ambientes
| Ambiente | Versão podinfo | Réplicas |
|----------|---------------|----------|
| dev      | v6.0.0        | 1        |
| staging  | v6.3.0        | 2        |
| prod     | v6.7.0        | 3        |

## Decisões de Design

- **Kind local**: facilita reprodução em qualquer máquina sem custo cloud
- **Helm para ArgoCD**: permite customização via values, upgrade facilitado
- **App of Apps**: padrão recomendado pela comunidade ArgoCD para bootstrapping
- **ApplicationSet directory generator**: adicionar novo ambiente = criar nova pasta no Git
