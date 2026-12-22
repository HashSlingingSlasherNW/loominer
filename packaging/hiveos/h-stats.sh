#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=h-manifest.conf
source "${SCRIPT_DIR}/h-manifest.conf"

API_PORT="${CUSTOM_API_PORT:-4068}"
stats_raw="$(curl --connect-timeout 2 --max-time 5 -s "http://127.0.0.1:${API_PORT}/" || true)"

if [[ -z "$stats_raw" ]] || ! printf '%s' "$stats_raw" | jq -e '.devices' >/dev/null 2>&1; then
  khs=0
  khs2=""
  stats=""
  echo "Miner API not responding on 127.0.0.1:${API_PORT}" >&2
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
      ver: (.ver // "loominer-1.0.0"),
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
      ver: (.ver // "loominer-1.0.0"),
      ar: (.ar // [0, 0, 0]),
      algo: (.algo // "mca")
    }')"
  fi
fi

[[ -n "${khs:-}" ]] || khs=0
[[ -n "${stats:-}" ]] || stats="null"
