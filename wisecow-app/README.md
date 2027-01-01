# Wisecow

Bash web app (`fortune` + `cowsay` + `netcat-openbsd`) running on port `4499`, packaged with Docker and Helm for Argo CD deployment.

## Run locally

```bash
sudo apt update && sudo apt install -y fortune-mod cowsay netcat-openbsd curl
chmod +x wisecow.sh
./wisecow.sh
```

## Docker

```bash
docker build -t wisecow:local .
docker run --rm -d --name wisecow -p 4499:4499 wisecow:local
curl -i http://localhost:4499
docker stop wisecow
```

## Helm

```bash
helm lint ./helm/wisecow
helm template wisecow ./helm/wisecow
helm upgrade --install wisecow ./helm/wisecow -n wisecow --create-namespace
kubectl -n wisecow port-forward svc/wisecow 8080:80
```

Probes use TCP since the app doesn't serve `/health`.

## CI/CD

Push to `main` builds and pushes `<DOCKERHUB_USERNAME>/wisecow:<short-sha>`, then updates the image tag in the GitOps repo.

Required GitHub Actions settings:
- Secrets: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, `GITOPS_TOKEN` (fine-grained PAT, Contents read/write on the GitOps repo)
- Variable: `GITOPS_REPOSITORY` (`OWNER/REPO`)

## TLS

Ingress and TLS are disabled by default. Once `ingress-nginx`, `cert-manager`, a `ClusterIssuer`, and DNS are ready, enable `ingress` and `ingress.tls` in the GitOps `values.yaml`.

## Scripts

```bash
./scripts/system_health.sh
./scripts/app_health_check.sh http://localhost:4499
```

`system_health.sh` reads optional `CPU_THRESHOLD`, `MEM_THRESHOLD`, `DISK_THRESHOLD`, and `PROCESS_THRESHOLD` env vars.
