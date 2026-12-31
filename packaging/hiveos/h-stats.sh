#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=h-manifest.conf
source "${SCRIPT_DIR}/h-manifest.conf"

_lm_api_disabled=0
_lm_api_host="127.0.0.1"
_lm_api_port="${CUSTOM_API_PORT:-4068}"
_lm_api_meta="${CUSTOM_CONFIG_FILENAME:-}.api"

if [[ -n "${CUSTOM_CONFIG_FILENAME:-}" && -r "$_lm_api_meta" ]]; then
  while IFS='=' read -r _lm_k _lm_v; do
    case "$_lm_k" in
      LOOMINER_API_DISABLED)
        [[ "$_lm_v" == "0" || "$_lm_v" == "1" ]] && _lm_api_disabled="$_lm_v"
        ;;
      LOOMINER_API_HOST)
        [[ "$_lm_v" =~ ^[0-9.]+$ ]] && _lm_api_host="$_lm_v"
        ;;
      LOOMINER_API_PORT)
        if [[ "$_lm_v" =~ ^[0-9]+$ ]]; then
          _lm_p=$((10#$_lm_v))
          ((_lm_p >= 1 && _lm_p <= 65535)) && _lm_api_port="$_lm_p"
        fi
        ;;
    esac
  done < "$_lm_api_meta"
elif [[ -n "${CUSTOM_CONFIG_FILENAME:-}" && -r "$CUSTOM_CONFIG_FILENAME" ]]; then
  # Fallback for manually edited .conf without .api sidecar
  _lm_lines=()
  while IFS= read -r _lm_l; do
    _lm_lines+=("$_lm_l")
  done < "$CUSTOM_CONFIG_FILENAME"
  _lm_cli_set=0
  _lm_bind_val=""
  _lm_cfg_path=""
  _lm_n="${#_lm_lines[@]}"
  for ((_lm_i = 0; _lm_i < _lm_n; _lm_i++)); do
    _lm_t="${_lm_lines[_lm_i]}"
    case "$_lm_t" in
      -b|--api-bind)
        if ((_lm_i + 1 < _lm_n)); then
          _lm_cli_set=1
          _lm_bind_val="${_lm_lines[_lm_i + 1]}"
          _lm_i=$((_lm_i + 1))
        fi
        ;;
      --api-bind=*)
        _lm_cli_set=1
        _lm_bind_val="${_lm_t#--api-bind=}"
        ;;
      --config)
        if ((_lm_i + 1 < _lm_n)); then
          _lm_cfg_path="${_lm_lines[_lm_i + 1]}"
          _lm_i=$((_lm_i + 1))
        fi
        ;;
      --config=*)
        _lm_cfg_path="${_lm_t#--config=}"
        ;;
    esac
  done
  if [[ "$_lm_cli_set" -eq 0 && -n "$_lm_cfg_path" && -r "$_lm_cfg_path" ]]; then
    _lm_bind_val="$(jq -r 'if (.api_bind? | type) == "string" then .api_bind elif (.api_bind? | type) == "number" then (.api_bind | tostring) else empty end' "$_lm_cfg_path" 2>/dev/null || true)"
  fi
  if [[ -n "$_lm_bind_val" || "$_lm_cli_set" -eq 1 ]]; then
    _lm_low="${_lm_bind_val,,}"
    case "$_lm_low" in
      ""|0|none|off)
        _lm_api_disabled=1
        ;;
      *)
        _lm_h="127.0.0.1"
        _lm_ps="$_lm_low"
        if [[ "$_lm_low" == *:* ]]; then
          _lm_h="${_lm_low%:*}"
          _lm_ps="${_lm_low##*:}"
          [[ -z "$_lm_h" || "$_lm_h" == "*" || "$_lm_h" == "0.0.0.0" ]] && _lm_h="127.0.0.1"
        fi
        if [[ "$_lm_ps" =~ ^[0-9]+$ ]]; then
          _lm_pn=$((10#$_lm_ps))
          if [[ "$_lm_pn" -eq 0 ]]; then
            _lm_api_disabled=1
          elif [[ "$_lm_pn" -ge 1 && "$_lm_pn" -le 65535 ]]; then
            _lm_api_port="$_lm_pn"
            [[ "$_lm_h" =~ ^[0-9.]+$ ]] && _lm_api_host="$_lm_h"
          fi
        fi
        ;;
    esac
  fi
fi

if [[ "$_lm_api_disabled" -eq 1 ]]; then
  khs=0
  khs2=""
  stats="null"
  echo "Miner HTTP API disabled" >&2
else
  stats_raw="$(curl --connect-timeout 2 --max-time 5 -s "http://${_lm_api_host}:${_lm_api_port}/" || true)"

  if [[ -z "$stats_raw" ]] || ! printf '%s' "$stats_raw" | jq -e '.devices' >/dev/null 2>&1; then
    khs=0
    khs2=""
    stats=""
    echo "Miner API not responding on ${_lm_api_host}:${_lm_api_port}" >&2
  else
    khs="$(printf '%s' "$stats_raw" | jq -r '.total_khs // 0')"
    khs2="$(printf '%s' "$stats_raw" | jq -r 'if .dual then (.dual.total_khs // 0) else "" end')"
    stats="$(printf '%s' "$stats_raw" | jq -c '
      def hex_to_dec:
        ascii_downcase | explode | reduce .[] as $c (0; . * 16 + (
          if $c >= 48 and $c <= 57 then $c - 48
          elif $c >= 97 and $c <= 102 then $c - 87
          else 0 end
        ));
      {
        hs: [.devices[].hs],
        hs_units: "hs",
        temp: [.devices[].temp_core],
        fan: [.devices[] | (if .fan_pct < 0 then 0 else .fan_pct end)],
        uptime: (.uptime // 0),
        ver: (.ver // "loominer-1.0.4"),
        ar: (.ar // [0, 0, 0]),
        algo: (.algo // "mca"),
        bus_numbers: [.devices[] | ((.pci_bus_id // "0000:00:00.0") | split(":")[1] // "0" | hex_to_dec)]
      } + (if .dual then {
        hs2: (.dual.hs // []),
        hs_units2: (.dual.hs_units // "hs"),
        ar2: (.dual.ar // [0, 0, 0]),
        algo2: (.dual.algo // "")
      } else {} end)' 2>/dev/null || true)"
    if [[ -z "$stats" ]]; then
      stats="$(printf '%s' "$stats_raw" | jq -c '{
        hs: [.devices[].hs],
        hs_units: "hs",
        temp: [.devices[].temp_core],
        fan: [.devices[] | (if .fan_pct < 0 then 0 else .fan_pct end)],
        uptime: (.uptime // 0),
        ver: (.ver // "loominer-1.0.4"),
        ar: (.ar // [0, 0, 0]),
        algo: (.algo // "mca")
      }')"
    fi
  fi
fi

[[ -n "${khs:-}" ]] || khs=0
[[ -n "${stats:-}" ]] || stats="null"
