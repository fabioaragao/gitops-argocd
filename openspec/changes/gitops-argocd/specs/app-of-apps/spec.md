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
