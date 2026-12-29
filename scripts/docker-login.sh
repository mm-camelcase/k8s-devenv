#!/bin/bash
set -euo pipefail

# Optional. The images this environment uses are public.
# A Docker Hub login only helps to avoid pull rate limits.
if [[ -z "${DOCKER_USERNAME:-}" || -z "${DOCKER_PASSWORD:-}" ]]; then
	echo "DOCKER_USERNAME and DOCKER_PASSWORD are not set. Skipping Docker Hub login."
	exit 0
fi

if ! printf '%s' "$DOCKER_PASSWORD" | docker login --username "$DOCKER_USERNAME" --password-stdin; then
	echo "Docker Hub login failed."
	exit 1
fi
