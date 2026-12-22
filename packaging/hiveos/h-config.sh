#!/usr/bin/env bash
(return 0 2>/dev/null) || set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=h-manifest.conf
source "${SCRIPT_DIR}/h-manifest.conf"

if [[ -z "${CUSTOM_CONFIG_FILENAME:-}" ]]; then
  echo "CUSTOM_CONFIG_FILENAME is unset" >&2
  return 1 2>/dev/null || exit 1
fi
mkdir -p "$(dirname "$CUSTOM_CONFIG_FILENAME")"

algo="${CUSTOM_ALGO:-mca}"
algo="${algo,,}"
api_port="${CUSTOM_API_PORT:-4068}"

args=()
args+=("-a" "$algo")

if [[ -n "${CUSTOM_URL:-}" ]]; then
  while IFS= read -r line; do
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -n "$line" ]] && args+=("-o" "$line")
  done <<< "$CUSTOM_URL"
fi

if [[ -n "${CUSTOM_TEMPLATE:-}" ]]; then
  args+=("-u" "$CUSTOM_TEMPLATE")
fi

if [[ -n "${CUSTOM_PASS:-}" ]]; then
  args+=("-p" "$CUSTOM_PASS")
else
  args+=("-p" "x")
fi

user_has_pool_flag=0
user_has_bind_flag=0
extra_tokens=()

if [[ -n "${CUSTOM_USER_CONFIG:-}" ]]; then
  set -f
  # shellcheck disable=SC2206
  extra_tokens=($CUSTOM_USER_CONFIG)
  set +f
  for tok in "${extra_tokens[@]}"; do
    case "$tok" in
      --pool) user_has_pool_flag=1 ;;
      -b|--api-bind) user_has_bind_flag=1 ;;
    esac
  done
fi

# Tenrai (tenq) pool mining requires --pool when a pool URL is provided
case "$algo" in
  tenq|trai|tenrai)
    if [[ -n "${CUSTOM_URL:-}" && "$user_has_pool_flag" -eq 0 ]]; then
      args+=("--pool")
    fi
    ;;
esac

if [[ "$user_has_bind_flag" -eq 0 ]]; then
  args+=("-b" "127.0.0.1:${api_port}")
fi

if [[ "${#extra_tokens[@]}" -gt 0 ]]; then
  args+=("${extra_tokens[@]}")
fi

printf '%s\n' "${args[@]}" > "$CUSTOM_CONFIG_FILENAME"
