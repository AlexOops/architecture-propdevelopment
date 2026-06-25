#!/usr/bin/env bash
set -euo pipefail

PROFILE="${PROFILE:-minikube}"
USERS_DIR="${USERS_DIR:-./users}"
MINIKUBE_DIR="${HOME}/.minikube"
CA_CRT="${MINIKUBE_DIR}/ca.crt"
CA_KEY="${MINIKUBE_DIR}/ca.key"

mkdir -p "${USERS_DIR}"

CLUSTER_NAME="$(kubectl config current-context)"
SERVER="$(kubectl config view --raw -o jsonpath='{.clusters[?(@.name=="'"${CLUSTER_NAME}"'")].cluster.server}')"

create_user() {
  local username="$1"
  local group="$2"

  echo "==> Creating user: ${username} (group: ${group})"

  openssl genrsa -out "${USERS_DIR}/${username}.key" 2048

  openssl req -new \
    -key "${USERS_DIR}/${username}.key" \
    -out "${USERS_DIR}/${username}.csr" \
    -subj "/CN=${username}/O=${group}"

  openssl x509 -req \
    -in "${USERS_DIR}/${username}.csr" \
    -CA "${CA_CRT}" \
    -CAkey "${CA_KEY}" \
    -CAcreateserial \
    -out "${USERS_DIR}/${username}.crt" \
    -days 365

  kubectl config set-cluster "${PROFILE}" \
    --server="${SERVER}" \
    --certificate-authority="${CA_CRT}" \
    --embed-certs=true \
    --kubeconfig="${USERS_DIR}/${username}.kubeconfig"

  kubectl config set-credentials "${username}" \
    --client-certificate="${USERS_DIR}/${username}.crt" \
    --client-key="${USERS_DIR}/${username}.key" \
    --embed-certs=true \
    --kubeconfig="${USERS_DIR}/${username}.kubeconfig"

  kubectl config set-context "${username}@${PROFILE}" \
    --cluster="${PROFILE}" \
    --user="${username}" \
    --kubeconfig="${USERS_DIR}/${username}.kubeconfig"

  kubectl config use-context "${username}@${PROFILE}" \
    --kubeconfig="${USERS_DIR}/${username}.kubeconfig"

  echo "Kubeconfig created: ${USERS_DIR}/${username}.kubeconfig"
  echo
}

create_user "alice-viewer" "sales-viewers"
create_user "bob-operator" "tenant-operators"
create_user "carol-secops" "security-auditors"
create_user "dave-admin" "platform-admins"

echo "All users created successfully."