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
