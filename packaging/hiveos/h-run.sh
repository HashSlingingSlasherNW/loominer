#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=h-manifest.conf
source "${SCRIPT_DIR}/h-manifest.conf"

export CUDA_DEVICE_ORDER=PCI_BUS_ID

[[ -f "${CUSTOM_CONFIG_FILENAME:-}" ]] || { echo "Missing config: ${CUSTOM_CONFIG_FILENAME:-}" >&2; exit 1; }
mkdir -p "$(dirname "${CUSTOM_LOG_BASENAME:-/var/log/miner/loominer/loominer}")"

args=()
while IFS= read -r line; do
  [[ -n "$line" ]] && args+=("$line")
done < "$CUSTOM_CONFIG_FILENAME"

BIN_PATH="${SCRIPT_DIR}/loominer"
if [[ ! -x "$BIN_PATH" && -x "${SCRIPT_DIR}/../../loominer" ]]; then
  BIN_PATH="${SCRIPT_DIR}/../../loominer"
fi

exec > >(tee -a "${CUSTOM_LOG_BASENAME}.log") 2>&1
exec stdbuf -oL -eL "$BIN_PATH" --exit-on-gpu-error "${args[@]}"
