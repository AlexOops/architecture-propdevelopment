#!/usr/bin/env bash
set -euo pipefail

# VIEWERS -> built-in ClusterRole "view" scoped by namespace RoleBinding
kubectl create rolebinding sales-viewers-binding \
  --clusterrole=view \
  --group=sales-viewers \
  --namespace=sales \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding tenant-viewers-binding \
  --clusterrole=view \
  --group=tenant-viewers \
  --namespace=tenant \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding finance-viewers-binding \
  --clusterrole=view \
  --group=finance-viewers \
  --namespace=finance \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding data-viewers-binding \
  --clusterrole=view \
  --group=data-viewers \
  --namespace=data \
  --dry-run=client -o yaml | kubectl apply -f -

# OPERATORS -> namespace-operator
kubectl create rolebinding sales-operators-binding \
  --role=namespace-operator \
  --group=sales-operators \
  --namespace=sales \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding tenant-operators-binding \
  --role=namespace-operator \
  --group=tenant-operators \
  --namespace=tenant \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding finance-operators-binding \
  --role=namespace-operator \
  --group=finance-operators \
  --namespace=finance \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding data-operators-binding \
  --role=namespace-operator \
  --group=data-operators \
  --namespace=data \
  --dry-run=client -o yaml | kubectl apply -f -

# SECRET READERS -> only selected namespaces
kubectl create rolebinding tenant-secret-readers-binding \
  --clusterrole=secret-reader \
  --group=security-auditors \
  --namespace=tenant \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding finance-secret-readers-binding \
  --clusterrole=secret-reader \
  --group=security-auditors \
  --namespace=finance \
  --dry-run=client -o yaml | kubectl apply -f -

# PLATFORM ADMINS -> full cluster access
kubectl create clusterrolebinding platform-admins-binding \
  --clusterrole=cluster-admin \
  --group=platform-admins \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Role bindings created."