## 0. Inicialização

- [x] 0.1 Inicializar repositório git e estrutura de diretórios
- [x] 0.2 Executar `openspec init` e criar change `gitops-argocd`
- [x] 0.3 Criar proposal.md, tasks.md e specs de requisitos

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
