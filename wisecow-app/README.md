# Wisecow DevOps Assessment – Helm + Argo CD

This is the application repository. It contains the Wisecow Bash application, Dockerfile, Helm chart, CI workflow and two Bash assessment scripts.

## Application
- Source: `wisecow.sh`
- Runtime: Bash
- Dependencies: `fortune`, `cowsay`, `netcat-openbsd`
- Port: `4499`
- The original app does not expose an HTTP `/health` endpoint; Kubernetes probes use TCP.

## Local run (Ubuntu/WSL)

```bash
sudo apt update
sudo apt install -y fortune-mod cowsay netcat-openbsd curl
chmod +x wisecow.sh
./wisecow.sh
```

Open `http://localhost:4499`.

## Docker

```bash
docker build -t wisecow:local .
docker run --rm -d --name wisecow -p 4499:4499 wisecow:local
curl -i http://localhost:4499
docker stop wisecow
```

## Helm validation and local deployment

```bash
helm lint ./helm/wisecow
helm template wisecow ./helm/wisecow
```

Set your image repository in Helm values, then:

```bash
helm upgrade --install wisecow ./helm/wisecow \
  --namespace wisecow --create-namespace
kubectl -n wisecow get pods,svc
kubectl -n wisecow port-forward svc/wisecow 8080:80
```

Open `http://localhost:8080`.

## GitHub Actions CI

Create repository secrets:
- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`
- `GITOPS_TOKEN` – a fine-grained PAT with Contents read/write access to the GitOps repository.

Create repository variable:
- `GITOPS_REPOSITORY` – `OWNER/REPOSITORY` for the GitOps repository.

The workflow builds and pushes a commit-SHA-tagged Docker image, then updates the image tag in the GitOps repository. The GitOps commit is the deployment trigger.

## Argo CD

The separate `wisecow-gitops` repository contains an Argo CD `Application` manifest. Apply it after Argo CD is installed and the GitOps repository URL is configured:

```bash
kubectl apply -f apps/wisecow/application.yaml
```

Argo CD monitors the GitOps repository and syncs the Helm chart when the values file changes.

## TLS

The Helm chart can create an Ingress and reference a cert-manager ClusterIssuer. TLS requires:
- ingress-nginx (or another matching Ingress Controller)
- cert-manager and a configured ClusterIssuer
- a real DNS hostname pointing to the ingress controller
- updated host and issuer values in GitOps `values.yaml`

TLS is disabled by default. Enable it in GitOps values only after the prerequisites are ready. Let's Encrypt HTTP-01 needs public reachability; local Minikube testing can use a locally trusted certificate or a suitable tunnel/domain.

## Scripts

```bash
sudo apt install -y procps coreutils curl
./scripts/system_health.sh
./scripts/app_health_check.sh http://localhost:4499
```

System script supports `CPU_THRESHOLD`, `MEM_THRESHOLD`, `DISK_THRESHOLD`, and `PROCESS_THRESHOLD` environment overrides.

## GitOps security

Do not commit Docker Hub tokens, GitHub PATs, kubeconfigs, TLS private keys or credentials. Keep Argo CD credentials in Kubernetes Secrets or supported secret-management tooling.
