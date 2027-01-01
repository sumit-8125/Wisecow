# Wisecow GitOps repository

This repository stores the desired deployment values and Argo CD Application definition for Wisecow.

## Before applying

1. Replace `YOUR_GITHUB_OWNER` in `apps/wisecow/application.yaml`.
2. Replace `YOUR_DOCKERHUB_USERNAME` in `apps/wisecow/values.yaml`.
3. Confirm the application repository contains the Helm chart at `helm/wisecow`.
4. Install Argo CD into the cluster.

## Register the application

```bash
kubectl apply -f apps/wisecow/application.yaml
```

Argo CD will use the Helm chart from the application repository and values from this repository. Automated sync, prune and self-heal are enabled.

## TLS activation

After installing ingress-nginx and cert-manager, update `apps/wisecow/values.yaml`:

```yaml
ingress:
  enabled: true
  host: your-real-domain.example
  tls:
    enabled: true
    secretName: wisecow-tls
    clusterIssuer: letsencrypt-prod
```

Make sure the ClusterIssuer exists and DNS points to the ingress controller before enabling public Let's Encrypt issuance.
