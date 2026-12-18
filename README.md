<p align="center">
  <img alt="LooMiner — Hand-Built CUDA Kernels" src="assets/loominer-banner.jpg" width="760">
</p>

<h1 align="center">LooMiner</h1>

<p align="center">
  Clean-room, high-efficiency CUDA miner hand-tuned for <strong>NVIDIA Volta (<code>sm_70</code>)</strong> GPUs on Linux.<br>
  Supports <strong>Tenrai TenQ (<code>tenq</code>)</strong>, <strong>CryptixHash v2 (<code>cryptix_ox8</code>)</strong>, <strong>Quantus QPoW (<code>quantus</code>)</strong>, <strong>MercaHash V2 (<code>mca</code>)</strong>, <strong>Compute Substrate (<code>sha256d_csd</code>)</strong>, and <strong>Volta Dual-Mining (<code>mca+csd</code>, <code>mca+quantus</code>)</strong>.
</p>

<p align="center">
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/release-v1.0.0-blue.svg" alt="Release v1.0.0"></a>
  <a href="#system-requirements"><img src="https://img.shields.io/badge/GPU-NVIDIA%20Volta%20sm__70-76B900.svg" alt="NVIDIA Volta sm_70"></a>
  <a href="#system-requirements"><img src="https://img.shields.io/badge/OS-Ubuntu%2022.04%2B-E95420.svg" alt="Ubuntu 22.04+"></a>
  <a href="SECURITY.md"><img src="https://img.shields.io/badge/TLS-Static%20OpenSSL%203.5.10%20(PQ--TLS)-0A7E07.svg" alt="Static OpenSSL 3.5.10"></a>
  <a href="#dev-fee--self-verification"><img src="https://img.shields.io/badge/dev%20fee-1.0%25%20(60s%20%2F%206000s)-lightgrey.svg" alt="Dev Fee 1.0%"></a>
</p>

---

## What Separates LooMiner

| Property | LooMiner (`v1.0.0`) | Generic Closed Multi-Miners |
| :--- | :--- | :--- |
| **Volta (`sm_70`) Kernel Engineering** | Pure `sm_70` cubins, `0` raw PTX, `0` NVRTC JIT, `0` register spills, hand-scheduled Volta SASS (`quantus`, `tenq`, `cryptix_ox8`, `mca`) | Generic PTX/SASS fallback, high spill counts, JIT startup stalls |
| **Binary Transparency & Packaging** | **Unpacked**, stripped ELF (`RELRO=Full`, `PIE`, `Canary`, `NX`, `FORTIFY`), `GLIBC_2.34`, VirusTotal + `SHA256SUMS` + receipt | UPX / custom obfuscation packers that trigger AV false positives |
| **TLS & Post-Quantum Security** | Statically linked **OpenSSL 3.5.10** (`0` runtime `libssl.so`), strict CA/SAN verification, **TLS 1.3 `X25519MLKEM768` PQ-TLS** (`tenq`) | System OpenSSL linkage breaks (`libssl.so.1.1`/`3`), disabled cert checks |
| **CPU & Celeron Rig Efficiency** | `cudaDeviceScheduleBlockingSync` + `cudaEventBlockingSync`: `< 5%` host CPU on 2-core Celeron mining rigs | Spin-wait polling saturates low-power CPUs |
| **Dev Fee Integrity** | Uniform **1.00%** (`60s / 6000s`) dual-socket switch (`0` user pool disconnects), user-only `ar`, reproducible `ss`/`tcpdump` check | Hidden fee spikes, pool reconnect storms, opaque share counters |
| **Telemetry & Watchdog API** | Loopback-only (`127.0.0.1:4068`) HTTP JSON API (`GET /`, `GET /summary`), `rigd` & HiveOS ready, per-card HBM2 thermal guard | Unauthenticated `0.0.0.0` binds or missing HBM2 hysteresis |

---

## Verified Benchmarks

All single-GPU benchmarks below are measured at **locked `1350 MHz` SM / `810 MHz` HBM2** on Linux x86_64 with pure `sm_70` cubins, `0` PTX, `0` register spills, and `< 5%` host CPU overhead.

### Tenrai TenQ (`tenq` / `TRAI`)

| GPU Model | SMs | Clocks (SM / Mem) | Sustained Hashrate | Peak Hashrate | Power (NVML) | Efficiency | Kernel / Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tesla V100-PCIE-12GB** | `80` | `1350 / 810 MHz` | **4.69 MH/s** | **4.70 MH/s** | `120.1–125.5 W` (`~123 W`) | **38.24 kH/s/W** (`39.01` peak) | `sm70-sass-hpb4`, `72` regs, `6 blks/SM`, zero-NVRTC SASS patcher, PQ-TLS |
| **NVIDIA CMP 100-210**\* | `68` | `1350 / 810 MHz` | *Pending Phase 1 single-card parity* | — | —\* | — | Same `sm70-sass-hpb4` cubin (`68` vs `80` SMs) |

### CryptixHash v2 (`cryptix_ox8` / `CPAY`)

| GPU Model | SMs | Clocks (SM / Mem) | Sustained Hashrate | Power (NVML) | Efficiency | Kernel / Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tesla V100-PCIE-12GB** | `80` | `1350 / 810 MHz` | **238.68 MH/s** | `133.6 W` | **1.79 MH/s/W** | Phase D4 (`104` regs, `1 blk/SM`, `1.02–1.61 ms` job abort) |
| **NVIDIA CMP 100-210**\* | `68` | `1350 / 810 MHz` | *Pending Phase 1 single-card parity* | —\* | — | **4-card fleet (`2× V100 + 2× CMP 100-210`)**: `~800 MH/s` live pool-verified (`f37938c`), scaling to `~855–860 MH/s` on Phase D4 (`95da3f9`) |

### Quantus QPoW (`quantus` / `QUAN`)

| GPU Model | SMs | Clocks (SM / Mem) | Sustained Hashrate | Power (NVML) | Efficiency | Kernel / Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tesla V100-PCIE-12GB** | `80` | `1350 / 810 MHz` | **468.60 MH/s** | `170.7 W` | **2.75 MH/s/W** | Hand-scheduled `sm_70` SASS (`64` regs, `2,450` insns); live-pool verified `55/0/0` (`467.48 MH/s`) |
| **NVIDIA CMP 100-210**\* | `68` | `1350 / 810 MHz` | *Pending Phase 1 single-card parity* | —\* | — | Same `sm_70` SASS kernel |

### MercaHash V2 (`mca` / `MCA`)

| GPU Model | SMs | Clocks (SM / Mem) | Sustained Hashrate | Power (NVML) | Efficiency | Kernel / Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tesla V100-PCIE-12GB** | `80` | `1350 / 810 MHz` | **12.69 kH/s** | `151.1 W` | **~84–86 H/s/W** | Fused HBM2 pass (`batch=960`), `8.25x` stock OpenCL baseline |
| **NVIDIA CMP 100-210**\* | `68` | `1350 / 810 MHz` | *Pending Phase 1 single-card parity* | —\* | — | Same `sm70-fused-k8` kernel |

### Compute Substrate (`sha256d_csd` / `CSD`)

| GPU Model | SMs | Clocks (SM / Mem) | Sustained Hashrate | Power (NVML) | Efficiency | Kernel / Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Tesla V100-PCIE-12GB** | `80` | `1350 / 810 MHz` | **2.75 GH/s** | `112.2 W` | **24.5 MH/s/W** | `40` regs; live-pool verified & dual-mining secondary |
| **NVIDIA CMP 100-210**\* | `68` | `1350 / 810 MHz` | *Pending Phase 1 single-card parity* | —\* | — | Same `sm_70` kernel |

### Dual-Mining (`mca` Primary + Secondary, Tesla V100 @ `1350 / 810 MHz`)

| Pair | Mode | Primary (`mca`) | Secondary | Combined Efficiency | Power (Avg) | Host CPU |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **`mca+csd`** | `--dual-ratio auto` (`ratio=120`) | **12.44 kH/s** (`-1.74%`) | **147.24 MH/s** | **103.67%** | `154.1 W` | `2.79%` |
| **`mca+csd`** | `--dual-ratio 32` (default) | **12.35 kH/s** (`-2.37%`) | **36.07 MH/s** | `98.94%` | `151.4 W` | `2.20%` |
| **`mca+quantus`** | `--dual-ratio 32` (default) | **12.34 kH/s** (`-2.46%`) | **3.11 MH/s** | `98.20%` | `154.6 W` | `3.22%` |

> \* **CMP 100-210 (`10de:1d84`) NVML Power Sensor Note:** NVML systematically under-reports total board power draw on CMP 100-210 cards. Always use a wall meter for true wattage on CMP 100-210 rigs.

---

## Architecture Highlights

- **Pure Volta `sm_70` Cubins (`0` Raw PTX, `0` NVRTC):** Compiled strictly for `sm_70` with zero JIT startup delay and automatic VRAM/SM batch sizing across 12 GB, 16 GB, and 32 GB Volta cards (`tenq` patches its epoch kernels in memory via `dlopen("libcuda.so.1")` without `libnvrtc`).
- **Low-CPU Synchronization:** Uses `cudaDeviceScheduleBlockingSync` + `cudaEventBlockingSync` to keep host CPU usage `< 5%` even on dual-core Celeron mining rigs.
- **Fast Job Abort & Reward-Lock Safety:** `1.02–1.61 ms` abort latency on `cryptix_ox8`, `<= 86 ms` on `mca`, and 1,024-cut background epoch pre-building on `tenq`. Every GPU share candidate is re-verified on CPU (`tenq` additionally validates Bech32m reward-lock headers).
- **Multi-GPU `PCI_BUS_ID` Alignment:** Enforces `CUDA_DEVICE_ORDER=PCI_BUS_ID` before CUDA/NVML init so `-d` indices match `nvidia-smi`, with non-colliding `extranonce2` / nonce layouts across all GPUs.
- **Hardened Static OpenSSL 3.5.10 TLS & Failover:** Statically links `libssl.a`/`libcrypto.a` (`0` runtime `libssl.so` dependency), supporting TLS 1.3 `X25519MLKEM768` PQ-TLS + ALPN (`tenrai-mining/1`) for `tenq`, TLS 1.2+ with SNI and strict CA/SAN verification for all algorithms, and repeatable failover pools with automatic Pool 0 recovery.
- **Zero-Dependency NVML Telemetry & Hysteresis:** Dynamically loads `libnvidia-ml.so.1` via `dlopen` for core/HBM2 temps, power, fan %, and SM clocks, with per-GPU `--temp-stop`/`--temp-start` and `--mem-temp-stop`/`--mem-temp-start` hysteresis.

---

## System Requirements

- **GPU (`v1.0.0` Volta build):** NVIDIA Volta (`sm_70`) — **Tesla V100** (12 / 16 / 32 GB), **CMP 100-210**, **Quadro GV100**, **TITAN V**. Non-Volta GPUs are skipped cleanly with a warning.
- **OS:** Ubuntu 22.04 LTS or compatible Linux x86_64 (`GLIBC >= 2.34`; `MAX_GLIBC = GLIBC_2.34`; OpenSSL `3.5.10` statically linked).
- **NVIDIA Driver:** `>= 525` (no CUDA toolkit installation required; CUDA runtime is statically linked).

---

## Quick Start

### 1. Download, Verify Checksum, Signature & Extract

```bash
# Verify detached SSH signature (key fingerprint: SHA256:FpA/CPrESU49TUzGbDZ37A9gRHEDXugufjWwOu2D28I)
ssh-keygen -Y verify -f allowed_signers -I release@loominer -n loominer-release -s SHA256SUMS.sig < SHA256SUMS
sha256sum -c SHA256SUMS

tar -xzf loominer-1.0.0-linux-x86_64-sm70.tar.gz
cd loominer-1.0.0-linux-x86_64-sm70
```

### 2. Inspect Devices & Run Built-In Self-Test (`0%` Dev Fee)

```bash
./loominer --list-devices
./loominer --self-test
./loominer --bench 15
```

### 3. Start Mining

**Tenrai (`tenq` / `TRAI`, PQ-TLS 1.3 pool vs solo):**

```bash
./loominer -a tenq --pool -o stratum+tls://POOL_HOST:PORT -u trai1YOUR_ADDRESS.rig01 -p x
```

**Cryptix (`cryptix_ox8` / `CPAY`):**

```bash
./loominer -a cryptix_ox8 -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x
```

**Quantus (`quantus` / `QUAN`):**

```bash
./loominer -a quantus -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x
```

**Compute Substrate (`sha256d_csd` / `CSD`):**

```bash
./loominer -a sha256d_csd -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x
```

**MercaHash V2 (`mca`) over TLS with failover (multi-GPU):**

```bash
./loominer -a mca \
  -d 0,1,2,3 \
  -o stratum+ssl://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x \
  -o stratum+tcp://BACKUP_HOST:PORT \
  --failover-retries 3 --failover-retry-sec 600 \
  --temp-stop 85 --temp-start 75
```

**Dual-Mining (`mca+csd` with per-GPU Auto-Tuner):**

```bash
./loominer -a mca+csd \
  -o stratum+ssl://MCA_POOL:PORT -u MCA_WALLET.rig01 -p x \
  --o2 stratum+tcp://CSD_POOL:PORT --u2 CSD_WALLET.rig01 --p2 x \
  --dual-ratio auto --dual-max-primary-loss 3.0
```

*(When `-u`/`-p` or `--u2`/`--p2` are omitted on secondary failover `-o`/`--o2` pools, LooMiner inherits credentials from Pool 0.)*

**Custom CA / self-signed TLS pool:**

```bash
./loominer -a mca -o stratum+ssl://pool.local:8495 -u YOUR_WALLET.rig01 --tls-ca-file /etc/ssl/pool-ca.pem
./loominer -a mca -o stratum+ssl://pool.local:8495 -u YOUR_WALLET.rig01 --tls-no-verify
```

---

## CLI Reference

Verified against `./loominer --help`. Algorithm names resolve through the registry: `mca` (`mercahash`, `mercatura`, `mercahash-v2`), `quantus` (`qpow`), `cryptix_ox8` (`cryptix`, `cpay`, `ox8`), `tenq` (`trai`, `tenrai`), `sha256d_csd` (`csd`, `sha256d`).

### Pool & Network

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `-a, --algo` | `NAME` | Algorithm: `mca` (default), `quantus`, `cryptix_ox8`, `tenq` (Stratum V1 PQ-TLS), `sha256d_csd` (pool mining, dual secondary, `--self-test`, `--bench`) |
| `-o, --url` | `URL` | Pool URL (repeatable for failover; `stratum+tcp://`, `stratum+ssl://`, `stratum+tls://`) |
| `-u, --user` | `USER` | Pool username / `wallet.worker` (repeatable; inherits Pool 0 if omitted) |
| `-p, --pass` | `PASS` | Pool password (repeatable; default: `x`) |
| `--pool` | — | Allow `pool_address` reward lock in Tenrai `mining.notify` (required for pool mining) |
| `--chain-id` | `HEX` | Override expected Tenrai `chain_id` (`96` hex chars; default: pinned mainnet) |
| `--tls-no-verify` | — | Disable TLS certificate & hostname verification (for self-signed pools) |
| `--tls-ca-file` | `PATH` | Custom PEM CA certificate bundle for TLS verification |
| `--failover-retries` | `N` | Reconnect attempts before failing over to next pool (default: `3`) |
| `--failover-retry-sec` | `N` | Seconds between primary Pool 0 recovery probes (default: `600`) |

### Dual-Mining (Phase 1: `mca+csd`, `mca+quantus`)

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `--a2, --dual-algo` | `NAME` | Secondary algorithm (or shorthand: `-a <primary>+<secondary>`) |
| `--o2, --dual-url` | `URL` | Secondary pool URL (repeatable for failover) |
| `--u2, --dual-user` | `USER` | Secondary pool username / `wallet.worker` (repeatable; inherits Pool 0) |
| `--p2, --dual-pass` | `PASS` | Secondary pool password (repeatable; default: `x`) |
| `--tls-no-verify2` | — | Disable TLS cert/hostname verification for secondary lane |
| `--tls-ca-file2` | `PATH` | Custom PEM CA bundle for secondary lane |
| `--dual-ratio` | `SPEC` | Per-GPU dual intensity scale `0..256` or `auto` (`0` disables; default: `32`) |
| `--dual-max-primary-loss` | `PCT` | Max primary hashrate loss % for `--dual-ratio auto` (default: `3.0`; `0.5..25.0`) |

### GPU & Tuning (NVIDIA Volta `sm_70`)

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `-d, --devices` | `SPEC` | CUDA device indices (e.g. `0,1,2,3` or `all`; default: all `sm_70` GPUs) |
| `--batch` | `N[,M,...]` | Override nonce batch size per GPU (`0` = auto) |
| `--kernel` | `MODE` | Kernel mode: `auto`, `fused`, `legacy` (default: `auto` -> `fused`) |
| `--super-k` | `N` | Fused super-batch multiplier `1..16` (default: `8`) |
| `--trigger-sub` | `T` | Sub-batch that triggers overlapped Pass 1 (`-1` disables; default: `6`) |
| `--streams` | `N` | Concurrent CUDA streams `1..4` in legacy mode (default: `1`) |
| `--temp-stop` | `C` | Pause GPU when core temp `>= C` (default: `85`; `0` disables) |
| `--temp-start` | `C` | Resume paused GPU when core temp `<= C` (default: `75`) |
| `--mem-temp-stop` | `C` | Pause GPU when HBM2 temp `>= C` (default: `79`; `0` disables) |
| `--mem-temp-start` | `C` | Resume HBM2-paused GPU when HBM2 temp `<= C` (default: `70`) |
| `--no-blocking-sync` | — | Spin-wait for kernels (`quantus`): lower latency, one busy CPU core |
| `--no-cpu` | — | Accepted compatibility flag (GPU-only miner) |

### API & Diagnostics

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `-b, --api-bind` | `SPEC` | HTTP JSON stats bind `[ADDR:]PORT` (default: `127.0.0.1:4068`; `0` disables) |
| `--color` | — | Force ANSI 16-color output even when piped |
| `--no-color` | — | Disable ANSI color output |
| `--no-banner` | — | Skip startup ASCII banner |
| `--status-interval` | `SEC` | Periodic status table interval in seconds (default: `15`; `5..300`) |
| `--list-devices` | — | List detected CUDA GPUs with PCI BDF and NVML telemetry |
| `--cpu-self-test` | — | Verify 7/7 CPU reference MercaHash V2 vectors |
| `--self-test` | — | Verify GPU vs CPU byte-exactness (11 known + 256 random nonces) |
| `--bench` | `[SEC]` | Run standalone GPU benchmark (default: `20s`; `0%` dev fee) |
| `--hash-header` | `HEX` | Compute CPU digest for an 80-byte hex block header |
| `-V, --version` | — | Print version and exit |
| `-h, --help` | — | Show this help message and exit |

---

## HTTP JSON API & HiveOS Integration

- **HTTP Telemetry API:** Loopback-bound by default at `http://127.0.0.1:4068/` (`GET /` and `GET /summary`), compatible with `rigd` and HiveOS custom miners. Full single-GPU, multi-GPU, and dual-mining JSON schemas are documented in [API.md](API.md).
- **HiveOS Custom Miner Kit:** Ready-to-use `h-manifest.conf`, `h-config.sh`, `h-run.sh`, and `h-stats.sh` scripts are included in [`packaging/hiveos/`](packaging/hiveos/).

---

## Dev Fee & Self-Verification

LooMiner includes a transparent, uniform **1.00% dev fee** across all 5 supported algorithms (`tenq`, `cryptix_ox8`, `quantus`, `mca`, `sha256d_csd`) to fund ongoing kernel optimization and multi-architecture releases:

- **Cadence:** **60 seconds every 6,000 seconds** of active GPU hashing (`±10%` jitter, **5-minute startup grace**, **10-second** early pre-connect warmup).
- **Dual-Mining Stagger:** In dual-mining mode, primary and secondary lanes use a **50%-staggered schedule** (`DevFeeStaggerGate`), keeping each lane at **1.00%** so slices never overlap and total fee never doubles.
- **Zero-Reconnect Dual-Socket Switching:** Your primary pool Stratum connection remains open and continues receiving `mining.notify` / `mining.set_difficulty` updates during dev-fee slices (`0` user disconnects, immediate resume on your latest buffered job, `0` stale spike). If dev pools are unreachable, LooMiner yields immediately back to your pool.
- **Watchdog-Safe Telemetry:** `GET /` continues reporting physical GPU hashrate (`hs`, `total_khs`) during dev-fee slices while `ar` strictly counts **user shares only**.
- **0% Fee Diagnostics:** `--self-test`, `--cpu-self-test`, `--bench`, and `--hash-header` never connect to any pool and carry a **0% dev fee**.

### Verify the 1% Dev Fee Yourself

Operators can independently verify the 1.00% cadence on any Linux rig:

1. **Inspect active sockets with `ss`:**
   ```bash
   watch -n 5 'ss -tnp | grep loominer'
   ```
   You will observe **1** persistent connection to your pool during normal mining, briefly **2** connections during the 10s pre-connect + 60s slice once every ~6,000s, and **0** drops on your user socket.
2. **Capture packet/share counts with `tcpdump`:**
   ```bash
   sudo tcpdump -i any -nn "tcp port YOUR_POOL_PORT or (tcp[tcpflags] & tcp-syn != 0)" -w loominer_verify.pcap
   ```
   Measure elapsed active wall time between secondary outbound SYNs (`~5,400–6,600s`) and confirm slice duration (`60s` = `1.0%`).
3. **24-hour pool-side share audit:**
   Compare `ar[0]` reported by `curl -s http://127.0.0.1:4068/ | jq '.ar'` against your pool dashboard accepted-share total over 24h (`14` slices × `60s` = `840s / 86,400s` ≈ `0.97%` accounting for initial 5m grace, converging to `1.00%` steady state).

---

## Multi-Architecture Roadmap (`v1.1+`)

- **`v1.0.0` (Current):** Full NVIDIA Volta (`sm_70`) pure-cubin release (`tenq`, `cryptix_ox8`, `quantus`, `mca`, `sha256d_csd`, plus `mca+csd` / `mca+quantus` dual mining with `DualAutoTuner`).
- **`v1.1+` Multi-Arch (`CUDA 12.8+`):** Expand to Turing, Ampere, Ada Lovelace, and Blackwell (`sm_75`, `sm_80`, `sm_86`, `sm_89`, `sm_120`) alongside `proxima` (`PROX`), `qhash` (`QTC`), and `tenq` multi-arch kernels.

---

## License, Security & Notices

- **License:** Distributed under the [LooMiner Proprietary Binary Distribution License](LICENSE) (unmodified official binaries free to execute and redistribute; source code is proprietary).
- **Security:** See [SECURITY.md](SECURITY.md) for Private Vulnerability Reporting, TLS/PQ-TLS guarantees, ELF hardening verification, and release signing key fingerprint.
- **Third-Party Notices:** Attributions for all 5 algorithms/protocols (`mca` / Mercatura-Core / Bitcoin Core, `sha256d_csd` / Compute Substrate, `quantus` / Poseidon2-Goldilocks, `cryptix_ox8`, `tenq` / Tenrai TCC-0007), static OpenSSL `3.5.10`, NVIDIA CUDA/NVML, and build-time `CuAssembler` are documented in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
