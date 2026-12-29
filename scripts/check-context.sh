#!/bin/bash
set -euo pipefail

MINIKUBE_CTX=${1:-}

# No current context is not an error here. The message below covers it.
current_context="$(kubectl config current-context || true)"

if [[ $current_context != $MINIKUBE_CTX ]]; then
	echo "Your context is set to '$current_context'. Set it manually to '$MINIKUBE_CTX' and try again "
	exit 1
fi
