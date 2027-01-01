# Wisecow

Bash web app (`fortune` + `cowsay` + `netcat-openbsd`) on port `4499`, packaged with Docker, Helm, GitHub Actions (GHCR), and Argo CD.

## Run locally

```bash
sudo apt update && sudo apt install -y fortune-mod fortunes-min cowsay netcat-openbsd curl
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
kubectl -n wisecow port-forward svc/wisecow-wisecow 8080:80
```

Probes use TCP since the app doesn't expose `/health`.

## CI/CD

Push to `main` runs `.github/workflows/ci.yaml`:
1. Builds and pushes `ghcr.io/sumit-8125/wisecow:<short-sha>` using `GITHUB_TOKEN`.
2. Updates `gitops/values.yaml` with the new tag and commits with `[skip ci]`.

No extra secrets or variables are needed. Enable **Read and write permissions** under repo **Settings -> Actions -> General -> Workflow permissions**, and set the GHCR `wisecow` package visibility to **Public** after the first run.

## Argo CD

```bash
kubectl apply -f gitops/application.yaml
```

Auto-sync, prune, and self-heal are enabled.

## TLS

Ingress (`ingress-nginx`) and TLS (`cert-manager` + `letsencrypt-prod`) are enabled in `gitops/values.yaml` and served at `https://wisecow.cloudwithsumit.online`.

## Scripts

```bash
chmod +x scripts/*.sh
./scripts/system_health.sh
./scripts/app_health_check.sh https://wisecow.cloudwithsumit.online
```
