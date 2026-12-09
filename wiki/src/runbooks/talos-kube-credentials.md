# Talos and Kubernetes credentials from 1Password

## Layout

`modules/talos/default.nix` declares each cluster once: the 1Password item holding its
talosconfig, the kube name, the API server and the cluster CA (`modules/talos/*-ca.crt`).

- talosconfig: only in 1Password, field `text` of `op://JHC/<cluster>`. `talos_context`
  picks the cluster, the `talosctl` fish function streams the config through a FIFO per call.
- Admin client cert and key: `op://JHC/kube-<cluster>`, fields `certificate` and `key`.
- `~/.kube/config`: written on every rebuild as a regular file without secrets. Each user
  runs `kube-cred` through an exec block, which reads the cert from 1Password. The
  `current-context` survives rebuilds, manual edits do not.

## Rotate the admin cert

The cert from `talosctl kubeconfig` is valid for a year. `kube-cred` refuses an expired one
and says so. Mint a new one and store it:

```fish
talos_kube_rotate talos-dev-hla1
```

The script stores PEM through a piped JSON template, which keeps line breaks in concealed
fields (pasting into the UI does not, see [multi-line secrets](./1password-multiline-secrets.md)).
Other machines pick up the new cert on the next `kubectl` call. The old cert stays valid until
it expires: Kubernetes cannot revoke client certs.

## Add a cluster

1. Store the talosconfig in 1Password as an "API Credential" item in `JHC`, field `text`.
2. Add the cluster's CA as `modules/talos/<cluster>-ca.crt` (public, from any kubeconfig's
   `certificate-authority-data`, base64-decoded) and an entry in `clusters`.
3. Rebuild, then `talos_kube_rotate <cluster>` to mint the first cert.

## Verify

```fish
kubectl config use-context admin@talos-dev
kubectl auth whoami
```
