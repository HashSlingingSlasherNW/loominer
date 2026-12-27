<div align="center">

<img src="assets/loominer-banner.jpg" alt="LooMiner: hand-built CUDA kernels" width="100%" />

**A CUDA miner tuned for NVIDIA Volta. Nine algorithms, one binary, flat 1% dev fee.**<br />
Tesla V100 · CMP 100-210 · Quadro GV100 · TITAN V

<a href="https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.2"><img src="https://img.shields.io/badge/Release-v1.0.2-00E676?style=flat-square&labelColor=090C0F" alt="Release v1.0.2" /></a>
<a href="#requirements"><img src="https://img.shields.io/badge/GPU-NVIDIA%20Volta-00E676?style=flat-square&labelColor=090C0F" alt="GPU: NVIDIA Volta" /></a>
<a href="#requirements"><img src="https://img.shields.io/badge/OS-Ubuntu%2022.04%2B-1E293B?style=flat-square&labelColor=090C0F" alt="OS: Ubuntu 22.04+" /></a>
<a href="#dev-fee"><img src="https://img.shields.io/badge/Dev%20Fee-1.0%25-1E293B?style=flat-square&labelColor=090C0F" alt="Dev fee: 1.0%" /></a>
<a href="https://discord.gg/rUVfTEQpRr"><img src="https://img.shields.io/badge/Discord-Support-5865F2?style=flat-square&labelColor=090C0F&logo=discord&logoColor=white" alt="Discord support" /></a>

[Quick Start](#quick-start) · [Benchmarks](#benchmarks) · [HiveOS](#hiveos) · [Dual Mining](#dual-mining) · [Options](#command-line-options) · [Troubleshooting](#troubleshooting) · [Dev Fee](#dev-fee) · [Security](#security)

</div>

The mining kernels are original clean-room work, and the release is signed and never packed, so you can [inspect it yourself](#security).

## Supported coins

| Coin | Algorithm (`-a`) | Tesla V100 (80 SM) | CMP 100-210 (68 SM) |
| :--- | :--- | ---: | ---: |
| Tenrai (TRAI) | `tenq` | **5.04 MH/s** | **4.82 MH/s** |
| Parallax (LAX) | `xhash` | **81.79 MH/s** | **79.79 MH/s**\* |
| Neural Engine Byte (NEB)† | `neb` | **582.63 MH/s** | **494.97 MH/s** |
| Quantus (QUAN) | `quantus` | **468.72 MH/s** | **398.08 MH/s** |
| Proxima (PROX) | `proxima` | **4.20 GH/s** | **3.55 GH/s** |
| Qubitcoin (QTC) | `qhash` | **1,748.87 MH/s** | **1,494.80 MH/s** |
| Cryptix (CPAY) | `cryptix_ox8` | **242.15 MH/s** | **207.22 MH/s** |
| MercaHash V2 (MCA) | `mca` | **12.70 kH/s** | **10.90 kH/s** |
| Compute Substrate (CSD) | `sha256d_csd` | **2.75 GH/s** | **2.35 GH/s** |

Measured at locked `1350 / 810 MHz` (`250 W` PL). Parallax (`xhash`) is measured at Epoch 85 (V100 Gate 3 live steady-state `81.79 MH/s`, `--bench 15`: `81.46 MH/s`; \* CMP 100-210 figures measured pre-Gate-3/4). Proxima (`proxima`) shows the aligned-504B rate. See [Benchmarks](#benchmarks) for power, efficiency, and test conditions.

† **NEB (`neb`):** Figures show trained mainnet selective screening (`22.75%`/`12.22%` `L=2`). In Eval-All (`--neb-no-skip`) mode, throughput is **11.79 MH/s** (V100) / **10.07 MH/s** (CMP 100-210); in worst-case/compact dense mode (`2,817 B` / `1,793 B`), throughput is **7.08–7.90 MH/s** (V100) / **6.17–6.75 MH/s** (CMP 100-210).

## Quick Start

**1. Download and extract**

```bash
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.2/loominer-1.0.2-linux-x86_64-sm70.tar.gz
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.2/SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS

tar -xzf loominer-1.0.2-linux-x86_64-sm70.tar.gz
cd loominer-1.0.2-linux-x86_64-sm70
```

The checksum catches a damaged download. To confirm the release came from us, also [verify the signature](#verify-the-release-signature).

**2. Check your GPUs**

```bash
./loominer --list-devices
./loominer -a tenq --self-test    # use the algorithm you plan to mine
```

**3. Start mining**

Pick your coin, then replace the pool address, wallet and worker name (`rig01`).

```bash
# Tenrai (TRAI): needs --pool and a stratum+tls:// address
./loominer -a tenq --pool -o stratum+tls://POOL_HOST:PORT -u trai1YOUR_ADDRESS.rig01

# Parallax (LAX)
./loominer -a xhash -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01

# Neural Engine Byte (NEB): requires mainnet neb-datasets.bin (read-only)
./loominer -a neb --neb-dataset /path/to/neb-datasets.bin -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01

# Quantus (QUAN)
./loominer -a quantus -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01

# Proxima (PROX): 64-character hex address
./loominer -a proxima -o stratum+ssl://POOL_HOST:PORT -u YOUR_64HEX_ADDRESS.rig01

# Qubitcoin (QTC)
./loominer -a qhash -o stratum+tcp://POOL_HOST:PORT -u YOUR_QTC_ADDRESS.rig01

# Cryptix (CPAY)
./loominer -a cryptix_ox8 -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01

# MercaHash V2 (MCA)
./loominer -a mca -o stratum+ssl://POOL_HOST:PORT -u YOUR_WALLET.rig01

# Compute Substrate (CSD)
./loominer -a sha256d_csd -o stratum+tcp://POOL_HOST:PORT -u YOUR_WALLET.rig01
```

Your pool decides whether to use `stratum+tcp://`, `stratum+ssl://`, or `stratum+tls://`. The pool password defaults to `x`; set another with `-p`. Startup wallet checks run automatically for all 9 algorithms (`--no-wallet-check` skips format checks, but never bypasses the `tenq --pool` 41-byte Bech32m payout guard).

<details>
<summary><strong>Choose GPUs, add a backup pool, set temperature limits</strong></summary>

```bash
./loominer -a mca \
  -d 0,1,2,3 \
  -o stratum+ssl://POOL_HOST:PORT -u YOUR_WALLET.rig01 -p x \
  -o stratum+tcp://BACKUP_HOST:PORT \
  --failover-retries 3 --failover-retry-sec 600 \
  --temp-stop 85 --temp-start 75
```

A backup pool uses the first pool's wallet and password unless you give it its own `-u` and `-p`.

</details>

<details>
<summary><strong>Pools with a private or self-signed certificate</strong></summary>

Give LooMiner the pool's CA certificate:

```bash
./loominer -a mca -o stratum+ssl://pool.local:8495 -u YOUR_WALLET.rig01 --tls-ca-file /etc/ssl/pool-ca.pem
```

> [!WARNING]
> `--tls-no-verify` turns certificate checks off. Anyone who can intercept your connection could then pose as the pool and take your hashrate. Use it only on a network you trust.

</details>

## Requirements

| | |
| :--- | :--- |
| **GPU** | NVIDIA Volta (`sm_70`): Tesla V100 (12, 16 or 32 GB), CMP 100-210, Quadro GV100, TITAN V |
| **OS** | Ubuntu 22.04 or a compatible x86_64 Linux with GLIBC 2.34 or newer |
| **NVIDIA driver** | 550.54.14 or newer recommended, 525.60.13 minimum |
| **GPU memory** | Tenrai uses about 4.6 GiB per GPU (`2 GiB+` epoch dataset + pre-build buffers); Parallax uses `~1.7 GiB` DAG + `8 MiB`/epoch; NEB needs the mainnet [`neb-datasets.bin`](https://github.com/SilasEigen/neb/releases/download/v1.2.0/neb-datasets.bin) file (`16.1 MiB`, read-only, SHA-256 `57e22a4b8aacecb2ebae62f76307ddccb04198ed5c4ba15c1dee90ca7a7c2174`) |

You don't need the CUDA toolkit or a separate OpenSSL. LooMiner targets NVIDIA `sm_70`–`sm_120` with Volta (`sm_70`) as the primary optimization focus (`v1.0.2` ships pure `sm_70` cubins with `0` PTX and `0` register spills). Other GPU generations are skipped with a warning; Turing through Blackwell (`sm_75`–`sm_120`) support is planned for `v1.1.0+`.

## Benchmarks

One GPU, locked at `1350 MHz` core and `810 MHz` HBM2 memory (`250 W` power limit). Power is steady-state NVML sensor telemetry.

| Algorithm | Tesla V100-PCIE-12GB (80 SM) | Power | CMP 100-210 (68 SM) | Power\* |
| :--- | ---: | ---: | ---: | ---: |
| `tenq` | **5.04 MH/s** | 172.0 W | **4.82 MH/s** | 165.3 W |
| `xhash` (Epoch 85) | **81.79 MH/s** | 151.9 W | **79.79 MH/s**† | 159.9 W |
| `neb` (mainnet screen) | **582.63 MH/s** | 159.1 W | **494.97 MH/s** | 147.9 W |
| `quantus` | **468.72 MH/s** | 170.7 W | **398.08 MH/s** | 155.0 W |
| `proxima` (aligned-504B) | **4.20 GH/s** | 138.9 W | **3.55 GH/s** | 127.3 W |
| `proxima` (ordinary-369B) | **3.01 GH/s** | 153.7 W | **2.51 GH/s** | 136.1 W |
| `qhash` | **1,748.87 MH/s** | 137.6 W | **1,494.80 MH/s** | 134.1 W |
| `cryptix_ox8` | **242.15 MH/s** | 128.1 W | **207.22 MH/s** | 124.1 W |
| `mca` | **12.70 kH/s** | 151.1 W | **10.90 kH/s** | 141.9 W |
| `sha256d_csd` | **2.75 GH/s** | 112.2 W | **2.35 GH/s** | 117.9 W |

\* **CMP 100-210 (`10de:1d84`) NVML power:** Power sensors on some CMP 100-210 cards and board revisions vary or read low. Use a wall meter for true rig-level efficiency.
† **Pre-Gate-3/4 CMP 100-210 measurement:** Existing CMP 100-210 `xhash` and dual-mining rows were measured pre-Gate-3/4 (production CMP cards were not paused for re-measurement).

Proxima runs at the faster aligned rate when the pool supports `proxima.aligned-tail.v1`. LooMiner negotiates this automatically.

To test your own card, run `./loominer -a tenq --bench 15`. Benchmarks need no pool and carry no dev fee.

<details>
<summary><strong>Full power, efficiency, kernel details and overclocked results</strong></summary>

All rows below are locked at **`1350 / 810 MHz` (`250 W` PL)** with `0` register spills (`LOCAL:0`). Tesla V100 and CMP 100-210 tables are strictly separated.

#### Tesla V100-PCIE-12GB (`80` SM)

| Algorithm / Profile | Hashrate | Power (NVML) | Efficiency | Kernel and notes |
| :--- | ---: | ---: | ---: | :--- |
| `tenq` (`TRAI`)† | **5.04 MH/s** | 172.0 W | 29.28 kH/s/W | `sm70-sass-hpb8` Step 4, `72` regs, `32,768 B` SMEM, `3 blks/SM`, `0` spills, `kTileHashes=8` `uint4` `STG/LDG.E.128`, `WHILE+IF` graph (`1.39%` CPU), `~4.6 GiB` VRAM, PQ-TLS `X25519MLKEM768` |
| `xhash` (`LAX`, Epoch 85) | **81.79 MH/s** | 151.9 W | 0.538 MH/s/W | Barrett32 + 11-SASS FNV1 `v0.cg`, Gate 3 blocking `done_ev` watcher + 2-slot solo pipe (`81.79 MH/s` live steady, `81.46 MH/s` `--bench 15`), `0` spills, `1.62%` CPU, `~1.7 GiB` DAG |
| `neb` (`mainnet` screening, `L=2`) | **582.63 MH/s** | 159.1 W | 3,661.49 kH/s/W | `neb_volta` 1-warp/nonce packed `int4`/`int8`/`int12` Slot-Split, `0` spills, `2.45%` CPU, `176.34 MiB` VRAM (`3.257 GH/s` raw) |
| `neb` (`mature` screening, `stress-2%`, `L=3`) | **1,754.68 MH/s** | 152.7 W | 11,490.14 kH/s/W | Selective screening (`1.756 GH/s` raw), `2.73%` CPU, `131.49 MiB` VRAM |
| `neb` (`mainnet` Eval-All, `--neb-no-skip`) | **11.79 MH/s** | 106.6 W | 110.62 kH/s/W | `11.7870 MH/s` median eff, `3.13%` CPU, `176.34 MiB` VRAM |
| `neb` (`dense` `1,793 B`, `0/0/0/0`) | **7.90 MH/s** | 163.6 W | 48.32 kH/s/W | `7.9036 MH/s` median eff, `2.29%` CPU, `51.13 MiB` VRAM |
| `neb` (`dense` `2,817 B`, `2/2/2/1`) | **7.08 MH/s** | 176.7 W | 40.09 kH/s/W | `7.0808 MH/s` median eff, `2.19%` CPU, `71.14 MiB` VRAM |
| `quantus` (`QUAN`) | **468.72 MH/s** | 170.7 W | 2.75 MH/s/W | Hand-scheduled `sm_70` SASS (`64` regs, `2,450` insns, `0` spills) |
| `proxima` (`PROX`, aligned-504B) | **4.20 GH/s** | 138.9 W | 30.21 MH/s/W | `proxima-blake2b-volta` (`psass.py` `Y=16` L0I lockstep), `0` spills, `proxima.aligned-tail.v1` |
| `proxima` (`PROX`, ordinary-369B) | **3.01 GH/s** | 153.7 W | 19.58 MH/s/W | `proxima-blake2b-volta` generic `K_XU=2`, `0` spills |
| `qhash` (`QTC`) | **1,748.87 MH/s** | 137.6 W | 12.71 MH/s/W | `qhash-fp32-volta`, rolled SHA-256 + `O(16)` SMEM trig LUT, `0` spills, exact FP64 CPU verify |
| `cryptix_ox8` (`CPAY`) | **242.15 MH/s** | 128.1 W | 1.89 MH/s/W | `optB2-reg-512t-1blk`, `104` regs, `1 blk/SM`, `0` spills |
| `mca` (`MCA`) | **12.70 kH/s** | 151.1 W | 84.0 H/s/W | `sm70-fused-k8-trig6`, `batch=960`, `0` spills |
| `sha256d_csd` (`CSD`) | **2.75 GH/s** | 112.2 W | 24.5 MH/s/W | `40` regs, `0` spills; live-pool verified & dual secondary |

#### NVIDIA CMP 100-210 (`68` SM)\* *(measured pre-Gate-3/4)*

| Algorithm / Profile | Hashrate | Power (NVML) | Efficiency | Kernel and notes |
| :--- | ---: | ---: | ---: | :--- |
| `tenq` (`TRAI`)† | **4.82 MH/s** | 165.3 W ext (`170.8 W` in-app) | 28.27 kH/s/W | `sm70-sass-hpb8` Step 4 (`4.8193 MH/s`), `72` regs, `3 blks/SM`, `0` spills, `2.02%` CPU |
| `xhash` (`LAX`, Epoch 85) | **79.79 MH/s** | 159.9 W ext | 0.499 MH/s/W | Same `sm_70` Barrett32 + 11-SASS FNV1 kernel, `0` spills, `1.70%` CPU |
| `neb` (`mainnet` screening, `L=2`) | **494.97 MH/s** | 147.9 W ext (`143.2 W` in-app) | 3,456.34 kH/s/W | Same `neb_volta` kernel (`2.768 GH/s` raw), `0` spills, `2.43%` CPU, `176.34 MiB` VRAM |
| `neb` (`mature` screening, `stress-2%`, `L=3`) | **1,495.62 MH/s** | 142.5 W ext (`138.2 W` in-app) | 10,813.82 kH/s/W | Selective screening (`1.496 GH/s` raw), `2.73%` CPU, `131.49 MiB` VRAM |
| `neb` (`mainnet` Eval-All, `--neb-no-skip`) | **10.07 MH/s** | 101.1 W ext (`98.5 W` in-app) | 102.26 kH/s/W | `10.0723 MH/s` median eff, `3.24%` CPU, `176.34 MiB` VRAM |
| `neb` (`dense` `1,793 B`, `0/0/0/0`) | **6.75 MH/s** | 152.5 W ext (`148.2 W` in-app) | 45.55 kH/s/W | `6.7504 MH/s` median eff, `2.31%` CPU, `51.13 MiB` VRAM |
| `neb` (`dense` `2,817 B`, `2/2/2/1`) | **6.17 MH/s** | 167.9 W ext (`162.8 W` in-app) | 37.87 kH/s/W | `6.1667 MH/s` median eff, `2.31%` CPU, `71.14 MiB` VRAM |
| `quantus` (`QUAN`) | **398.08 MH/s** | 155.0 W | 2.57 MH/s/W | Same `sm_70` SASS kernel (`64` regs, `0` spills) |
| `proxima` (`PROX`, aligned-504B) | **3.55 GH/s** | 127.3 W | 27.93 MH/s/W | Same `sm_70` SASS kernel (`0` spills) |
| `proxima` (`PROX`, ordinary-369B) | **2.51 GH/s** | 136.1 W | 18.44 MH/s/W | Same `sm_70` generic `K_XU=2` kernel (`0` spills) |
| `qhash` (`QTC`) | **1,494.80 MH/s** | 134.1 W | 11.15 MH/s/W | Same `sm_70` FP32 contracted kernel (`0` spills), exact FP64 CPU verify |
| `cryptix_ox8` (`CPAY`) | **207.22 MH/s** | 124.1 W | 1.67 MH/s/W | Same `sm_70` kernel (`104` regs, `1 blk/SM`, `0` spills) |
| `mca` (`MCA`) | **10.90 kH/s** | 141.9 W | 76.8 H/s/W | `sm70-fused-k8-trig6`, `batch=816`, `super_k=8`, `13056 MiB` scratchpad |
| `sha256d_csd` (`CSD`) | **2.35 GH/s** | 117.9 W | 19.95 MH/s/W | Same `sm_70` kernel (`40` regs, `0` spills) |

> \* **CMP 100-210 (`10de:1d84`) NVML Power:** Sensor telemetry varies or reads low across CMP 100-210 board revisions. NEB efficiency uses in-app NVML wattage; use a wall meter for rig-level efficiency.
>
> † **Tenrai (`tenq`) Separate Overclocked Reference Points (never mixed with `1350 / 810 MHz`):** Tesla V100: `5.20 MH/s` @ `1305 / 877 MHz`, `5.38 MH/s` @ `1350 / 904 MHz`; CMP 100-210: `4.94 MH/s` @ `1305 / 877 MHz`, `5.00 MH/s` @ `1350 / 877 MHz`, `5.10 MH/s` @ `1350 / 904 MHz`.

</details>

## HiveOS

`v1.0.2` ships a dedicated HiveOS custom-miner archive (`loominer-1.0.2_hiveos_sm70.tar.gz`) matching HiveOS's `custom-get` layout (`loominer/{loominer,h-manifest.conf,h-config.sh,h-run.sh,h-stats.sh,LICENSE,THIRD_PARTY_NOTICES}`). This layout is pending first live HiveOS rig confirmation; manual copy steps are kept below as a fallback. Your HiveOS image must meet the [requirements](#requirements) above.

**1. Create a flight sheet with a Custom miner**

| Field | Value |
| :--- | :--- |
| Miner name | `loominer` (`CUSTOM_VERSION=1.0.2`) |
| Installation URL | `https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.2/loominer-1.0.2_hiveos_sm70.tar.gz` |
| Hash algorithm | A LooMiner algorithm name, such as `tenq`, `xhash`, or `neb` |
| Wallet and worker template | `%WAL%.%WORKER_NAME%` |
| Pool URL | Full address, such as `stratum+tls://POOL_HOST:PORT` |
| Pass | `x` |
| Extra config arguments | Optional, such as `--temp-stop 80` (for `neb`, add `--neb-dataset /path/to/neb-datasets.bin`) |

For Tenrai (`tenq`), the HiveOS scripts add `--pool` for you. `h-run.sh` passes `--exit-on-gpu-error` by default for clean supervisor restarts on sticky CUDA errors after `>= 10m` clean mining (excluding bus/ECC faults). Hashrate, temperatures, fans and shares are reported to the HiveOS dashboard.

<details>
<summary><strong>Manual fallback install from the rig's shell</strong></summary>

```bash
cd /tmp
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.2/loominer-1.0.2_hiveos_sm70.tar.gz
tar -xzf loominer-1.0.2_hiveos_sm70.tar.gz
mkdir -p /hive/miners/custom
cp -a loominer /hive/miners/custom/loominer
```

</details>

## Dual Mining

Dual mining runs **8 supported pairs** (`xhash+{quantus,qhash,proxima,csd}` and `mca+{csd,quantus,qhash,proxima}`) on the same Volta GPU with repeatable `-o2` failover pools and `--dual-ratio auto`. Tenrai (`tenq`) and Neural Engine Byte (`neb`) are solo-only in `v1.0.2`.

```bash
./loominer -a xhash+quantus \
  -o stratum+tcp://XHASH_POOL:PORT -u LAX_WALLET.rig01 -p x \
  --o2 stratum+tcp://QUANTUS_POOL:PORT --u2 QUAN_WALLET.rig01 --p2 x \
  --o2 stratum+tcp://QUANTUS_BACKUP:PORT \
  --dual-ratio auto
```

`--dual-ratio auto` (recommended; default remains `32`) maximizes **combined hashrate** (`p/p_solo + s/s_solo`) against the true solo baseline, not profit — it does not know coin prices. Pass `--dual-max-primary-loss PCT` only if you want an optional hard cap on primary loss vs solo (disabled by default; `0.5..25.0`).

When the secondary pool goes down or trips its circuit breaker, **zero-drag Lane-1 auto-park** pauses Lane-1 dev-fee accrual and, on `xhash` pairs, performs a debounced switchback to full solo throughput until the secondary pool recovers.

#### Tesla V100-PCIE-12GB (`80` SM) — Locked `1350 / 810 MHz` (`250 W` PL)

Gate 4B `--dual-ratio auto` and `R=256` results use Gate 3 `xhash` (`81.79 MH/s` live steady) and fresh `mca` (`12.64 kH/s`) solo baselines. `mca+proxima` reaches `101.46%` on V100 (vs pre-Gate-3/4 CMP `99.81%`).

| Pair | Mode | Primary (Loss %) | Secondary | Combined Eff | Steady W | Host CPU |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| `xhash+quantus` | `auto` (`R=256`, Ep85) | `73.53 MH/s` (`-10.10%`) | `208.46 MH/s` | **134.37%** | — | — |
| `xhash+quantus` | `R=256` (Ep85) | `72.74 MH/s` (`-11.06%`) | `206.92 MH/s` | **133.08%** | — | — |
| `xhash+qhash` | `auto` (`R=256`, Ep85) | `60.22 MH/s` (`-26.37%`) | `867.11 MH/s` | **123.22%** | — | — |
| `xhash+qhash` | `R=256` (Ep85) | `59.59 MH/s` (`-27.14%`) | `867.93 MH/s` | **122.49%** | — | — |
| `xhash+proxima`‡ | `R=256` (Ep85) | `50.49 MH/s` (`-37.69%`) | `2,390.37 MH/s` | **120.61%** | `177.7 W` | `4.21%` |
| `xhash+csd`‡ | `R=256` (Ep85) | `59.75 MH/s` (`-26.26%`) | `1,191.85 MH/s` | **117.08%** | `169.6 W` | `4.01%` |
| `mca+csd`‡ | `R=256` | `12.17 kH/s` (`-4.12%`) | `225.15 MH/s` | **104.06%** | `165.0 W` | `3.57%` |
| `mca+quantus` | `auto` (`R=128`, `qp_scan_dual`) | `12.14 kH/s` (`-3.96%`) | `41.61 MH/s` | **104.90%** | — | — |
| `mca+quantus` | `R=256` (`qp_scan_dual`) | `12.05 kH/s` (`-4.68%`) | `40.35 MH/s` | **103.91%** | — | — |
| `mca+qhash` | `auto` (`R=256`) | `12.16 kH/s` (`-3.81%`) | `99.08 MH/s` | **101.86%** | — | — |
| `mca+qhash` | `R=256` | `12.07 kH/s` (`-4.52%`) | `101.24 MH/s` | **101.30%** | — | — |
| `mca+proxima` | `auto` (`R=128`) | `12.09 kH/s` (`-4.36%`) | `245.68 MH/s` | **101.46%** | — | — |
| `mca+proxima` | `R=256` | `12.04 kH/s` (`-4.76%`) | `251.60 MH/s` | **101.27%** | — | — |

#### NVIDIA CMP 100-210 (`68` SM)\* *(measured pre-Gate-3/4)* — Locked `1350 / 810 MHz` (`250 W` PL)

| Pair | Mode | Primary (Loss %) | Secondary | Combined Eff | Steady W (Ext NVML) | Host CPU |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| `xhash+quantus` | `R=256` (Ep85) | `65.63 MH/s` (`-17.75%`) | `174.94 MH/s` | **126.19%** | `198.8 W` (`200.7 W` in-app) | `5.34%`† |
| `xhash+qhash` | `R=256` (Ep85) | `51.68 MH/s` (`-35.23%`) | `788.48 MH/s` | **117.51%** | `174.4 W` | `4.13%` |
| `xhash+csd` | `R=256` (Ep85) | `53.95 MH/s` (`-32.39%`) | `1,078.92 MH/s` | **113.52%** | `167.1 W` | `4.29%` |
| `xhash+proxima` | `R=256` (Ep85) | `43.28 MH/s` (`-45.76%`) | `2,081.91 MH/s` | **112.82%** | `161.6 W` | `3.91%` |
| `mca+csd` | `R=256` | `10.42 kH/s` (`-4.36%`) | `185.57 MH/s` | **103.53%** | `143.3 W` (`144.2 W` in-app) | `3.81%` |
| `mca+quantus` | `R=256` (`qp_scan_dual`) | `10.23 kH/s` (`-6.11%`) | `36.99 MH/s` | **103.18%** | `150.4 W` (`148.7 W` in-app) | `4.29%` |
| `mca+qhash` | `R=256` (conservative) | `10.29 kH/s` (`-5.55%`) | `82.20 MH/s` | **99.94%** | `143.2 W` (`142.2 W` in-app) | `4.52%` |
| `mca+proxima` | `R=256` | `10.20 kH/s` (`-6.43%`) | `221.98 MH/s` | **99.81%** | `142.5 W` (`142.8 W` in-app) | `3.79%` |

\* **CMP 100-210 (`10de:1d84`) NVML power:** Sensor readings may vary or under-report across board revisions; use a wall meter for rig efficiency.
† Captured before the 68-SM `qp_scan_dual` batch floor fix (`0317699`).
‡ Measured pre-Gate-3/4 (live-trace `xhash+quantus` `R=256` also measured `72.68 MH/s` (`-11.14%`) + `208.83 MH/s` = `133.41%`). Active production CMP 100-210 cards were not paused for post-Gate-3/4 re-measurement.

## Command-line options

Run `./loominer --help` for the full list.

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `-a, --algo` | `NAME` | Algorithm: `mca` (default), `quantus`, `cryptix_ox8`, `tenq`, `proxima`, `qhash`, `xhash`, `neb`, `sha256d_csd` |
| `-o, --url` | `URL` | Pool URL (repeatable for failover; `stratum+tcp://`, `stratum+ssl://`, `stratum+tls://`) |
| `-u, --user` | `USER` | Pool username / `wallet.worker` (repeatable; inherits Pool 0 if omitted) |
| `-p, --pass` | `PASS` | Pool password (repeatable; default: `x`) |
| `-d, --devices` | `SPEC` | CUDA device indices (e.g. `0,1,2,3` or `all`; default: all `sm_70` GPUs) |
| `-b, --api-bind` | `SPEC` | HTTP JSON stats bind `[ADDR:]PORT` (default: `127.0.0.1:4068`; `0` disables) |
| `--list-devices` | — | List detected CUDA GPUs with PCI BDF and NVML telemetry |
| `--self-test` | — | Verify GPU vs CPU byte-exactness |
| `--bench` | `[SEC]` | Run standalone GPU benchmark (default: `20s`; `0%` dev fee) |
| `-V, --version` | — | Print version and exit |
| `-h, --help` | — | Show this help message and exit |

Algorithm names also accept these aliases: `mca` (`mercahash`, `mercatura`, `mercahash-v2`), `quantus` (`qpow`), `cryptix_ox8` (`cryptix`, `cpay`, `ox8`), `tenq` (`trai`, `tenrai`), `proxima` (`prox`), `qhash` (`qtc`), `xhash` (`lax`, `parallax`), `neb` (`nebhash`, `nebhash2`), `sha256d_csd` (`csd`, `sha256d`).

<details>
<summary><strong>Tenrai, NEB, TLS &amp; Failover Flags</strong></summary>

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `--pool` | — | Allow `pool_address` reward lock in Tenrai `mining.notify` (required for pool mining) |
| `--chain-id` | `HEX` | Override expected Tenrai `chain_id` (`96` hex chars; default: pinned mainnet) |
| `--neb-dataset` | `PATH` | Read-only path to NEB mainnet `neb-datasets.bin` |
| `--neb-bench-profile` | `P` | NEB bench profile: `dense` \| `mainnet` \| `mature` (default: `mainnet`) |
| `--neb-no-skip` | — | NEB force Evaluate-All mode (disable selective screening) |
| `--xhash-epoch` | `E` | Override epoch for `--algo xhash --bench` (default: `85`) |
| `--tls-no-verify` | — | Disable TLS certificate & hostname verification (for self-signed pools) |
| `--tls-ca-file` | `PATH` | Custom PEM CA certificate bundle for TLS verification |
| `--failover-retries` | `N` | Reconnect attempts before failing over to next pool (default: `3`) |
| `--failover-retry-sec` | `N` | Seconds between primary Pool 0 recovery probes (default: `600`) |
| `--max-consecutive-rejects` | `N` | Failover/backoff after `N` consecutive rejects (default: `10`; `0` disables) |
| `--job-timeout` | `SEC` | Failover after `SEC` without any valid server frame (default: `180`; `0` disables) |
| `--no-wallet-check` | — | Skip startup wallet address check (never bypasses `tenq --pool` 41-byte Bech32m check) |

</details>

<details>
<summary><strong>Dual-Mining Flags</strong></summary>

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `-a2, --a2, --dual-algo` | `NAME` | Secondary algorithm (or shorthand: `-a <primary>+<secondary>`) |
| `-o2, --o2, --url2, --dual-url` | `URL` | Secondary pool URL (repeatable for failover) |
| `-u2, --u2, --user2, --dual-user` | `USER` | Secondary pool username / `wallet.worker` (repeatable; inherits Pool 0) |
| `-p2, --p2, --pass2, --dual-pass` | `PASS` | Secondary pool password (repeatable; default: `x`) |
| `--tls-no-verify2` | — | Disable TLS cert/hostname verification for secondary lane |
| `--tls-ca-file2` | `PATH` | Custom PEM CA bundle for secondary lane |
| `--dual-ratio` | `SPEC` | Per-GPU dual intensity scale `0..256` or `auto` (`0` disables; default: `32`; recommended: `auto` — maximizes combined hashrate, not profit) |
| `--dual-max-primary-loss` | `PCT` | Optional max primary hashrate loss % vs solo for `--dual-ratio auto` (disabled by default; `0.5..25.0`) |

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
| `--exit-on-gpu-error` | — | Exit code `2` on sticky CUDA error after `>= 10m` clean mining (excludes bus/ECC faults) |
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

## Monitoring

LooMiner serves live stats as JSON on loopback only (`GET /` and `GET /summary`):

```bash
curl -s http://127.0.0.1:4068/summary
```

It reports per-GPU hashrate, shares, temperatures, power, clocks, NVML throttle reasons (`throttle_mask`, `throttle_reasons`), per-pool Stratum RTT (`pool_rtt_ms`, `pool_rtt_ewma_ms`), and auditable `dev_fee` counters (`target_pct`, `user_hash_sec`, `dev_fee_hash_sec`, `observed_fee_pct`, `windows_completed`, `grace_period_active`). Only the rig can reach it by default; use `-b` to change the port or `-b 0` to turn it off. See [API.md](API.md) for every field.

## Troubleshooting

| Problem | What to check |
| :--- | :--- |
| No GPU is used | Run `./loominer --list-devices`. Only Volta (`sm_70`) cards are supported in `v1.0.2`; others are skipped with a warning. |
| It won't start on an older Linux | Run `ldd --version`. LooMiner needs GLIBC 2.34 or newer. |
| CUDA or driver errors | Run `nvidia-smi` and update the driver if it is older than 550.54.14. |
| Tenrai won't mine on a pool | Use a `stratum+tls://` address and add `--pool`. The GPU needs about 4.6 GiB of free memory (`2 GiB+` dataset). |
| NEB won't start / dataset error | Pass `--neb-dataset /path/to/neb-datasets.bin` (read-only mainnet dataset, `16.1 MiB`: [`neb-datasets.bin`](https://github.com/SilasEigen/neb/releases/download/v1.2.0/neb-datasets.bin), SHA-256 `57e22a4b8aacecb2ebae62f76307ddccb04198ed5c4ba15c1dee90ca7a7c2174`) and verify file permissions and BLAKE3 integrity. |
| Startup wallet validation error | Verify the address format matches the selected coin. `--no-wallet-check` bypasses format checks only — it never bypasses the `tenq --pool` 41-byte Bech32m payout guard. |
| Dual-mining Lane-1 auto-park | If the secondary pool disconnects or trips `--max-consecutive-rejects` / `--job-timeout`, Lane-1 dev-fee accrual pauses and `xhash` pairs switch back to solo until recovery. Check backup `-o2` URLs. |
| Certificate error | Check that the host name matches the pool's certificate. For a private certificate, use `--tls-ca-file`. |
| A GPU keeps pausing | It reached a temperature limit: 85°C core or 79°C memory by default. It resumes at 75°C and 70°C. Improve cooling before raising the limits. |
| Rejected shares | Check the algorithm and wallet, then run `--self-test` for that algorithm. If you overclock, retest at stock clocks. |
| Low hashrate | Compare your clocks with the [benchmark](#benchmarks) clocks and run `--bench 15`. |

Still stuck? Ask in [Discord](https://discord.gg/rUVfTEQpRr) (`#support`) or [open an issue](https://github.com/HashSlingingSlasherNW/loominer/issues). Include your GPU, driver version, LooMiner version and command, with your wallet removed.

## Dev Fee

LooMiner mines for the developer 1% of the time, on all 9 algorithms.

- **Schedule:** 60 seconds in every 6,000 seconds of hashing, with ±10% timing jitter. The first 5 minutes (`300s`) are always yours.
- **Your pool stays connected:** the fee uses a second connection, and mining resumes on your latest job. If the dev pool can't be reached, LooMiner goes straight back to yours.
- **Dual mining is still 1%:** each coin pays 1% of its own time, and the two slots never overlap (50% stagger). If Lane-1 auto-parks, Lane-1 fee accrual pauses too.
- **Auditable counters:** `GET /summary` exposes `dev_fee` (`target_pct`, `user_hash_sec`, `dev_fee_hash_sec`, `observed_fee_pct`, `windows_completed`, `grace_period_active`), and `ar` leaves out dev-fee shares.
- **No fee on tests:** `--self-test`, `--bench`, `--cpu-self-test` and `--hash-header` never connect to a pool.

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
   Compare `ar[0]` and `dev_fee` from `curl -s http://127.0.0.1:4068/summary | jq '{ar, dev_fee}'` against your pool dashboard accepted-share total over 24h (`14` slices × `60s` = `840s / 86,400s` ≈ `0.97%` accounting for initial `300s` grace, converging to `1.00%` steady state).

</details>

## Security

- **Encrypted pools:** certificates are checked by default. Tenrai connections also use post-quantum TLS 1.3 (`X25519MLKEM768`, ALPN `tenrai-mining/1`, `TCC-0007`).
- **Checked shares:** every share found by a GPU is verified on the CPU before it is submitted.
- **No packers:** the binary is an unpacked, stripped ELF (`11` pure `sm_70` cubins, `0` PTX, `0` register spills `LOCAL:0`, statically linked OpenSSL `3.5.10`) with standard Linux hardening (`RELRO=Full`, `PIE`, `Canary`, `NX`, `FORTIFY`, `MAX_GLIBC=GLIBC_2.34`).
- **Private by default:** the stats API listens only on the rig (`127.0.0.1:4068`).

Report vulnerabilities privately as described in [SECURITY.md](SECURITY.md).

### Verify the release signature

Run this in the folder that holds `SHA256SUMS`:

```bash
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.2/SHA256SUMS.sig
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.2/allowed_signers

cut -d' ' -f3- allowed_signers | ssh-keygen -lf -
ssh-keygen -Y verify -f allowed_signers -I release@loominer -n loominer-release -s SHA256SUMS.sig < SHA256SUMS
```

The first `ssh-keygen` command must print this key fingerprint:

`SHA256:/uBWuDFnhL9tWn4sk/6uhzLLMLZzvmFbGDLHm20FZnA`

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

<details>
<summary><strong>How LooMiner works</strong></summary>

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

Kernels are precompiled for Volta, so there is no compile step at startup. GPU waits use blocking sync, which keeps host CPU use under 5% on a dual-core Celeron 877.

</details>

## License

LooMiner is distributed as a signed, closed-source binary. You may use and share unmodified official releases for personal or commercial mining. You may not modify or reverse engineer them, or remove the dev fee. See [LICENSE](LICENSE) for the full terms and [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES) for third-party components.

---

<div align="center">

<img src="assets/loominer-logo.png" width="72" alt="LooMiner logo" />

[Discord](https://discord.gg/rUVfTEQpRr) · [Issues](https://github.com/HashSlingingSlasherNW/loominer/issues) · [Changelog](CHANGELOG.md) · [API](API.md) · [Security](SECURITY.md) · [License](LICENSE) · [Third-Party Notices](THIRD_PARTY_NOTICES)

</div>
