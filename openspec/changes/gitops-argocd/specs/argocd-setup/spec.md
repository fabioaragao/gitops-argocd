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

### Requirement: values-configuration

O arquivo `argocd/install-values.yaml` SHALL desabilitar TLS e configurar resources reduzidos para Kind.

#### Scenario: TLS desabilitado

WHEN ArgoCD é instalado com install-values.yaml
THEN o server SHALL aceitar conexões HTTP sem redirect para HTTPS
