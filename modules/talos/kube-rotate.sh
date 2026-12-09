set -euo pipefail

cluster=${1:-}
if [[ ! " $TALOS_CLUSTERS " == *" $cluster "* ]]; then
  echo "usage: talos_kube_rotate <cluster>, one of: $TALOS_CLUSTERS" >&2
  exit 1
fi

talosconfig() {
  op read "op://$TALOS_VAULT/$cluster/text"
}

node=$(talosctl --talosconfig <(talosconfig) config info -o json | jq -r '.endpoints[0] // empty')
if [[ -z $node ]]; then
  echo "no endpoints in the talosconfig of $cluster" >&2
  exit 1
fi

kubeconfig=$(talosctl --talosconfig <(talosconfig) kubeconfig - --nodes "$node")
crt=$(printf '%s\n' "$kubeconfig" | yq '.users[0].user.client-certificate-data' | base64 -d)
key=$(printf '%s\n' "$kubeconfig" | yq '.users[0].user.client-key-data' | base64 -d)

item=kube-$cluster
template=$(jq -n --arg title "$item" --arg crt "$crt" --arg key "$key" '{
  title: $title,
  category: "SECURE_NOTE",
  fields: [
    {id: "certificate", label: "certificate", type: "CONCEALED", value: $crt},
    {id: "key", label: "key", type: "CONCEALED", value: $key}
  ]
}')

if op item get "$item" --vault "$TALOS_VAULT" >/dev/null 2>&1; then
  printf '%s\n' "$template" | op item edit "$item" --vault "$TALOS_VAULT" >/dev/null
else
  printf '%s\n' "$template" | op item create --vault "$TALOS_VAULT" >/dev/null
fi

echo "Stored a new admin certificate in op://$TALOS_VAULT/$item"
