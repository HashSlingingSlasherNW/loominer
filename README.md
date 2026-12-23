<div align="center">

<img src="assets/loominer-banner.jpg" alt="LooMiner — Hand-Built CUDA Kernels" width="100%" />

Clean-room, unpacked CUDA miner hand-tuned for **NVIDIA Volta (`sm_70`)** GPUs on Linux — pure cubins, `0` PTX, `< 5%` host CPU.

<a href="https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.1"><img src="https://img.shields.io/badge/Release-v1.0.1-00E676?style=flat-square&labelColor=090C0F" alt="Release v1.0.1" /></a>
<a href="https://discord.gg/rUVfTEQpRr"><img src="https://img.shields.io/badge/Discord-Support-5865F2?style=flat-square&labelColor=090C0F&logo=discord&logoColor=white" alt="Discord" /></a>
<a href="#system-requirements"><img src="https://img.shields.io/badge/GPU-Volta%20sm__70-00E676?style=flat-square&labelColor=090C0F" alt="Volta sm_70" /></a>
<a href="SECURITY.md"><img src="https://img.shields.io/badge/TLS-Static%20OpenSSL%203.5.10-1E293B?style=flat-square&labelColor=090C0F" alt="Static OpenSSL 3.5.10" /></a>
<a href="#system-requirements"><img src="https://img.shields.io/badge/OS-Ubuntu%2022.04%2B-1E293B?style=flat-square&labelColor=090C0F" alt="Ubuntu 22.04+" /></a>
<a href="#dev-fee-transparency"><img src="https://img.shields.io/badge/Dev%20Fee-1.0%25-1E293B?style=flat-square&labelColor=090C0F" alt="Dev Fee 1.0%" /></a>
<a href="#security-and-binary-hygiene"><img src="https://img.shields.io/badge/Binary-Zero%20Packers-00E676?style=flat-square&labelColor=090C0F" alt="Zero Packers" /></a>

<br />

[Highlights](#highlights) · [Benchmarks](#benchmarks) · [Quick Start](#quick-start) · [Dual Mining](#dual-mining) · [CLI](#cli-reference) · [Monitoring](#monitoring-and-hiveos) · [Dev Fee](#dev-fee-transparency) · [Security](#security-and-binary-hygiene)

</div>

---

## Highlights

<table>
  <tr>
    <td width="50%" valign="top">
      <strong>⚡ Native Volta <code>sm_70</code> Cubins</strong><br />
      Compiled strictly for <code>sm_70</code> with <code>0</code> raw PTX, <code>0</code> NVRTC JIT startup stalls, <code>0</code> register spills, hand-scheduled Volta SASS (<code>proxima</code>, <code>quantus</code>, <code>tenq</code>) and Volta-tuned CUDA kernels (<code>qhash</code>, <code>cryptix_ox8</code>, <code>mca</code>, <code>sha256d_csd</code>), and auto VRAM/SM batch sizing across 12/16/32 GB cards.
    </td>
    <td width="50%" valign="top">
      <strong>🛡️ Clean-Room Unpacked ELF + Hardening</strong><br />
      Unpacked, stripped ELF with zero UPX packers, full hardening (<code>RELRO=Full</code>, <code>PIE</code>, <code>Canary</code>, <code>NX</code>, <code>FORTIFY</code>, <code>GLIBC_2.34</code>), and statically linked OpenSSL <code>3.5.10</code> supporting TLS 1.3 <code>X25519MLKEM768</code> PQ-TLS.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <strong>✅ Epoch-Aware CPU Share Verification</strong><br />
      Every GPU candidate share is re-verified on CPU before submission. Tenrai (<code>tenq</code>) enforces Bech32m reward-lock checks and interruptible background epoch pre-building; <code>cryptix_ox8</code> achieves <code>1.02–1.61 ms</code> job abort.
    </td>
    <td width="50%" valign="top">
      <strong>🪶 <code>&lt; 5%</code> Celeron Host CPU Sync</strong><br />
      <code>cudaDeviceScheduleBlockingSync</code> + <code>cudaEventBlockingSync</code> eliminates spin-wait CPU saturation on dual-core Celeron mining rigs, paired with strict <code>CUDA_DEVICE_ORDER=PCI_BUS_ID</code> index alignment.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <strong>⚖️ Zero-Disconnect <code>1.0%</code> Dev Fee</strong><br />
      Uniform <code>60s</code> per <code>6,000s</code> schedule (<code>300s</code> startup grace, <code>10s</code> pre-connect warmup) over a dual-socket switch with <code>0</code> user pool drops, user-only <code>ar</code> accounting, and <code>50%</code> dual-mining stagger.
    </td>
    <td width="50%" valign="top">
      <strong>🌡️ Native HBM2 Thermal Guard + Dual Mining</strong><br />
      <code>dlopen("libnvidia-ml.so.1")</code> core and HBM2 hysteresis (<code>--temp-stop</code> / <code>--mem-temp-stop</code>) with no CUDA toolkit required, loopback <code>127.0.0.1:4068</code> JSON API, and <code>mca+csd</code> / <code>mca+quantus</code> dual mining via <code>--dual-ratio auto</code>.
    </td>
  </tr>
</table>

| Property | LooMiner (`v1.0.1`) | Generic Packed Multi-Miners |
| :--- | :--- | :--- |
| **Volta (`sm_70`) Kernel Engineering** | Pure `sm_70` cubins, `0` PTX, `0` NVRTC JIT, `0` register spills, hand-scheduled Volta SASS | Generic PTX/SASS fallback, high spill counts, JIT startup stalls |
| **Binary Transparency & Packaging** | **Unpacked**, stripped ELF (`RELRO=Full`, `PIE`, `Canary`, `NX`, `FORTIFY`), `SHA256SUMS` + SSH sig | UPX / custom obfuscation packers that trigger AV false positives |
| **TLS & Post-Quantum Security** | Statically linked **OpenSSL 3.5.10** (`0` `libssl.so`), strict CA/SAN checks, `X25519MLKEM768` PQ-TLS | System OpenSSL linkage breaks (`libssl.so.1.1`/`3`), disabled cert checks |
| **CPU & Celeron Rig Efficiency** | `cudaDeviceScheduleBlockingSync` + `cudaEventBlockingSync`: `< 5%` host CPU | Spin-wait polling saturates low-power CPUs |
| **Dev Fee Integrity** | Uniform **1.00%** (`60s / 6000s`) dual-socket switch (`0` user disconnects), user-only `ar` | Hidden fee spikes, pool reconnect storms, opaque share counters |
| **Telemetry & Watchdog API** | Loopback-only (`127.0.0.1:4068`) HTTP JSON API (`GET /`, `GET /summary`), HBM2 thermal guard | Unauthenticated `0.0.0.0` binds or missing HBM2 hysteresis |

---

## Runtime Pipeline

```text
  ┌──────────────────────┐       ┌─────────────────┐       ┌──────────────────────┐
  │ Pool TLS / PQ-TLS    │──────▶│ JobSnapshot     │──────▶│ sm_70 Kernels        │
  │ (OpenSSL 3.5.10)     │       │ (Lock-Free)     │       │ (Pure Cubins, 0 PTX) │
  └──────────▲───────────┘       └────────▲────────┘       └──────────┬───────────┘
             │                            │                           │
             │              ┌─────────────┴────────────┐              ▼
             │              │ Zero-Disconnect          │   ┌──────────────────────┐
             │              │ DevFee Mux (60s/6000s)   │   │ CPU ShareVerifier    │
             │              └─────────────▲────────────┘   │ (+Bech32m Lock)      │
             │                            │                └──────────┬───────────┘
             │                            │                           │
             │              ┌─────────────┴────────────┐              │
             └──────────────┤ Submit (User / Dev Sock) │◀─────────────┘
                            └──────────────────────────┘

  ┌─────────────────────────────┐         ┌───────────────────────────────────────┐
  │ NVML Core+HBM2 Guard        │         │ 127.0.0.1:4068 HTTP JSON API          │
  │ (dlopen libnvidia-ml;       │─ ─ ─ ─ ▶│ (GET /, GET /summary; user-only ar)   │
  │  guards sm_70 Kernels)      │         │ Reads live kernel & NVML telemetry    │
  └─────────────────────────────┘         └───────────────────────────────────────┘
```

---

## Benchmarks

All single-GPU benchmarks below are measured at **locked `1350 MHz` SM / `810 MHz` HBM2** on Linux x86_64 (`cuda12.4-sm70`, pure `sm_70` cubins, `0` PTX, `0` register spills, `< 5%` host CPU). `Tesla V100` (`80 SM`) and `CMP 100-210` (`68 SM`) rows are strictly separated with zero mixed baselines.

### Single-Algorithm Benchmarks

| Algorithm | GPU Model | SMs | Clocks | Sustained | Power (NVML) | Efficiency | Kernel & Notes |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`proxima`** (`PROX`, aligned-504B) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **4.10 GH/s** | `104.2 W` | **39.38 MH/s/W** | `proxima-blake2b-volta` (`psass.py` `Y=16` L0I lockstep), `0` spills, `proxima.aligned-tail.v1` |
| **`proxima`** (`PROX`, aligned-504B) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **3.55 GH/s** | `127.3 W` | **27.93 MH/s/W** | Same `sm_70` SASS kernel (`0` spills), `proxima.aligned-tail.v1` |
| **`proxima`** (`PROX`, ordinary-369B) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **2.95 GH/s** | `118.3 W` | **24.90 MH/s/W** | `proxima-blake2b-volta` generic `K_XU=2`, `0` spills (non-aligned prefix) |
| **`proxima`** (`PROX`, ordinary-369B) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **2.51 GH/s** | `136.1 W` | **18.44 MH/s/W** | Same `sm_70` generic `K_XU=2` kernel (`0` spills) |
| **`qhash`** (`QTC`) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **1,748.87 MH/s** | `137.6 W` | **12.71 MH/s/W** | `qhash-fp32-volta`, L0I-fit rolled SHA-256 + `O(16)` SMEM trig LUT, `0` spills, mandatory exact FP64 CPU verify |
| **`qhash`** (`QTC`) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **1,494.80 MH/s** | `134.1 W` | **11.15 MH/s/W** | Same `sm_70` FP32 contracted kernel (`0` spills), mandatory exact FP64 CPU verify |
| **`tenq`** (`TRAI`) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **4.95 MH/s** | `170.8 W` | **28.98 kH/s/W** | `sm70-sass-hpb8`, `72` regs, `32,768 B` SMEM, `3 blks/SM`, `0` spills, transposed scratchpad + CUDA 12.4 `WHILE+IF` graph (`2.02%` CPU), `2 GiB+` dataset (`~4.6 GiB` VRAM), PQ-TLS `X25519MLKEM768`; separate OC refs: `5.20 MH/s` @ `1305/877`, `5.38 MH/s` @ `1350/904` |
| **`tenq`** (`TRAI`) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **4.74 MH/s** | `167.3 W` | **28.31 kH/s/W** | `sm70-sass-hpb8`, `72` regs, `3 blks/SM`, `0` spills, wave-exact `chunk=26112` (`95.7%` of V100, `1.90%` CPU); separate OC refs: `4.94 MH/s` @ `1305/877`, `5.00 MH/s` @ `1350/877`, `5.10 MH/s` @ `1350/904` |
| **`cryptix_ox8`** (`CPAY`) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **242.15 MH/s** | `128.1 W` | **1.89 MH/s/W** | `optB2-reg-512t-1blk`, `104` regs, `1 blk/SM`, `16xM_odd` Byte-3 NibbleMix + signed-`b` Octonion + opaque BLAKE3 IMAD (`+1.5%` vs `238.68`) |
| **`cryptix_ox8`** (`CPAY`) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **207.22 MH/s** | `124.1 W` | **1.67 MH/s/W** | Same `sm_70` kernel (`+2.0%` vs `203.18`, `104` regs, `1 blk/SM`) |
| **`quantus`** (`QUAN`) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **468.60 MH/s** | `170.7 W` | **2.75 MH/s/W** | Hand-scheduled `sm_70` SASS (`64` regs, `2,450` insns); live-pool verified `55/0/0` (`467.48 MH/s`) |
| **`quantus`** (`QUAN`) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **398.08 MH/s** | `155.0 W` | **2.57 MH/s/W** | Same `sm_70` SASS kernel (`64` regs, `3.3–6.1 ms` job abort) |
| **`mca`** (`MCA`) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **12.69 kH/s** | `151.1 W` | **84.0 H/s/W** | Fused HBM2 pass (`batch=960`), `8.25×` stock OpenCL baseline |
| **`mca`** (`MCA`) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **10.90 kH/s** | `141.9 W` | **76.8 H/s/W** | Same `sm70-fused-k8-trig6` kernel (`batch=816`, `super_k=8`, `13056 MiB` scratchpad) |
| **`sha256d_csd`** (`CSD`) | **Tesla V100-PCIE-12GB** | `80` | `1350 / 810` | **2.75 GH/s** | `112.2 W` | **24.5 MH/s/W** | `40` regs; live-pool verified & dual-mining secondary |
| **`sha256d_csd`** (`CSD`) | **NVIDIA CMP 100-210**\* | `68` | `1350 / 810` | **2.35 GH/s** | `117.9 W` | **19.95 MH/s/W** | Same `sm_70` kernel (`40` regs) |

### Dual Mining

> [!NOTE]
> **Experimental / Unoptimized Feature:** Dual mining (`mca+csd`, `mca+quantus`) is early-stage / experimental in `v1.0.1` and has not yet undergone dedicated dual-kernel optimization. The dual scheduler, `--dual-ratio auto`, `1.00%` staggered dev fee, and `-3°C` Lane-1 thermal soft-throttle are functional; dedicated dual-mode kernel tuning (such as a small-CTA `quantus` dual kernel) and additional pairs are planned post-`v1.0.1`.

Measured on **Tesla V100-PCIE-12GB (`80 SM`)** at locked **`1350 MHz` SM / `810 MHz` HBM2**:

| Pair | Mode | Primary (`mca`) | Secondary | Combined Efficiency | Power (Avg) | Host CPU |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **`mca+csd`** | `--dual-ratio auto` (`ratio=120`) | **12.44 kH/s** (`-1.74%`) | **147.24 MH/s** | **103.67%** | `154.1 W` | `2.79%` |
| **`mca+csd`** | `--dual-ratio 32` (default) | **12.35 kH/s** (`-2.37%`) | **36.07 MH/s** | `98.94%` | `151.4 W` | `2.20%` |
| **`mca+quantus`** | `--dual-ratio 32` (default) | **12.34 kH/s** (`-2.46%`) | **3.11 MH/s** | `98.20%` | `154.6 W` | `3.22%` |

> [!NOTE]
> **\*CMP 100-210 (`10de:1d84`) NVML Power Sensor:** NVML board-power sensors can vary or under-report on some CMP 100-210 cards/revisions. The table above reports steady-state NVML telemetry from our calibrated test unit at locked `1350 / 810 MHz` (`+300 MHz` GPC V/F offset); always use a wall meter for exact rig-level efficiency.

> [!IMPORTANT]
> **Tenrai (`tenq`) Pool Mining Requirements:** Pass `--pool` when mining on a pool (validates `pool_address` Bech32m reward-lock headers in `mining.notify`, per `TCC-0007`), ensure `2 GiB+` epoch dataset (`~4.6 GiB` active VRAM per GPU), and use `stratum+tls://` (connects via TLS 1.3 `X25519MLKEM768` PQ-TLS with ALPN `tenrai-mining/1`). *(Note: the official Tenrai core node repository, if separate, is private/inaccessible; `tenq` derives strictly from the public `Tenrai-Technologies-Official` spec, TCC, test-vector, and reference-pool repositories.)*

---

## System Requirements

- **GPU (`v1.0.1` Volta `cuda12.4-sm70` only):** NVIDIA Volta (`sm_70`) — **Tesla V100** (12 / 16 / 32 GB), **CMP 100-210**, **Quadro GV100**, **TITAN V**. Non-Volta GPUs are skipped cleanly with a warning.
- **OS:** Ubuntu 22.04 LTS or compatible Linux x86_64 (`GLIBC >= 2.34`; `MAX_GLIBC = GLIBC_2.34`; OpenSSL `3.5.10` statically linked).
- **NVIDIA Driver:** `>= 550.54.14` recommended (CUDA 12.4; `>= 525.60.13` minimum via CUDA 12 minor-version compatibility; no CUDA toolkit installation required; CUDA runtime is statically linked).

### Multi-Architecture Roadmap (`v1.1.0+`)

- **`v1.0.1` (Current):** Strictly NVIDIA Volta (`sm_70`, `cuda12.4-sm70`, `CUBINS=9 PTX=0`, `0` spills) pure-cubin release with 7 algorithms (`tenq`, `quantus`, `cryptix_ox8`, `mca`, `sha256d_csd`, `proxima`, `qhash`), plus `mca+csd` and `mca+quantus` experimental dual mining.
- **`v1.1.0+` Multi-Arch (`CUDA 12.8+`):** Expand to Turing, Ampere, Ada Lovelace, and Blackwell (`sm_75`, `sm_80`, `sm_86`, `sm_89`, `sm_120`) alongside dual-mining upgrades and multi-arch `tenq`.

---

## Quick Start

### 1. Download, Verify Signature & Extract

Download the release archive, `SHA256SUMS`, `SHA256SUMS.sig`, and `allowed_signers` from [Releases](https://github.com/HashSlingingSlasherNW/loominer/releases):

```bash
# Verify detached SSH signature (key fingerprint: SHA256:/uBWuDFnhL9tWn4sk/6uhzLLMLZzvmFbGDLHm20FZnA)
ssh-keygen -Y verify -f allowed_signers -I release@loominer -n loominer-release -s SHA256SUMS.sig < SHA256SUMS
sha256sum -c SHA256SUMS

tar -xzf loominer-1.0.1-linux-x86_64-sm70.tar.gz
cd loominer-1.0.1-linux-x86_64-sm70
```

### 2. Inspect Devices & Built-In Self-Test (`0%` Dev Fee)

```bash
./loominer --list-devices
# defaults to mca; pass -a tenq|quantus|cryptix_ox8|proxima|qhash|sha256d_csd to test another algo
./loominer --self-test
./loominer --bench 15
```

### 3. Start Mining

**Tenrai (`tenq` / `TRAI`) over PQ-TLS 1.3:**

```bash
./loominer -a tenq --pool -o stratum+tls://POOL_HOST:PORT -u trai1YOUR_ADDRESS.rig01 -p x
```

**MercaHash V2 (`mca`) with TLS + Failover (Multi-GPU):**

```bash
./loominer -a mca \
  -d 0,1,2,3 \
  -o stratum+ssl://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x \
  -o stratum+tcp://BACKUP_HOST:PORT \
  --failover-retries 3 --failover-retry-sec 600 \
  --temp-stop 85 --temp-start 75
```

*(When `-u`/`-p` or `--u2`/`--p2` are omitted on secondary failover `-o`/`--o2` pools, LooMiner inherits credentials from Pool 0.)*

<details>
<summary><strong>Proxima (<code>proxima</code> / <code>PROX</code>) Launch Command</strong></summary>

```bash
# Negotiates proxima.aligned-tail.v1 automatically when supported by the pool
./loominer --algo proxima -o stratum+ssl://POOL_HOST:PORT -u YOUR_64HEX_ADDRESS.rig01 -p x
```

</details>

<details>
<summary><strong>Qubitcoin (<code>qhash</code> / <code>QTC</code>) Launch Command</strong></summary>

```bash
./loominer --algo qhash -o stratum+tcp://POOL_HOST:PORT -u YOUR_QTC_ADDRESS.rig01 -p x
```

</details>

<details>
<summary><strong>Quantus (<code>quantus</code> / <code>QUAN</code>) Launch Command</strong></summary>

```bash
./loominer -a quantus -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x
```

</details>

<details>
<summary><strong>CryptixHash v2 (<code>cryptix_ox8</code> / <code>CPAY</code>) Launch Command</strong></summary>

```bash
./loominer -a cryptix_ox8 -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x
```

</details>

<details>
<summary><strong>Compute Substrate (<code>sha256d_csd</code> / <code>CSD</code>) Launch Command</strong></summary>

```bash
./loominer -a sha256d_csd -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x
```

</details>

<details>
<summary><strong>Dual Mining (<code>mca+csd</code> with Auto-Tuner) Launch Command</strong></summary>

```bash
./loominer -a mca+csd \
  -o stratum+ssl://MCA_POOL:PORT -u MCA_WALLET.rig01 -p x \
  --o2 stratum+tcp://CSD_POOL:PORT --u2 CSD_WALLET.rig01 --p2 x \
  --dual-ratio auto --dual-max-primary-loss 3.0
```

</details>

<details>
<summary><strong>Custom CA &amp; Self-Signed TLS Pools</strong></summary>

```bash
./loominer -a mca -o stratum+ssl://pool.local:8495 -u YOUR_WALLET.rig01 --tls-ca-file /etc/ssl/pool-ca.pem
./loominer -a mca -o stratum+ssl://pool.local:8495 -u YOUR_WALLET.rig01 --tls-no-verify
```

</details>

---

## CLI Reference

Verified verbatim against `./loominer --help`. Algorithm names resolve through the registry: `mca` (`mercahash`, `mercatura`, `mercahash-v2`), `quantus` (`qpow`), `cryptix_ox8` (`cryptix`, `cpay`, `ox8`), `tenq` (`trai`, `tenrai`), `proxima` (`prox`), `qhash` (`qtc`), `sha256d_csd` (`csd`, `sha256d`).

### Core Mining & Diagnostic Flags

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `-a, --algo` | `NAME` | Algorithm: `mca` (default), `quantus`, `cryptix_ox8`, `tenq` (Stratum V1 PQ-TLS), `proxima` (`txid-blake2b` Stratum), `qhash` (Qubitcoin contracted FP32), `sha256d_csd` (`--self-test` / `--bench` & pool/dual secondary) |
| `-o, --url` | `URL` | Pool URL (repeatable for failover; `stratum+tcp://`, `stratum+ssl://`, `stratum+tls://`) |
| `-u, --user` | `USER` | Pool username / `wallet.worker` (repeatable; inherits Pool 0 if omitted) |
| `-p, --pass` | `PASS` | Pool password (repeatable; default: `x`) |
| `-d, --devices` | `SPEC` | CUDA device indices (e.g. `0,1,2,3` or `all`; default: all `sm_70` GPUs) |
| `-b, --api-bind` | `SPEC` | HTTP JSON stats bind `[ADDR:]PORT` (default: `127.0.0.1:4068`; `0` disables) |
| `--list-devices` | — | List detected CUDA GPUs with PCI BDF and NVML telemetry |
| `--self-test` | — | Verify GPU vs CPU byte-exactness (11 known + 256 random nonces) |
| `--bench` | `[SEC]` | Run standalone GPU benchmark (default: `20s`; `0%` dev fee) |
| `-V, --version` | — | Print version and exit |
| `-h, --help` | — | Show this help message and exit |

<details>
<summary><strong>Tenrai, TLS &amp; Failover Flags</strong></summary>

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `--pool` | — | Allow `pool_address` reward lock in Tenrai `mining.notify` (required for pool mining) |
| `--chain-id` | `HEX` | Override expected Tenrai `chain_id` (`96` hex chars; default: pinned mainnet) |
| `--tls-no-verify` | — | Disable TLS certificate & hostname verification (for self-signed pools) |
| `--tls-ca-file` | `PATH` | Custom PEM CA certificate bundle for TLS verification |
| `--failover-retries` | `N` | Reconnect attempts before failing over to next pool (default: `3`) |
| `--failover-retry-sec` | `N` | Seconds between primary Pool 0 recovery probes (default: `600`) |

</details>

<details>
<summary><strong>Dual-Mining Flags (<code>mca+csd</code>, <code>mca+quantus</code>)</strong></summary>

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

</details>

<details>
<summary><strong>Volta GPU Tuning &amp; Thermal Guard Flags</strong></summary>

| Flag | Argument | Description |
| :--- | :--- | :--- |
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

</details>

<details>
<summary><strong>Display &amp; Advanced Diagnostics Flags</strong></summary>

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `--color` | — | Force ANSI 16-color output even when piped |
| `--no-color` | — | Disable ANSI color output |
| `--no-banner` | — | Skip startup ASCII banner |
| `--status-interval` | `SEC` | Periodic status table interval in seconds (default: `15`; `5..300`) |
| `--cpu-self-test` | — | Verify 7/7 CPU reference MercaHash V2 vectors |
| `--hash-header` | `HEX` | Compute CPU digest for an 80-byte hex block header |

</details>

---

## Monitoring and HiveOS

- **HTTP Telemetry API:** Loopback-bound by default at `http://127.0.0.1:4068/` (`GET /` and `GET /summary`), compatible with HiveOS custom miners, Prometheus scrapers, and custom rig watchdogs. Full single-GPU, multi-GPU, and dual-mining JSON schemas are documented in [API.md](API.md).
- **HiveOS Custom Miner Kit:** Ready-to-use `h-manifest.conf`, `h-config.sh`, `h-run.sh`, and `h-stats.sh` scripts are included in [`packaging/hiveos/`](packaging/hiveos/).

---

## Dev Fee Transparency

LooMiner includes a transparent, uniform **1.00% dev fee** across all 7 supported algorithms (`tenq`, `quantus`, `cryptix_ox8`, `mca`, `sha256d_csd`, `proxima`, `qhash`):

- **Cadence:** **60 seconds every 6,000 seconds** of active GPU hashing (`±10%` jitter, **300s / 5-minute startup grace**, **10-second** early pre-connect warmup).
- **Dual-Mining Stagger:** Primary and secondary lanes use a **50%-staggered schedule** (`DevFeeStaggerGate`), keeping each lane at **1.00%** so slices never overlap and total fee never doubles.
- **Zero-Reconnect Dual-Socket Switching:** Your primary pool Stratum connection remains open and continues receiving `mining.notify` / `mining.set_difficulty` updates during dev-fee slices (`0` user disconnects, immediate resume on your latest buffered job, `0` stale spike). If dev pools are unreachable, LooMiner yields immediately back to your pool.
- **Watchdog-Safe Telemetry:** `GET /` continues reporting physical GPU hashrate (`hs`, `total_khs`) during dev-fee slices while `ar` strictly counts **user shares only**.
- **0% Fee Diagnostics:** `--self-test`, `--cpu-self-test`, `--bench`, and `--hash-header` never connect to any pool and carry a **0% dev fee**.

<details>
<summary><strong>Verify the 1% Dev Fee Yourself (<code>ss</code>, <code>tcpdump</code>, 24h Pool Accounting)</strong></summary>

1. **Inspect active sockets with `ss`:**
   ```bash
   watch -n 5 'ss -tnp | grep loominer'
   ```
   You will observe **1** persistent connection to your pool during normal mining, briefly **2** connections during the `10s` pre-connect + `60s` slice once every `~6,000s`, and **0** drops on your user socket.

2. **Capture packet/share counts with `tcpdump`:**
   ```bash
   sudo tcpdump -i any -nn "tcp[tcpflags] & (tcp-syn|tcp-fin|tcp-rst) != 0" -w loominer_verify.pcap
   ```
   Measure elapsed active wall time between secondary outbound SYNs (`~5,400–6,600s`) and confirm slice duration (`60s` = `1.0%`).

3. **24-hour pool-side share audit:**
   Compare `ar[0]` reported by `curl -s http://127.0.0.1:4068/ | jq '.ar'` against your pool dashboard accepted-share total over 24h (`14` slices × `60s` = `840s / 86,400s` ≈ `0.97%` accounting for initial `300s` grace, converging to `1.00%` steady state).

</details>

---

## Security and Binary Hygiene

- **Transport Security:** Statically linked **OpenSSL `3.5.10`** (`0` runtime `libssl.so`), strict CA/SAN verification by default, plus TLS 1.3 `X25519MLKEM768` PQ-TLS for `tenq`.
- **Hardened Unpacked ELF:** Stripped ELF with `RELRO=Full`, `PIE`, `Canary`, `NX`, `FORTIFY`, `MAX_GLIBC=GLIBC_2.34`, `9` pure `sm_70` cubins, `0` PTX, and zero packers/UPX.
- **Release Signing Key (`ED25519`):** `SHA256:/uBWuDFnhL9tWn4sk/6uhzLLMLZzvmFbGDLHm20FZnA` (`release@loominer`, namespace `loominer-release` in [`allowed_signers`](allowed_signers)).
- **Policies & Notices:** See [SECURITY.md](SECURITY.md) for Private Vulnerability Reporting, [LICENSE](LICENSE) for distribution terms, and [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES) for algorithm/library attributions.

<details>
<summary><strong>Inspect Binary Hygiene Yourself (<code>ldd</code>, <code>readelf</code>, <code>cuobjdump</code>)</strong></summary>

```bash
ldd ./loominer
readelf -lW ./loominer | grep -E 'GNU_RELRO|GNU_STACK'
readelf -d ./loominer | grep -E 'BIND_NOW|NEEDED'
cuobjdump --list-elf ./loominer
cuobjdump --list-ptx ./loominer   # expected: empty (0 PTX)
```

</details>

---

## Support & Community

- **Discord Support:** Join the [LooMiner Discord](https://discord.gg/rUVfTEQpRr) for setup help, tuning, and hardware troubleshooting (`#support`, `#hardware`).
- **Bug Reports & Feature Requests:** Open an issue on [GitHub Issues](https://github.com/HashSlingingSlasherNW/loominer/issues) for reproducible bug reports or algorithm requests.
- **Security Disclosures:** Report vulnerabilities privately via GitHub Private Vulnerability Reporting — see [SECURITY.md](SECURITY.md).

---

<div align="center">

<img src="assets/loominer-logo.png" width="72" alt="LooMiner Logo" />

<br />

[Security](SECURITY.md) · [API](API.md) · [Changelog](CHANGELOG.md) · [License](LICENSE) · [Third-Party Notices](THIRD_PARTY_NOTICES) · [HiveOS Kit](packaging/hiveos/) · [Issues](https://github.com/HashSlingingSlasherNW/loominer/issues)

</div>
