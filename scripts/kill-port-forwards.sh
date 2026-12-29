#!/bin/bash
set -euo pipefail

# Stops the port forwards that port-forwards.sh started, and no others.

# Process ids started by port-forwards.sh. Keep this line the same in both scripts.
PID_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/k8s-devenv/port-forwards.pids"

if [ ! -f "$PID_FILE" ]; then
	exit 0
fi

PIDS_TO_KILL=()
ROWS=()

# Each line is a process id followed by the kubectl arguments it was started with.
while read -r pid expected || [ -n "$pid" ]; do
	# Skip anything that is not a plain process id above 1.
	[[ $pid =~ ^[0-9]+$ && $pid -gt 1 && -n $expected ]] || continue
	# The process may have ended, and its id may now belong to another program.
	cmdline=$(ps -ww -p "$pid" -o args= || true)
	[[ $cmdline == *"kubectl $expected" ]] || continue
	PIDS_TO_KILL+=("$pid")
	ROWS+=("$expected")
done <"$PID_FILE"

if [ ${#PIDS_TO_KILL[@]} -gt 0 ]; then
	RED='\033[0;31m'
	NC='\033[0m' # No Color

	echo -e "${RED}"
	echo "Killing the following port forward processes"
	echo "______________________________________________"
	printf "| %-30s | %-10s | \n" "SERVICE" "PORTS"
	echo "-----------------------------------------------"
	printf '%s\n' "${ROWS[@]}" | awk '{printf "| %-30s | %-10s |\n", $2, $3 }'
	echo "-----------------------------------------------"
	echo -e "${NC}"

	kill "${PIDS_TO_KILL[@]}" || true # one may have ended since the check
fi

rm -f "$PID_FILE"
