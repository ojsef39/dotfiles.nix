# Talos and Kubernetes credentials

## Layout

`modules/talos/default.nix` declares each cluster once: the 1Password item holding its
talosconfig, the kube name, the API server and the cluster CA (`modules/talos/*-ca.crt`).

- talosconfig: only in 1Password, field `text` of `op://JHC/<cluster>`. `talos_context`
  picks the cluster, the `talosctl` fish function streams the config through a FIFO per call.
- `~/.kube/config`: written on every rebuild as a regular file without secrets. All contexts
  use the user `oidc@hla1`, which runs kubelogin (`kubectl-oidc_login get-token`) against the
  authentik client `kubernetes-hla1`. The `current-context` survives rebuilds, manual edits do not.
- Tokens: `~/.kube/cache/oidc-login`. The id_token is refreshed with the refresh token, the
  browser only opens when that one has expired too.
- Access: membership in the authentik group `kubernetes-admins` (cluster-admin, bound in fleet
  `infra/kube-system/oidc-rbac`). Usernames and groups carry the `oidc:` prefix.

## Force a new login

```fish
kubectl oidc-login clean
```

## Break-glass (authentik or OIDC down)

The Talos API does not depend on Kubernetes auth. Mint a one-off admin kubeconfig, use it,
delete it: the cert is a one-year `system:masters` cert that cannot be revoked.

```fish
talos_context
set -l kc (mktemp)
talosctl kubeconfig $kc --nodes <control-plane hostname> --force
kubectl --kubeconfig $kc get nodes
rm $kc
```

## Add a cluster

1. Store the talosconfig in 1Password as an "API Credential" item in `JHC`, field `text`.
2. Add the cluster's CA as `modules/talos/<cluster>-ca.crt` (public, from any kubeconfig's
   `certificate-authority-data`, base64-decoded) and an entry in `clusters`.
3. In fleet, give the cluster the `KubeAuthenticationConfig` patch and the `oidc-rbac` Kustomization.

## Verify

```fish
kubectl config use-context admin@talos-dev
kubectl auth whoami
```

`whoami` shows `oidc:<username>` with the group `oidc:kubernetes-admins`.
