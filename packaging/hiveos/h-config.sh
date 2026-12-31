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

_lm_normalize_bind() {
  local spec="$1"
  local fallback_port="$2"
  local low="${spec,,}"
  low="${low#"${low%%[![:space:]]*}"}"
  low="${low%"${low##*[![:space:]]}"}"

  api_disabled=0
  resolved_host="127.0.0.1"
  resolved_port="$fallback_port"

  case "$low" in
    ""|0|none|off)
      api_disabled=1
      return 0
      ;;
  esac

  local host="127.0.0.1"
  local port="$low"
  if [[ "$low" == *:* ]]; then
    host="${low%:*}"
    port="${low##*:}"
    if [[ -z "$host" || "$host" == "*" || "$host" == "0.0.0.0" ]]; then
      host="127.0.0.1"
    fi
  fi

  if [[ "$port" =~ ^[0-9]+$ ]]; then
    local pnum=$((10#$port))
    if [[ "$pnum" -eq 0 ]]; then
      api_disabled=1
      return 0
    elif [[ "$pnum" -ge 1 && "$pnum" -le 65535 ]]; then
      resolved_port="$pnum"
      if [[ "$host" =~ ^[0-9.]+$ ]]; then
        resolved_host="$host"
      fi
      return 0
    fi
  fi

  resolved_host="127.0.0.1"
  resolved_port="$fallback_port"
}

args=()
user_has_pool_flag=0
cli_bind_set=0
cli_bind_val=""
cfg_path=""
has_config_flag=0
extra_tokens=()

if [[ -n "${CUSTOM_USER_CONFIG:-}" ]]; then
  set -f
  # shellcheck disable=SC2206
  extra_tokens=($CUSTOM_USER_CONFIG)
  set +f
  n_tok="${#extra_tokens[@]}"
  for ((i = 0; i < n_tok; i++)); do
    tok="${extra_tokens[i]}"
    case "$tok" in
      --pool)
        user_has_pool_flag=1
        ;;
      -b|--api-bind)
        if ((i + 1 < n_tok)); then
          cli_bind_set=1
          cli_bind_val="${extra_tokens[i + 1]}"
          i=$((i + 1))
        fi
        ;;
      --api-bind=*)
        cli_bind_set=1
        cli_bind_val="${tok#--api-bind=}"
        ;;
      --config)
        has_config_flag=1
        if ((i + 1 < n_tok)); then
          cfg_path="${extra_tokens[i + 1]}"
          i=$((i + 1))
        fi
        ;;
      --config=*)
        has_config_flag=1
        cfg_path="${tok#--config=}"
        ;;
    esac
  done
fi

if [[ "$has_config_flag" -eq 1 ]]; then
  algo="${CUSTOM_ALGO:-}"
  algo="${algo,,}"
  [[ -n "$algo" ]] && args+=("-a" "$algo")
else
  algo="${CUSTOM_ALGO:-mca}"
  algo="${algo,,}"
  args+=("-a" "$algo")
fi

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
elif [[ "$has_config_flag" -eq 0 ]]; then
  args+=("-p" "x")
fi

cfg_bind_val=""
if [[ "$cli_bind_set" -eq 0 && -n "$cfg_path" && -r "$cfg_path" ]]; then
  cfg_bind_val="$(jq -r 'if (.api_bind? | type) == "string" then .api_bind elif (.api_bind? | type) == "number" then (.api_bind | tostring) else empty end' "$cfg_path" 2>/dev/null || true)"
fi

# Tenrai (tenq) pool mining requires --pool when a pool URL is provided
case "$algo" in
  tenq|trai|tenrai)
    if [[ -n "${CUSTOM_URL:-}" && "$user_has_pool_flag" -eq 0 ]]; then
      args+=("--pool")
    fi
    ;;
esac

if [[ "$cli_bind_set" -eq 0 && -z "$cfg_bind_val" ]]; then
  args+=("-b" "127.0.0.1:${api_port}")
fi

if [[ "${#extra_tokens[@]}" -gt 0 ]]; then
  args+=("${extra_tokens[@]}")
fi

if [[ "$cli_bind_set" -eq 1 ]]; then
  effective_bind="$cli_bind_val"
elif [[ -n "$cfg_bind_val" ]]; then
  effective_bind="$cfg_bind_val"
else
  effective_bind="127.0.0.1:${api_port}"
fi

api_disabled=0
resolved_host="127.0.0.1"
resolved_port="$api_port"
_lm_normalize_bind "$effective_bind" "$api_port"

printf '%s\n' "${args[@]}" > "$CUSTOM_CONFIG_FILENAME"
printf 'LOOMINER_API_DISABLED=%s\nLOOMINER_API_HOST=%s\nLOOMINER_API_PORT=%s\n' \
  "$api_disabled" "$resolved_host" "$resolved_port" > "${CUSTOM_CONFIG_FILENAME}.api"
