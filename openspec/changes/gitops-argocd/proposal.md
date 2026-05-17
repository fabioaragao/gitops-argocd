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
