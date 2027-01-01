# Start here

This ZIP contains two folders representing two separate GitHub repositories:

1. `wisecow-app/` – application source, Dockerfile, Helm chart, CI workflow and scripts.
2. `wisecow-gitops/` – Argo CD Application manifest and Helm deployment values.

## Important placeholders to replace

Search for:
- `YOUR_DOCKERHUB_USERNAME`
- `YOUR_GITHUB_OWNER`
- `wisecow.example.com`
- `REPLACE_WITH_YOUR_EMAIL` (only if you create your own ClusterIssuer)

## GitHub Actions configuration

In the application repository, create:
- Secret `DOCKERHUB_USERNAME`
- Secret `DOCKERHUB_TOKEN`
- Secret `GITOPS_TOKEN` (fine-grained PAT with Contents read/write on GitOps repo)
- Variable `GITOPS_REPOSITORY` (format: `OWNER/wisecow-gitops`)

The workflow pushes a commit-SHA image and updates `wisecow-gitops/apps/wisecow/values.yaml`. Argo CD sees that Git commit and syncs the Helm release.

## Argo CD setup

Install Argo CD in the target cluster using the official installation instructions. Then update the repo URLs in `wisecow-gitops/apps/wisecow/application.yaml` and apply that manifest.

## Validation

In the app repository:

```bash
helm lint helm/wisecow
helm template wisecow helm/wisecow
docker build -t wisecow:local .
```

After cluster setup:

```bash
kubectl get pods -n argocd
kubectl get applications -n argocd
kubectl get pods,svc -n wisecow
```

The ZIP is a starter implementation, not a deployed environment. Replace placeholders and test against your own cluster, registry and DNS.
