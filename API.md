# LooMiner HTTP JSON API (`v1.0.4` schema; verified against `src/core/http_api.cpp`)

LooMiner exposes a lightweight, read-only HTTP/1.1 JSON telemetry endpoint bound to loopback by default (`127.0.0.1:4068`).

Configure the bind address with `-b` / `--api-bind`:

```bash
# Default (loopback only)
./loominer -b 127.0.0.1:4068 ...

# Custom port on loopback
./loominer -b 4069 ...

# Listen on all interfaces (use only on trusted private LANs)
./loominer -b 0.0.0.0:4068 ...

# Disable HTTP API
./loominer -b 0 ...
```

## Endpoints

| Method | Path | Status | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/` | `200 OK` | Full miner and per-GPU telemetry snapshot (`application/json`) |
| `GET` | `/summary` | `200 OK` | Alias for `/` (identical JSON payload) |
| `GET` | `/metrics` | `200 OK` | Prometheus text exposition (`text/plain; version=0.0.4; charset=utf-8`), zero extra NVML calls |
| `GET` | any other path | `404 Not Found` | `{"error":"not found"}` |
| non-`GET` | any path | `405 Method Not Allowed` | `{"error":"method not allowed"}` |
| malformed / `> 2048 B` | any path | `400 Bad Request` | `{"error":"bad request"}` |

JSON endpoints include `Content-Type: application/json`, and `/metrics` includes `Content-Type: text/plain; version=0.0.4; charset=utf-8`. All responses include `Cache-Control: no-store` and `Connection: close`.

---

## Response Schema

### Top-Level Fields

| Field | Type | Description |
| :--- | :--- | :--- |
| `hs` | `number[]` | Per-GPU hashrate array in **H/s** (matches `devices[]` order). During dev-fee slices, continues reporting physical GPU hashrate so external watchdogs never false-trigger. |
| `hs_units` | `string` | Hashrate unit for `hs` (`"hs"`). |
| `total_khs` | `number` | Aggregate rig hashrate in **kH/s** (`sum(hs) / 1000.0`). |
| `ar` | `[uint, uint, uint]` | User share counters `[accepted, rejected, stale]`. Strictly tracks **user shares only** (dev-fee shares never modify `ar`). |
| `algo` | `string` | Active algorithm identifier (`"mca"`, `"sha256d_csd"`, `"quantus"`, `"z0"`, `"cryptix_ox8"`, `"tenq"`, `"proxima"`, `"qhash"`, `"xhash"`, `"neb"`). |
| `ver` | `string` | Miner version string (`"loominer-1.0.4"`). |
| `uptime` | `uint` | Miner uptime in seconds. |
| `active` | `boolean` | `true` if at least one GPU worker is actively hashing. |
| `pool` | `string` | Active user Stratum pool URL. |
| `pool_index` | `int` | Zero-based index of the active user pool (`0` = primary). |
| `pool_rtt_ms` | `number \| null` | Latest Stratum share-reply RTT in ms (`null` until the first pool share reply arrives). |
| `pool_rtt_ewma_ms` | `number \| null` | Exponentially weighted moving average Stratum RTT in ms (`null` until the first pool share reply arrives). |
| `dev_fee_pct` | `number` | Configured dev-fee percentage (`1.00`). |
| `dev_fee` | `object` | **Additive:** auditable dev-fee accounting object (`target_pct`, `user_hash_sec`, `dev_fee_hash_sec`, `observed_fee_pct`, `windows_completed`, `grace_period_active`). |
| `cpu_verify_failed` | `uint` | Count of GPU candidates rejected by the CPU share verifier (never submitted). |
| `dropped_candidates` | `uint` | Count of candidates dropped (stale epoch / bounded queue overflow). |
| `devices` | `object[]` | Per-GPU telemetry and status objects in `PCI_BUS_ID` order. |
| `dual` | `object` | **Additive (present only in dual-mining mode):** secondary lane summary (`algo`, `pool`, `pool_index`, `pool_rtt_ms`, `pool_rtt_ewma_ms`, `hs[]`, `hs_units`, `total_khs`, `ar[]`, `ratio[]`, `dev_fee_pct`, `dev_fee`, `active`, `dual_auto_tuning`). |

### `dev_fee` Object Fields (Top-Level & `dual.dev_fee`)

| Field | Type | Description |
| :--- | :--- | :--- |
| `target_pct` | `number` | Configured target dev-fee percentage (`1.00`). |
| `user_hash_sec` | `number` | Cumulative active user-lane hashing seconds accrued. |
| `dev_fee_hash_sec` | `number` | Cumulative active dev-fee hashing seconds accrued. |
| `observed_fee_pct` | `number` | Observed fee percentage across accrued active hashing time. |
| `windows_completed` | `uint` | Number of completed dev-fee windows. |
| `grace_period_active` | `boolean` | `true` during the initial `300s` startup grace period. |

> **Backwards Compatibility:** All `v1.0.2` / `v1.0.3` telemetry fields (`pool_rtt_ms`, `pool_rtt_ewma_ms`, `dev_fee`, `devices[].throttle_mask`, `devices[].throttle_reasons`, `dual.pool_rtt_ms`, `dual.pool_rtt_ewma_ms`, `dual.dev_fee`) are strictly additive. Existing HiveOS `h-stats.sh` and `rigd` consumers continue working unchanged.

### `devices[]` Element Fields

| Field | Type | Description |
| :--- | :--- | :--- |
| `index` | `int` | CUDA device index (`CUDA_DEVICE_ORDER=PCI_BUS_ID`). |
| `name` | `string` | CUDA device model name (e.g. `"Tesla V100-PCIE-12GB"`). |
| `pci_bus_id` | `string` | PCI BDF address (`"0000:04:00.0"`). |
| `hs` | `number` | GPU hashrate in **H/s**. |
| `temp_core` | `int` | GPU core temperature in °C (`-1` if NVML unavailable). |
| `temp_mem` | `int` | HBM2 memory temperature in °C (`-1` if NVML unavailable). |
| `power_w` | `number` | Reported GPU power draw in watts (`0.0` if unavailable). |
| `efficiency` | `number` | Efficiency in **H/s/W** (`hs / power_w`, or `0.0` if `power_w == 0`). |
| `fan_pct` | `int` | Fan speed percentage (`-1` on passive datacenter cards or if unavailable). |
| `sm_clock_mhz` | `int` | Current SM clock frequency in MHz (`-1` if unavailable). |
| `throttle_mask` | `string` | **Additive:** NVML clock-event / throttle bitmask formatted as lowercase hex string (e.g. `"0x0"`). |
| `throttle_reasons` | `string[]` | **Additive:** decoded active NVML throttle reasons (`"sw_power_cap"`, `"hw_thermal_slowdown"`, `"sw_thermal_slowdown"`, `"hw_slowdown"`, `"hw_power_brake"`, `"sync_boost"`, `"applications_clocks_setting"`, `"gpu_idle"`). |
| `thermal_paused` | `boolean` | `true` when GPU hashing is paused by `--temp-stop` / `--temp-start`. |
| `active` | `boolean` | `true` when the GPU worker is actively executing hashes. |
| `kernel` | `string` | Selected CUDA kernel variant (`"sm70-fused-k8"`, `"sm70-fused-k4-trig3"`, `"sm70-legacy-s1"`, `"quantus-qpow-volta"`, `"cryptix-ox8-volta"`, `"sm70-sass-hpb8"`, `"sm70-rolled-hpb8"`, `"proxima-blake2b-volta"`, `"qhash-fp32-volta"`, etc.). |
| `errored` | `boolean` | `true` if the GPU worker hit a fatal error and stopped. |
| `last_error` | `string` | Last error message for this GPU (empty string if none). |
| `dual_hs` | `number` | **Dual-mode only:** secondary GPU hashrate in **H/s**. |
| `dual_ratio` | `uint` | **Dual-mode only:** active dual ratio (`0..256`). |
| `dual_thermal_throttled` | `boolean` | **Dual-mode only:** `true` when secondary lane is throttled by soft thermal guard. |
| `dual_auto_tuning` | `boolean` | **Dual-mode only:** `true` while `DualAutoTuner` is probing/confirming ratio. |
| `oc_managed` | `boolean` | **Additive:** `true` if LooMiner owns at least one NVML OC domain on this GPU. |
| `oc_status` | `string` | **Additive:** OC state (`"unmanaged"`, `"applied"`, `"dry_run"`, `"disabled"`, `"permission_denied"`, `"restored"`, `"safe_floor"`, `"error"`). |
| `core_offset_mhz` | `int` | **Additive:** cached GPU core clock VF offset in MHz (`0` if unset/unavailable). |
| `mem_offset_mhz` | `int` | **Additive:** cached GPU memory clock offset in MHz (`0` if unset/unavailable). |
| `power_limit_w` | `int` | **Additive:** cached GPU power limit in watts (`0` if unset/unavailable). |
| `uv_margin_mhz` | `int \| null` | **Additive:** Volta undervolt margin `M_uv = (stock_max + core_off) - lgc` when locked clock is active (`null` otherwise). |

---

## Sample Payloads

### Single-GPU (`mca` @ locked `1350/810 MHz`, `CUDA_VISIBLE_DEVICES=<UUID>` Compatible)

```json
{
  "hs": [12650.90],
  "hs_units": "hs",
  "total_khs": 12.65090,
  "ar": [142, 0, 0],
  "algo": "mca",
  "ver": "loominer-1.0.4",
  "uptime": 3604,
  "active": true,
  "pool": "stratum+ssl://pool.example.com:8495",
  "pool_index": 0,
  "pool_rtt_ms": 42.3,
  "pool_rtt_ewma_ms": 41.8,
  "dev_fee_pct": 1.00,
  "dev_fee": {
    "target_pct": 1.00,
    "user_hash_sec": 3574.00,
    "dev_fee_hash_sec": 30.00,
    "observed_fee_pct": 0.83,
    "windows_completed": 0,
    "grace_period_active": false
  },
  "cpu_verify_failed": 0,
  "dropped_candidates": 0,
  "devices": [
    {
      "index": 0,
      "name": "Tesla V100-PCIE-12GB",
      "pci_bus_id": "0000:04:00.0",
      "hs": 12650.90,
      "temp_core": 42,
      "temp_mem": 55,
      "power_w": 151.1,
      "efficiency": 83.73,
      "fan_pct": -1,
      "sm_clock_mhz": 1350,
      "throttle_mask": "0x0",
      "throttle_reasons": [],
      "thermal_paused": false,
      "active": true,
      "kernel": "sm70-fused-k8",
      "errored": false,
      "last_error": "",
      "oc_managed": false,
      "oc_status": "unmanaged",
      "core_offset_mhz": 0,
      "mem_offset_mhz": 0,
      "power_limit_w": 0,
      "uv_margin_mhz": null
    }
  ]
}
```

### Multi-GPU Mixed Volta Rig (`-d 0,1,2,3`, `mca`)

```json
{
  "hs": [10753.20, 10749.80, 12650.90, 12648.40],
  "hs_units": "hs",
  "total_khs": 46.80230,
  "ar": [618, 0, 1],
  "algo": "mca",
  "ver": "loominer-1.0.4",
  "uptime": 7210,
  "active": true,
  "pool": "stratum+ssl://pool.example.com:8495",
  "pool_index": 0,
  "pool_rtt_ms": 38.6,
  "pool_rtt_ewma_ms": 39.1,
  "dev_fee_pct": 1.00,
  "dev_fee": {
    "target_pct": 1.00,
    "user_hash_sec": 7150.00,
    "dev_fee_hash_sec": 60.00,
    "observed_fee_pct": 0.83,
    "windows_completed": 1,
    "grace_period_active": false
  },
  "cpu_verify_failed": 0,
  "dropped_candidates": 0,
  "devices": [
    {
      "index": 0,
      "name": "NVIDIA CMP 100-210",
      "pci_bus_id": "0000:01:00.0",
      "hs": 10753.20,
      "temp_core": 51,
      "temp_mem": 55,
      "power_w": 44.2,
      "efficiency": 243.29,
      "fan_pct": -1,
      "sm_clock_mhz": 1350,
      "throttle_mask": "0x0",
      "throttle_reasons": [],
      "thermal_paused": false,
      "active": true,
      "kernel": "sm70-fused-k8",
      "errored": false,
      "last_error": "",
      "oc_managed": false,
      "oc_status": "unmanaged",
      "core_offset_mhz": 0,
      "mem_offset_mhz": 0,
      "power_limit_w": 0,
      "uv_margin_mhz": null
    },
    {
      "index": 1,
      "name": "NVIDIA CMP 100-210",
      "pci_bus_id": "0000:03:00.0",
      "hs": 10749.80,
      "temp_core": 52,
      "temp_mem": 56,
      "power_w": 44.0,
      "efficiency": 244.31,
      "fan_pct": -1,
      "sm_clock_mhz": 1350,
      "throttle_mask": "0x0",
      "throttle_reasons": [],
      "thermal_paused": false,
      "active": true,
      "kernel": "sm70-fused-k8",
      "errored": false,
      "last_error": "",
      "oc_managed": false,
      "oc_status": "unmanaged",
      "core_offset_mhz": 0,
      "mem_offset_mhz": 0,
      "power_limit_w": 0,
      "uv_margin_mhz": null
    },
    {
      "index": 2,
      "name": "Tesla V100-PCIE-12GB",
      "pci_bus_id": "0000:04:00.0",
      "hs": 12650.90,
      "temp_core": 43,
      "temp_mem": 55,
      "power_w": 151.1,
      "efficiency": 83.73,
      "fan_pct": -1,
      "sm_clock_mhz": 1350,
      "throttle_mask": "0x0",
      "throttle_reasons": [],
      "thermal_paused": false,
      "active": true,
      "kernel": "sm70-fused-k8",
      "errored": false,
      "last_error": "",
      "oc_managed": false,
      "oc_status": "unmanaged",
      "core_offset_mhz": 0,
      "mem_offset_mhz": 0,
      "power_limit_w": 0,
      "uv_margin_mhz": null
    },
    {
      "index": 3,
      "name": "Tesla V100-PCIE-12GB",
      "pci_bus_id": "0000:05:00.0",
      "hs": 12648.40,
      "temp_core": 44,
      "temp_mem": 56,
      "power_w": 151.4,
      "efficiency": 83.54,
      "fan_pct": -1,
      "sm_clock_mhz": 1350,
      "throttle_mask": "0x0",
      "throttle_reasons": [],
      "thermal_paused": false,
      "active": true,
      "kernel": "sm70-fused-k8",
      "errored": false,
      "last_error": "",
      "oc_managed": false,
      "oc_status": "unmanaged",
      "core_offset_mhz": 0,
      "mem_offset_mhz": 0,
      "power_limit_w": 0,
      "uv_margin_mhz": null
    }
  ]
}
```

> **Note on CMP 100-210 (`10de:1d84`) `power_w`:** The CMP 100-210 NVML board sensor under-reports total board draw (`~44 W` reported vs actual wall draw), so `efficiency` reported by NVML for CMP 100-210 reflects the sensor reading rather than wall power.

### Single-GPU `cryptix_ox8` (Tesla V100 @ locked `1350/810 MHz`)

```json
{
  "hs": [258384114.00],
  "hs_units": "hs",
  "total_khs": 258384.11400,
  "ar": [24, 0, 0],
  "algo": "cryptix_ox8",
  "ver": "loominer-1.0.4",
  "uptime": 900,
  "active": true,
  "pool": "stratum+tcp://pool.example.com:3333",
  "pool_index": 0,
  "pool_rtt_ms": null,
  "pool_rtt_ewma_ms": null,
  "dev_fee_pct": 1.00,
  "dev_fee": {
    "target_pct": 1.00,
    "user_hash_sec": 900.00,
    "dev_fee_hash_sec": 0.00,
    "observed_fee_pct": 0.00,
    "windows_completed": 0,
    "grace_period_active": false
  },
  "cpu_verify_failed": 0,
  "dropped_candidates": 0,
  "devices": [
    {
      "index": 0,
      "name": "Tesla V100-PCIE-12GB",
      "pci_bus_id": "0000:04:00.0",
      "hs": 258384114.00,
      "temp_core": 58,
      "temp_mem": 60,
      "power_w": 148.4,
      "efficiency": 1741132.84,
      "fan_pct": -1,
      "sm_clock_mhz": 1350,
      "throttle_mask": "0x0",
      "throttle_reasons": [],
      "thermal_paused": false,
      "active": true,
      "kernel": "cryptix-ox8-volta",
      "errored": false,
      "last_error": "",
      "oc_managed": false,
      "oc_status": "unmanaged",
      "core_offset_mhz": 0,
      "mem_offset_mhz": 0,
      "power_limit_w": 0,
      "uv_margin_mhz": null
    }
  ]
}
```

### Dual-Mining (`mca+csd` with `--dual-ratio auto`, converged `ratio=120`)

```json
{
  "hs": [12438.20],
  "hs_units": "hs",
  "total_khs": 12.43820,
  "ar": [30, 0, 0],
  "algo": "mca",
  "ver": "loominer-1.0.4",
  "uptime": 180,
  "active": true,
  "pool": "stratum+ssl://mca-pool.example.com:8495",
  "pool_index": 0,
  "pool_rtt_ms": 40.2,
  "pool_rtt_ewma_ms": 40.5,
  "dev_fee_pct": 1.00,
  "dev_fee": {
    "target_pct": 1.00,
    "user_hash_sec": 180.00,
    "dev_fee_hash_sec": 0.00,
    "observed_fee_pct": 0.00,
    "windows_completed": 0,
    "grace_period_active": true
  },
  "cpu_verify_failed": 0,
  "dropped_candidates": 0,
  "devices": [
    {
      "index": 0,
      "name": "Tesla V100-PCIE-12GB",
      "pci_bus_id": "0000:04:00.0",
      "hs": 12438.20,
      "temp_core": 38,
      "temp_mem": 50,
      "power_w": 154.1,
      "efficiency": 80.72,
      "fan_pct": -1,
      "sm_clock_mhz": 1350,
      "throttle_mask": "0x0",
      "throttle_reasons": [],
      "thermal_paused": false,
      "active": true,
      "kernel": "sm70-fused-k8",
      "errored": false,
      "last_error": "",
      "dual_hs": 147240000.00,
      "dual_ratio": 120,
      "dual_thermal_throttled": false,
      "dual_auto_tuning": false,
      "oc_managed": false,
      "oc_status": "unmanaged",
      "core_offset_mhz": 0,
      "mem_offset_mhz": 0,
      "power_limit_w": 0,
      "uv_margin_mhz": null
    }
  ],
  "dual": {
    "algo": "sha256d_csd",
    "pool": "stratum+tcp://csd-pool.example.com:3333",
    "pool_index": 0,
    "pool_rtt_ms": 28.4,
    "pool_rtt_ewma_ms": 29.0,
    "hs": [147240000.00],
    "hs_units": "hs",
    "total_khs": 147240.00000,
    "ar": [12, 0, 0],
    "ratio": [120],
    "dev_fee_pct": 1.00,
    "dev_fee": {
      "target_pct": 1.00,
      "user_hash_sec": 180.00,
      "dev_fee_hash_sec": 0.00,
      "observed_fee_pct": 0.00,
      "windows_completed": 0,
      "grace_period_active": true
    },
    "active": true,
    "dual_auto_tuning": false
  }
}
```
