#!/usr/bin/env bash
# MIT License
#
# Copyright (c) 2026 Daniel Inama
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#
#
# SPDX-License-Identifier: MIT
#
# kube-cred: kubectl runs this through the exec block of a kubeconfig and gets a client certificate.
# Needs bash, kubectl, jq, openssl, and the 1Password CLI.
#
# Setup, once per cluster, starting from a kubeconfig that already works:
#   1. Store the credential in 1Password:
#      kubectl config view --raw -o jsonpath='{.users[0].user.client-certificate-data}' \
#        | base64 --decode > /tmp/c.crt
#      kubectl config view --raw -o jsonpath='{.users[0].user.client-key-data}' \
#        | base64 --decode > /tmp/c.key
#      op item create --category "secure note" --title kube-example --vault Private \
#        "certificate[text]=$(cat /tmp/c.crt)" "key[text]=$(cat /tmp/c.key)"
#      rm -f /tmp/c.crt /tmp/c.key
#   2. Install this script:
#      install -m 755 credential.sh ~/bin/kube-cred.sh
#   3. Replace the two certificate fields in the kubeconfig user block with:
#      user:
#        exec:
#          apiVersion: client.authentication.k8s.io/v1
#          interactiveMode: IfAvailable
#          command: /home/you/bin/kube-cred.sh
#          env:
#          - name: KUBE_CRED_ITEM
#            value: op://Private/kube-example
#   4. Test it: kubectl auth whoami
#
#
# Environment:
#   KUBE_CRED_ITEM        required, op://vault/item
#   KUBE_CRED_CERT_FIELD  item field holding the certificate, default certificate
#   KUBE_CRED_KEY_FIELD   item field holding the key, default key
#   KUBE_CRED_TTL         seconds before kubectl runs the plugin again, default 28800
#
#
set -euo pipefail

# --- Helper functions
die() {
  echo "kube-cred: $*" >&2
  exit 1
}

require() {
  command -v "$1" >/dev/null || die "$1 is required"
}

# --- Environment settings
# The kubeconfig passes the item reference in the exec block, for example:
#   env:
#   - name: KUBE_CRED_ITEM
#     value: op://Homelab/kube-sorbet
g_item=${KUBE_CRED_ITEM:?KUBE_CRED_ITEM must be an op:// item reference}
# Seconds before kubectl runs the plugin again.
g_ttl=${KUBE_CRED_TTL:-28800}
# Fetch a little before expiry
g_skew=60
# certificate: PEM certificate, base64 -d of client-certificate-data
g_cert_field=${KUBE_CRED_CERT_FIELD:-certificate}
# key: PEM private key, base64 -d of client-key-data
g_key_field=${KUBE_CRED_KEY_FIELD:-key}

# op item get takes the vault and the item as separate arguments, so split op://vault/item.
split_ref() {
  local ref=${g_item#op://}
  [[ $ref != "$g_item" && $ref == ?*/?* ]] || die "KUBE_CRED_ITEM must look like op://vault/item"
  g_vault=${ref%%/*}
  g_name=${ref#*/}
}

# kubectl sets KUBERNETES_EXEC_INFO
read_request() {
  local info=${KUBERNETES_EXEC_INFO:-}

  if [[ -z $info ]]; then
    [[ -t 0 ]] && die "no KUBERNETES_EXEC_INFO and stdin is a terminal"
    info=$(cat)
  fi
  [[ -n $info ]] || die "no ExecCredential on stdin"

  # kubectl rejects an answer whose apiVersion differs from the request, so copy what it sent.
  jq -r '.apiVersion' <<<"$info"
}

# jq formats the timestamp, so no platform flag for GNU date or BSD date is needed.
to_rfc3339() {
  jq -rn --argjson epoch "$1" '$epoch | todate'
}

emit_credential() {
  local api=$1 crt=$2 key=$3 exp=$4
  jq -n --arg api "$api" --arg crt "$crt" --arg key "$key" --arg exp "$exp" '{
    apiVersion: $api,
    kind: "ExecCredential",
    status: {
      clientCertificateData: $crt,
      clientKeyData: $key,
      expirationTimestamp: $exp
    }
  }'
}

read_item() {
  op item get "$g_name" --vault "$g_vault" --format json ||
    die "op item get $g_vault/$g_name failed"
}

item_field() {
  local json=$1 label=$2
  jq -er --arg f "$label" '[.fields[]? | select(.label == $f or .id == $f) | .value // empty][0]' \
    <<<"$json" || die "the item has no text field $label"
}

# Both commands print the same SubjectPublicKeyInfo PEM for one key, compare the text.
check_pair() {
  local crt_pub key_pub
  crt_pub=$(printf '%s\n' "$1" | openssl x509 -noout -pubkey 2>/dev/null) ||
    die "$g_cert_field does not hold a PEM certificate"
  key_pub=$(printf '%s\n' "$2" | openssl pkey -pubout 2>/dev/null) ||
    die "$g_key_field does not hold a PEM private key"
  [[ $crt_pub == "$key_pub" ]] || die "the certificate and the key in $g_item do not match"
}

certificate_lasts() {
  printf '%s\n' "$1" | openssl x509 -noout -checkend "$2" >/dev/null 2>&1
}

fetch_credential() {
  local api=$1 json crt key lifetime expires

  json=$(read_item)
  crt=$(item_field "$json" "$g_cert_field")
  key=$(item_field "$json" "$g_key_field")
  check_pair "$crt" "$key"

  certificate_lasts "$crt" "$g_skew" ||
    die "the certificate expires within ${g_skew}s, rotate it in 1Password"

  lifetime=$g_skew
  if certificate_lasts "$crt" $((g_ttl + g_skew)); then
    lifetime=$g_ttl
  fi

  expires=$(($(date -u +%s) + lifetime))
  emit_credential "$api" "$crt" "$key" "$(to_rfc3339 "$expires")"
}

main() {
  require jq
  require openssl
  require op

  split_ref
  local api
  api=$(read_request)
  fetch_credential "$api"
}

main "$@"
