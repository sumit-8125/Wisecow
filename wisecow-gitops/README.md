# wisecow-gitops

Argo CD `Application` manifest and Helm values for Wisecow.

## Deploy

```bash
kubectl apply -f apps/wisecow/application.yaml
```

Auto-sync, prune, and self-heal are enabled. The Helm chart is sourced from the app repo at `helm/wisecow`.

## Enabling TLS

After installing `ingress-nginx`, `cert-manager`, and configuring a `ClusterIssuer` and DNS record, update `apps/wisecow/values.yaml`:

```yaml
ingress:
  enabled: true
  host: wisecow.example.com
  tls:
    enabled: true
    secretName: wisecow-tls
    clusterIssuer: letsencrypt-prod
```
