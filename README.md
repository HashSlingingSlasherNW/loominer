<div align="center">

<img src="assets/loominer-banner.jpg" alt="LooMiner: hand-built CUDA kernels" width="100%" />

**A CUDA miner tuned for NVIDIA Volta. Ten algorithms, one binary, flat 1% dev fee.**<br />
Tesla V100 · CMP 100-210 · Quadro GV100 · TITAN V

<a href="https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.4"><img src="https://img.shields.io/badge/Release-v1.0.4-00E676?style=flat-square&labelColor=090C0F" alt="Release v1.0.4" /></a>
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
| Tenrai (TRAI) | `tenq` | **5.09 MH/s** | **4.89 MH/s** |
| Parallax (LAX) | `xhash` | **80.93 MH/s** | **79.60 MH/s** |
| Neural Engine Byte (NEB)† | `neb` | **969.78 MH/s** | **868.11 MH/s** |
| Quantus (QUAN) | `quantus` | **468.72 MH/s** | **399.65 MH/s** |
| z0 Network (Z0)‡ | `z0` | **468.20 MH/s** | **399.67 MH/s** |
| Proxima (PROX) | `proxima` | **4.20 GH/s** | **3.59 GH/s** |
| Qubitcoin (QTC) | `qhash` | **2.04 GH/s** | **1.74 GH/s** |
| Cryptix (CPAY) | `cryptix_ox8` | **258.28 MH/s** | **220.31 MH/s** |
| MercaHash V2 (MCA) | `mca` | **12.70 kH/s** | **10.90 kH/s** |
| Compute Substrate (CSD) | `sha256d_csd` | **3.19 GH/s** | **2.76 GH/s** |

Measured fresh on `v1.0.4` at locked `1350 / 810 MHz` (`250 W` PL, `SwPowerCap = 0`, V100 `+250/+0`, CMP `+300/+0`). Parallax (`xhash`) is measured at Epoch 85 (`--bench 15`). Proxima (`proxima`) shows the aligned-504B headline rate (ordinary-369B: **4.05 GH/s** V100 / **3.46 GH/s** CMP 100-210). See [Benchmarks](#benchmarks) for power, efficiency, and test conditions.

† **NEB (`neb`):** Headline figures show post-Block-30,420 **combined-ticket** mainnet selective screening (`969.78 MH/s` V100 / `868.11 MH/s` CMP 100-210, `4,012.49 MiB` / `~3.92 GiB` VRAM with up to 15% headroom, tunable via `--neb-table-gb`). Standalone per-model rates (`--neb-bench-slot kepler|tess|split|combined`): **Kepler (Slot 0)** **1.33 GH/s** (`1,329.69 MH/s`) V100 / **1.16 GH/s** (`1,158.26 MH/s`) CMP 100-210 (`184.78 MiB` VRAM); **TESS (Slot 1)** **3.27 GH/s** (`3,266.36 MH/s`) V100 / **2.88 GH/s** (`2,876.33 MH/s`) CMP 100-210 (`3,842.91 MiB` VRAM). Frozen mainnet model/sparsity tag: `M0=3050/13404 (22.75% L=2 1793B fmt=0/0/0/0) M1=866/7089 (12.22% L=3 2465B fmt=1/1/1/1) P_joint=0.2275`. In Eval-All (`--neb-no-skip`) mode, combined-ticket throughput is **12.52 MH/s** (V100) / **10.73 MH/s** (CMP 100-210); in dense (`1,793 B`) mode, throughput is **7.88–7.89 MH/s** (V100) / **6.74–6.75 MH/s** (CMP 100-210).

‡ **z0 Network (`z0`):** Supports TCP/TLS Stratum pools (such as InnovLab and miners.science); QUIC-only pools are deferred to a follow-up update.

## Quick Start

**1. Download and extract**

```bash
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/loominer-1.0.4-linux-x86_64-sm70.tar.gz
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS

tar -xzf loominer-1.0.4-linux-x86_64-sm70.tar.gz
cd loominer-1.0.4-linux-x86_64-sm70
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

# z0 Network (Z0): TCP/TLS Stratum pools
./loominer -a z0 -o stratum+tcp://POOL_HOST:PORT -u YOUR_Z0_ADDRESS.rig01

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

Your pool decides whether to use `stratum+tcp://`, `stratum+ssl://`, or `stratum+tls://`. The pool password defaults to `x`; set another with `-p`. Startup wallet checks run automatically for all 10 algorithms (`--no-wallet-check` skips format checks, but never bypasses the `tenq --pool` 41-byte Bech32m payout guard).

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

A backup pool uses the first pool's wallet and password unless you give it its own `-u` and `-p`. You can also load options from a JSON file with `--config miner.json` (command-line flags override the file); send `SIGHUP` to safely reload thermal limits, `--log-level`, `--status-interval`, and owned overclock settings without stopping mining.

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
| **GPU memory** | Tenrai uses about `4.6 GiB` per GPU (`2 GiB+` epoch dataset + pre-build buffers); NEB uses `~3.92 GiB` (`4,012.49 MiB`, reserving up to 15% headroom on default sync `k=3` digest tables; `184.78 MiB` Kepler Slot 0, `3,842.91 MiB` TESS Slot 1; cap with `--neb-table-gb GB`, `0` disables `k=3`) and needs the mainnet [`neb-datasets.bin`](https://github.com/SilasEigen/neb/releases/download/v1.2.0/neb-datasets.bin) file (`16.1 MiB`, read-only, SHA-256 `57e22a4b8aacecb2ebae62f76307ddccb04198ed5c4ba15c1dee90ca7a7c2174`); Parallax uses `~1.7 GiB` DAG + `8 MiB`/epoch |

You don't need the CUDA toolkit or a separate OpenSSL. LooMiner targets NVIDIA `sm_70`–`sm_120` with Volta (`sm_70`) as the primary optimization focus (`v1.0.4` ships `11` pure `sm_70` cubins with `0` PTX and `0` register spills). Other GPU generations are skipped with a warning; Turing through Blackwell (`sm_75`–`sm_120`) support is planned for `v1.1.0+`.

## Benchmarks

One GPU, locked at `1350 MHz` core and `810 MHz` HBM2 memory (`250 W` power limit, `SwPowerCap = 0`; Tesla V100 `80` SM `+250/+0`, CMP 100-210 `68` SM `+300/+0`). Canonical power is in-app energy-counter/NVML sensor telemetry (`IN_W`; see expanded table for external NVML readings).

| Algorithm | Tesla V100-PCIE-12GB (80 SM) | Power | CMP 100-210 (68 SM) | Power\* |
| :--- | ---: | ---: | ---: | ---: |
| `tenq` | **5.09 MH/s** | 179.8 W | **4.89 MH/s** | 171.4 W |
| `xhash` (Epoch 85) | **80.93 MH/s** | 165.9 W | **79.60 MH/s** | 166.8 W |
| `neb` (Kepler, Slot 0)† | **1.33 GH/s** | 178.3 W | **1.16 GH/s** | 156.8 W |
| `neb` (TESS, Slot 1)† | **3.27 GH/s** | 200.0 W | **2.88 GH/s** | 178.5 W |
| `neb` (mainnet screen, combined)† | **969.78 MH/s** | 189.6 W | **868.11 MH/s** | 169.3 W |
| `quantus` | **468.72 MH/s** | 181.4 W | **399.65 MH/s** | 158.7 W |
| `z0` | **468.20 MH/s** | 180.2 W | **399.67 MH/s** | 158.8 W |
| `proxima` (aligned-504B) | **4.20 GH/s** | 148.6 W | **3.59 GH/s** | 127.7 W |
| `proxima` (ordinary-369B) | **4.05 GH/s** | 157.9 W | **3.46 GH/s** | 135.4 W |
| `qhash` | **2.04 GH/s** | 178.3 W | **1.74 GH/s** | 157.4 W |
| `cryptix_ox8` | **258.28 MH/s** | 144.8 W | **220.31 MH/s** | 128.3 W |
| `mca` | **12.70 kH/s** | 162.0 W | **10.90 kH/s** | 142.1 W |
| `sha256d_csd` | **3.19 GH/s** | 164.4 W | **2.76 GH/s** | 144.3 W |

\* **CMP 100-210 (`10de:1d84`) NVML power:** Power sensors on some CMP 100-210 cards and board revisions vary or read low. Use a wall meter for true rig-level efficiency.
† **NEB (`neb`):** Per-model rates measured via `--neb-bench-slot split|combined` under frozen model/sparsity tag `M0=3050/13404 (22.75% L=2 1793B fmt=0/0/0/0) M1=866/7089 (12.22% L=3 2465B fmt=1/1/1/1) P_joint=0.2275` (`4,012.49 MiB` / `~3.92 GiB` combined VRAM; `184.78 MiB` Kepler Slot 0, `3,842.91 MiB` TESS Slot 1).

Proxima runs at the faster aligned rate when the pool supports `proxima.aligned-tail.v1`. LooMiner negotiates this automatically.

To test your own card, run `./loominer -a tenq --bench 15`. Benchmarks need no pool and carry no dev fee.

<details>
<summary><strong>Full power, efficiency, kernel details and overclocked results</strong></summary>

All rows below are locked at **`1350 / 810 MHz` (`250 W` PL, `SwPowerCap = 0`)** with `0` register spills (`LOCAL:0`). Tesla V100 (`80` SM, `+250/+0`) and CMP 100-210 (`68` SM, `+300/+0`) tables are strictly separated.

#### Tesla V100-PCIE-12GB (`80` SM, `+250/+0`)

| Algorithm / Profile | Hashrate | Power (in-app / ext NVML) | Efficiency | Kernel and notes |
| :--- | ---: | ---: | ---: | :--- |
| `tenq` (`TRAI`)† | **5.09 MH/s** | 179.8 W / 152.5 W | 28.32 kH/s/W | `sm70-sass-hpb8`, `72` regs, `32,768 B` SMEM, `3 blks/SM`, `0` spills, `2.23%` CPU, `~4.6 GiB` VRAM, PQ-TLS `X25519MLKEM768` |
| `xhash` (`LAX`, Epoch 85) | **80.93 MH/s** | 165.9 W / 140.9 W | 0.49 MH/s/W | Barrett32 + 11-SASS FNV1 `v0.cg`, `done_ev` watcher + 2-slot solo pipe, `0` spills, `2.70%` CPU, `~1.7 GiB` DAG |
| `neb` (`mainnet`, Kepler Slot 0, `K=1`)‡ | **1,329.69 MH/s** | 178.3 W / 147.5 W | 7,457.60 kH/s/W | `neb_volta`, `5.1316 GH/s` raw, `184.78 MiB` VRAM, `0` spills, `3.61%` CPU |
| `neb` (`mainnet`, TESS Slot 1, `K=1`)‡ | **3,266.36 MH/s** | 200.0 W / 163.0 W | 16,331.81 kH/s/W | `neb_volta`, `3.7209 GH/s` raw, `3,842.91 MiB` VRAM, `0` spills, `4.49%` CPU |
| `neb` (`mainnet` screening, combined, `L=2/3`)‡ | **969.78 MH/s** | 189.6 W / 157.0 W | 5,114.88 kH/s/W | `neb_volta`, sync `k=3` (`4,012.49 MiB` VRAM, `4.2634 GH/s` raw), `0` spills, `3.59%` CPU |
| `neb` (`mature` screening, `stress-2%`, `L=3/3`) | **2,433.11 MH/s** | 182.4 W / 175.8 W | 13,339.45 kH/s/W | Selective screening (`2.4343 GH/s` raw), `4.09%` CPU, `148.91 MiB` VRAM |
| `neb` (`mainnet` Eval-All, `--neb-no-skip`) | **12.52 MH/s** | 113.7 W / 111.2 W | 110.12 kH/s/W | `12.5211 MH/s` median eff, `4.07%` CPU, `4,012.49 MiB` VRAM |
| `neb` (`mature` Eval-All, `stress-2%`, `--neb-no-skip`) | **1,024.12 MH/s** | 101.6 W / 99.1 W | 10,079.95 kH/s/W | Synthetic stress fixture (`slow` fallback path, `42.29%` CPU), `148.91 MiB` VRAM |
| `neb` (`dense`, `1,793 B`, `0/0/0/0`) | **7.88 MH/s** | 172.0 W / 170.2 W | 45.82 kH/s/W | `7.8812 MH/s` median eff, `3.31%` CPU, `56.50 MiB` VRAM |
| `neb` (`dense` int8-conv fixture, `1,793 B`) | **7.89 MH/s** | 140.4 W / 140.5 W | 56.19 kH/s/W | `7.8893 MH/s` median eff, `3.32%` CPU, `56.50 MiB` VRAM |
| `quantus` (`QUAN`) | **468.72 MH/s** | 181.4 W / 181.5 W | 2.58 MH/s/W | `quantus-qpow-volta`, `64` regs, `0` spills, `2.86%` CPU |
| `z0` (`Z0`) | **468.20 MH/s** | 180.2 W / 180.2 W | 2.60 MH/s/W | Reuses `quantus-qpow-volta` (`64` regs, `0` spills, `2.90%` CPU), TCP/TLS Stratum |
| `proxima` (`PROX`, aligned-504B) | **4,203.20 MH/s** | 148.6 W / 151.9 W | 28.29 MH/s/W | `proxima-blake2b-volta` (`proxima.aligned-tail.v1`), `0` spills, `2.49%` CPU |
| `proxima` (`PROX`, ordinary-369B) | **4,054.80 MH/s** | 157.9 W / 151.9 W | 25.68 MH/s/W | `proxima-blake2b-volta` reworked `sm_70` kernel, `0` spills, `2.50%` CPU |
| `qhash` (`QTC`) | **2,036.96 MH/s** | 178.3 W / 172.9 W | 11.42 MH/s/W | `qhash-fp32-volta`, `0` spills, `2.74%` CPU, exact FP64 CPU verify |
| `cryptix_ox8` (`CPAY`) | **258.28 MH/s** | 144.8 W / 145.2 W | 1.78 MH/s/W | `ox8-640t-96reg`, `0` spills, `2.48%` CPU |
| `mca` (`MCA`) | **12.70 kH/s** | 162.0 W / 162.7 W | 78.4 H/s/W | `sm70-fused-k8-trig6`, `batch=960`, `0` spills |
| `sha256d_csd` (`CSD`) | **3,193.15 MH/s** | 164.4 W / 164.8 W | 19.42 MH/s/W | Reworked `sm_70` kernel, `0` spills, `2.54%` CPU; live-pool & dual secondary |

#### NVIDIA CMP 100-210 (`68` SM, `+300/+0`)\*

| Algorithm / Profile | Hashrate | Power (in-app / ext NVML) | Efficiency | Kernel and notes |
| :--- | ---: | ---: | ---: | :--- |
| `tenq` (`TRAI`)† | **4.89 MH/s** | 171.4 W / 142.8 W | 28.52 kH/s/W | `sm70-sass-hpb8`, `72` regs, `3 blks/SM`, `0` spills, `2.26%` CPU |
| `xhash` (`LAX`, Epoch 85) | **79.60 MH/s** | 166.8 W / 144.5 W | 0.48 MH/s/W | Same `sm_70` Barrett32 + 11-SASS FNV1 kernel, `0` spills, `2.73%` CPU |
| `neb` (`mainnet`, Kepler Slot 0, `K=1`)‡ | **1,158.26 MH/s** | 156.8 W / 130.2 W | 7,386.86 kH/s/W | Same `neb_volta` kernel (`4.4700 GH/s` raw), `184.78 MiB` VRAM, `0` spills, `3.51%` CPU |
| `neb` (`mainnet`, TESS Slot 1, `K=1`)‡ | **2,876.33 MH/s** | 178.5 W / 144.5 W | 16,113.87 kH/s/W | Same `neb_volta` kernel (`3.2766 GH/s` raw), `3,842.91 MiB` VRAM, `0` spills, `4.71%` CPU |
| `neb` (`mainnet` screening, combined, `L=2/3`)‡ | **868.11 MH/s** | 169.3 W / 137.5 W | 5,127.66 kH/s/W | Same `neb_volta` kernel (`3.8165 GH/s` raw), sync `k=3` (`4,012.49 MiB` VRAM), `0` spills, `3.54%` CPU |
| `neb` (`mature` screening, `stress-2%`, `L=3/3`) | **2,068.91 MH/s** | 158.0 W / 152.6 W | 13,094.37 kH/s/W | Selective screening (`2.0699 GH/s` raw), `3.80%` CPU, `148.91 MiB` VRAM |
| `neb` (`mainnet` Eval-All, `--neb-no-skip`) | **10.73 MH/s** | 100.8 W / 97.9 W | 106.48 kH/s/W | `10.7330 MH/s` median eff, `3.97%` CPU, `4,012.49 MiB` VRAM |
| `neb` (`mature` Eval-All, `stress-2%`, `--neb-no-skip`) | **939.18 MH/s** | 94.4 W / 90.5 W | 9,948.98 kH/s/W | Synthetic stress fixture (`slow` fallback path, `38.45%` CPU), `148.91 MiB` VRAM |
| `neb` (`dense`, `1,793 B`, `0/0/0/0`) | **6.74 MH/s** | 152.7 W / 152.2 W | 44.14 kH/s/W | `6.7401 MH/s` median eff, `3.13%` CPU, `56.50 MiB` VRAM |
| `neb` (`dense` int8-conv fixture, `1,793 B`) | **6.75 MH/s** | 125.4 W / 125.4 W | 53.82 kH/s/W | `6.7487 MH/s` median eff, `3.13%` CPU, `56.50 MiB` VRAM |
| `quantus` (`QUAN`) | **399.65 MH/s** | 158.7 W / 158.5 W | 2.52 MH/s/W | Same `sm_70` kernel (`64` regs, `0` spills, `2.68%` CPU) |
| `z0` (`Z0`) | **399.67 MH/s** | 158.8 W / 158.8 W | 2.52 MH/s/W | Reuses `quantus-qpow-volta` (`64` regs, `0` spills, `2.67%` CPU), TCP/TLS Stratum |
| `proxima` (`PROX`, aligned-504B) | **3,591.40 MH/s** | 127.7 W / 130.6 W | 28.12 MH/s/W | Same `sm_70` kernel (`0` spills, `2.56%` CPU) |
| `proxima` (`PROX`, ordinary-369B) | **3,455.20 MH/s** | 135.4 W / 130.6 W | 25.52 MH/s/W | Same reworked `sm_70` kernel (`0` spills, `2.43%` CPU) |
| `qhash` (`QTC`) | **1,743.40 MH/s** | 157.4 W / 151.8 W | 11.08 MH/s/W | Same `sm_70` FP32 contracted kernel (`0` spills, `2.65%` CPU), exact FP64 CPU verify |
| `cryptix_ox8` (`CPAY`) | **220.31 MH/s** | 128.3 W / 128.3 W | 1.72 MH/s/W | Same `sm_70` kernel (`0` spills, `2.46%` CPU) |
| `mca` (`MCA`) | **10.90 kH/s** | 142.1 W / 138.7 W | 76.7 H/s/W | `sm70-fused-k8-trig6`, `batch=816`, `super_k=8`, `13,056 MiB` scratchpad |
| `sha256d_csd` (`CSD`) | **2,760.71 MH/s** | 144.3 W / 144.1 W | 19.13 MH/s/W | Same reworked `sm_70` kernel (`0` spills, `2.47%` CPU) |

> \* **CMP 100-210 (`10de:1d84`) NVML Power:** Sensor telemetry varies or reads low across CMP 100-210 board revisions. Efficiency uses in-app energy-counter/NVML wattage; use a wall meter for rig-level efficiency.
>
> † **Tenrai (`tenq`) Separate Overclocked Reference Points (never mixed with `1350 / 810 MHz`):** Tesla V100: `5.20 MH/s` @ `1305 / 877 MHz`, `5.38 MH/s` @ `1350 / 904 MHz`; CMP 100-210: `4.94 MH/s` @ `1305 / 877 MHz`, `5.00 MH/s` @ `1350 / 877 MHz`, `5.10 MH/s` @ `1350 / 904 MHz`.
>
> ‡ **NEB Frozen Model / Sparsity Tag:** Mainnet profile uses `M0=3050/13404 (22.75% L=2 1793B fmt=0/0/0/0) M1=866/7089 (12.22% L=3 2465B fmt=1/1/1/1) P_joint=0.2275`, `ds=15.34 MiB`, `tbl+dig+mid=3997.15 MiB` (`4,012.49 MiB` / `~3.92 GiB` combined; `184.78 MiB` Kepler Slot 0, `3,842.91 MiB` TESS Slot 1). Measured per model via `--neb-bench-slot kepler|tess|split|combined`.
>
> **Tenrai Node Note:** The official Tenrai core node repository (if separate) may be private or inaccessible; `tenq` derives strictly from public `Tenrai-Technologies-Official/*` specifications and test vectors.

</details>

## HiveOS

`v1.0.4` ships a dedicated HiveOS custom-miner archive (`loominer-1.0.4_hiveos_sm70.tar.gz`) matching HiveOS's `custom-get` layout (`loominer/{loominer,h-manifest.conf,h-config.sh,h-run.sh,h-stats.sh,LICENSE,THIRD_PARTY_NOTICES}`). Your HiveOS image must meet the [requirements](#requirements) above.

**1. Create a flight sheet with a Custom miner**

| Field | Value |
| :--- | :--- |
| Miner name | `loominer` (`CUSTOM_VERSION=1.0.4`) |
| Installation URL | `https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/loominer-1.0.4_hiveos_sm70.tar.gz` |
| Hash algorithm | A LooMiner algorithm name, such as `tenq`, `xhash`, `z0`, or `neb` |
| Wallet and worker template | `%WAL%.%WORKER_NAME%` |
| Pool URL | Full address, such as `stratum+tls://POOL_HOST:PORT` |
| Pass | `x` |
| Extra config arguments | Optional, such as `--temp-stop 80` (for `neb`, add `--neb-dataset /path/to/neb-datasets.bin`) |

For Tenrai (`tenq`), the HiveOS scripts add `--pool` for you. `h-run.sh` passes `--exit-on-gpu-error` by default for clean supervisor restarts on sticky CUDA errors after `>= 10m` clean mining (excluding bus/ECC faults). `h-config.sh` and `h-stats.sh` follow `-b`/`--api-bind` (or `api_bind` in `--config`) in Extra config arguments automatically, as well as `CUSTOM_API_PORT` in `h-manifest.conf`.

<details>
<summary><strong>Manual fallback install from the rig's shell</strong></summary>

```bash
cd /tmp
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/loominer-1.0.4_hiveos_sm70.tar.gz
tar -xzf loominer-1.0.4_hiveos_sm70.tar.gz
mkdir -p /hive/miners/custom
cp -a loominer /hive/miners/custom/loominer
```

</details>

## Dual Mining

Dual mining runs **10 supported pairs** (`xhash+{quantus,z0,qhash,proxima,csd}` and `mca+{csd,quantus,z0,qhash,proxima}`) on the same Volta GPU with repeatable `-o2` failover pools and `--dual-ratio auto`. Tenrai (`tenq`) and Neural Engine Byte (`neb`) are solo-only in `v1.0.4`.

```bash
./loominer -a xhash+quantus \
  -o stratum+tcp://XHASH_POOL:PORT -u LAX_WALLET.rig01 -p x \
  --o2 stratum+tcp://QUANTUS_POOL:PORT --u2 QUAN_WALLET.rig01 --p2 x \
  --o2 stratum+tcp://QUANTUS_BACKUP:PORT \
  --dual-ratio auto
```

`--dual-ratio auto` (recommended; default remains `32`) maximizes **combined hashrate** (`p/p_solo + s/s_solo`) against the true solo baseline, not profit — it does not know coin prices. Results are cached persistently per GPU, clock, driver and version (`--re-tune` forces a fresh sweep; `--no-tune-cache` and `--tune-cache-path` disable or relocate the cache). Pass `--dual-max-primary-loss PCT` only if you want an optional hard cap on primary loss vs solo (disabled by default; `0.5..25.0`).

When the secondary pool goes down or trips its circuit breaker, **zero-drag Lane-1 auto-park** pauses Lane-1 dev-fee accrual and, on `xhash` pairs, performs a debounced switchback to full solo throughput until the secondary pool recovers.

#### Tesla V100-PCIE-12GB (`80` SM, `+250/+0`) — Locked `1350 / 810 MHz` (`250 W` PL)

| Pair | Mode | Primary (Loss %) | Secondary | Combined Eff | Steady W (in-app / ext) | Host CPU |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| `xhash+quantus` | `auto` (`R=256`, Ep85) | `73.19 MH/s` (`-9.32%`) | `212.49 MH/s` | **135.91%** | `215.1 W` / `200.3 W` | `5.29%` |
| `xhash+z0`† | `auto` (`R=256`, Ep85, cool) | `73.24 MH/s` (`-9.50%`) | `210.04 MH/s` | **135.40%** | `213.9 W` / `201.3 W` | `5.23%` |
| `xhash+qhash`† | `auto` (`R=64`, Ep85, cool) | `69.80 MH/s` (`-13.75%`) | `781.77 MH/s` | **124.98%** | `201.1 W` / `187.8 W` | `4.40%` |
| `xhash+csd` | `auto` (`R=128`, Ep85) | `69.81 MH/s` (`-15.51%`) | `1,150.00 MH/s` | **120.98%** | `195.3 W` / `183.4 W` | `4.42%` |
| `xhash+proxima` | `auto` (`R=256`, Ep85) | `53.39 MH/s` (`-34.89%`) | `2,250.00 MH/s` | **118.89%** | `183.1 W` / `174.4 W` | `5.44%` |
| `mca+z0` | `auto` (`R=256`) | `12.13 kH/s` (`-3.81%`) | `38.64 MH/s` | **104.66%** | `168.7 W` / `168.0 W` | `4.08%` |
| `mca+csd` | `auto` (`R=256`) | `12.30 kH/s` (`-2.81%`) | `230.68 MH/s` | **104.41%** | `166.8 W` / `164.8 W` | `3.75%` |
| `mca+quantus` | `auto` (`R=128`) | `12.12 kH/s` (`-4.58%`) | `39.11 MH/s` | **103.91%** | `168.6 W` / `167.2 W` | `4.07%` |
| `mca+proxima` | `auto` (`R=128`) | `12.12 kH/s` (`-3.76%`) | `237.34 MH/s` | **102.17%** | `162.9 W` / `163.5 W` | `4.28%` |
| `mca+qhash` | `auto` (`R=128`) | `12.34 kH/s` (`-2.20%`) | `79.99 MH/s` | **100.97%** | `164.2 W` / `163.5 W` | `4.15%` |

#### NVIDIA CMP 100-210 (`68` SM, `+300/+0`)\* — Locked `1350 / 810 MHz` (`250 W` PL)

| Pair | Mode | Primary (Loss %) | Secondary | Combined Eff | Steady W (in-app / ext) | Host CPU |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| `xhash+quantus` | `auto` (`R=64`, Ep85) | `69.27 MH/s` (`-13.53%`) | `173.05 MH/s` | **130.35%** | `200.8 W` / `190.0 W` | `5.52%` |
| `xhash+z0` | `auto` (`R=128`, Ep85) | `69.51 MH/s` (`-14.09%`) | `172.47 MH/s` | **129.50%** | `200.6 W` / `190.2 W` | `5.45%` |
| `xhash+csd` | `auto` (`R=128`, Ep85) | `65.86 MH/s` (`-18.12%`) | `953.80 MH/s` | **117.25%** | `185.3 W` / `176.7 W` | `4.62%` |
| `xhash+qhash`‡ | `auto` (`R=64`, Ep85) | `58.90 MH/s` (`-25.66%`) | `684.77 MH/s` | **113.89%** | `184.5 W` / `175.9 W` | `4.21%` |
| `xhash+proxima` | `auto` (`R=256`, Ep85) | `47.45 MH/s` (`-41.23%`) | `1,930.00 MH/s` | **112.98%** | `174.6 W` / `166.1 W` | `5.59%` |
| `mca+z0` | `auto` (`R=256`) | `10.30 kH/s` (`-4.99%`) | `36.42 MH/s` | **104.28%** | `147.1 W` / `145.0 W` | `4.11%` |
| `mca+csd`‡ | `auto` (`R=128`) | `10.52 kH/s` (`-3.34%`) | `192.55 MH/s` | **104.06%** | `143.7 W` / `143.0 W` | `3.77%` |
| `mca+quantus` | `auto` (`R=256`) | `10.31 kH/s` (`-5.76%`) | `36.09 MH/s` | **103.59%** | `145.0 W` / `143.3 W` | `4.11%` |
| `mca+qhash` | `auto` (`R=256`) | `10.45 kH/s` (`-3.43%`) | `90.82 MH/s` | **101.13%** | `141.8 W` / `140.6 W` | `4.21%` |
| `mca+proxima` | `auto` (`R=256`) | `10.27 kH/s` (`-4.99%`) | `215.75 MH/s` | **101.06%** | `142.1 W` / `141.6 W` | `4.13%` |

\* **CMP 100-210 (`10de:1d84`) NVML power:** Sensor readings may vary or under-report across board revisions; use a wall meter for rig efficiency.
† **V100 cool re-check medians:** `3×55s`, `SwPowerCap = 0`, `XID = 0`; initial warm sweep recorded transient `SwPowerCap = 1` on `xhash+qhash` (`123.79%`, `211.8 W`) and `3` on `xhash+z0` (`136.11%`, `218.3 W`).
‡ **Faster `v1.0.4` solo denominators:** Combined % uses the faster `v1.0.4` `qhash` (`+16.59%` CMP) and `sha256d_csd` (`+15.60%` CMP) solo baselines, so don't compare combined % directly against prior releases.

## Command-line options

Run `./loominer --help` for the full list.

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `-a, --algo` | `NAME` | Algorithm: `mca` (default), `quantus`, `z0`, `cryptix_ox8`, `tenq`, `proxima`, `qhash`, `xhash`, `neb`, `sha256d_csd` |
| `-o, --url` | `URL` | Pool URL (repeatable for failover; `stratum+tcp://`, `stratum+ssl://`, `stratum+tls://`) |
| `-u, --user` | `USER` | Pool username / `wallet.worker` (repeatable; inherits Pool 0 if omitted) |
| `-p, --pass` | `PASS` | Pool password (repeatable; default: `x`) |
| `-d, --devices` | `SPEC` | CUDA device indices (e.g. `0,1,2,3` or `all`; default: all `sm_70` GPUs) |
| `--config` | `PATH` | Load JSON configuration file (CLI flags override config; `SIGHUP` safe reload) |
| `-b, --api-bind` | `SPEC` | HTTP JSON/Prometheus stats bind `[ADDR:]PORT` (default: `127.0.0.1:4068`; `0` disables) |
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
| `--neb-bench-slot` | `S` | NEB bench mode: `combined` \| `kepler` \| `tess` \| `split` (default: `combined`) |
| `--neb-no-skip` | — | NEB force Evaluate-All mode (disable selective screening) |
| `--neb-table-gb` | `GB` | NEB sync `k=3` digest-table VRAM cap in GiB (`0` disables, default: `auto`) |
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
| `--re-tune` | — | Ignore cached `--dual-ratio auto` result and re-run sweep |
| `--no-tune-cache` | — | Disable loading and saving `tune_cache.json` |
| `--tune-cache-path` | `PATH` | Override persistent auto-tune cache file path |

</details>

<details>
<summary><strong>Volta GPU Tuning, Overclocking &amp; Thermal Guard Flags</strong></summary>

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
| `--lock-cclock` | `SPEC` | Lock GPU core clock MHz (scalar or comma list with `*` skip; opt-in, requires root) |
| `--lock-mclock` | `SPEC` | Lock memory clock MHz (rejected on Volta `sm_70` HBM2; use `--mclock` for offset) |
| `--cclock` | `SPEC` | Core clock VF offset MHz (scalar or comma list with `*` skip; opt-in, requires root) |
| `--mclock` | `SPEC` | Memory clock offset MHz (scalar or comma list with `*` skip; opt-in, requires root) |
| `--pl` | `SPEC` | Power limit in watts (scalar or comma list with `*` skip; opt-in, requires root) |
| `--oc-dry-run` | — | Probe and validate OC flags without mutating NVML state |
| `--oc-no-reset` | — | Keep owned OC settings on cool exit (overridden by thermal Safe Floor) |
| `--oc-allow-unsafe` | — | Override Volta Vcore-cliff guard (VBIOS bounds still enforced) |
| `--no-blocking-sync` | — | Spin-wait for kernels (`quantus`): lower latency, one busy CPU core |
| `--exit-on-gpu-error` | — | Exit code `2` on sticky CUDA error after `>= 10m` clean mining (excludes bus/ECC faults) |
| `--no-cpu` | — | Accepted compatibility flag (GPU-only miner) |

</details>

<details>
<summary><strong>Display &amp; Advanced Diagnostics Flags</strong></summary>

| Flag | Argument | Description |
| :--- | :--- | :--- |
| `--log-level` | `LEVEL` | Log verbosity: `quiet` \| `normal` \| `info` \| `debug` (default: `normal`) |
| `--color` | — | Force ANSI 16-color output even when piped |
| `--no-color` | — | Disable ANSI color output |
| `--no-banner` | — | Skip startup ASCII banner |
| `--status-interval` | `SEC` | Periodic status table interval in seconds (default: `15`; `5..300`) |
| `--cpu-self-test` | — | Verify 7/7 CPU reference MercaHash V2 vectors |
| `--hash-header` | `HEX` | Compute CPU digest for an 80-byte hex block header |

</details>

## Monitoring

LooMiner serves live stats on loopback only as JSON (`GET /` and `GET /summary`) and Prometheus text exposition (`GET /metrics`):

```bash
curl -s http://127.0.0.1:4068/summary
curl -s http://127.0.0.1:4068/metrics
```

It reports per-GPU hashrate, shares, temperatures, power, clocks, overclock state (`oc_managed`, `oc_status`, `core_offset_mhz`, `mem_offset_mhz`, `power_limit_w`, `uv_margin_mhz`), NVML throttle reasons (`throttle_mask`, `throttle_reasons`), per-pool Stratum RTT (`pool_rtt_ms`, `pool_rtt_ewma_ms`), and auditable `dev_fee` counters (`target_pct`, `user_hash_sec`, `dev_fee_hash_sec`, `observed_fee_pct`, `windows_completed`, `grace_period_active`). Only the rig can reach it by default; use `-b` to change the port or `-b 0` to turn it off. See [API.md](API.md) for every field.

## Troubleshooting

| Problem | What to check |
| :--- | :--- |
| No GPU is used | Run `./loominer --list-devices`. Only Volta (`sm_70`) cards are supported in `v1.0.4`; others are skipped with a warning. |
| It won't start on an older Linux | Run `ldd --version`. LooMiner needs GLIBC 2.34 or newer. |
| CUDA or driver errors | Run `nvidia-smi` and update the driver if it is older than 550.54.14. |
| Tenrai won't mine on a pool | Use a `stratum+tls://` address and add `--pool`. The GPU needs about 4.6 GiB of free memory (`2 GiB+` dataset). |
| z0 Network (`z0`) won't connect | Use a TCP/TLS Stratum pool (such as InnovLab or miners.science). QUIC-only pools are deferred to a follow-up update. |
| NEB won't start / VRAM limit | Pass `--neb-dataset /path/to/neb-datasets.bin` (read-only mainnet dataset, `16.1 MiB`: [`neb-datasets.bin`](https://github.com/SilasEigen/neb/releases/download/v1.2.0/neb-datasets.bin), SHA-256 `57e22a4b8aacecb2ebae62f76307ddccb04198ed5c4ba15c1dee90ca7a7c2174`). Default sync `k=3` uses `~3.92 GiB` (`4,012.49 MiB`, up to 15% headroom); cap it with `--neb-table-gb GB` (`0` disables `k=3`). |
| Startup wallet validation error | Verify the address format matches the selected coin. `--no-wallet-check` bypasses format checks only — it never bypasses the `tenq --pool` 41-byte Bech32m payout guard. |
| Dual-mining Lane-1 auto-park | If the secondary pool disconnects or trips `--max-consecutive-rejects` / `--job-timeout`, Lane-1 dev-fee accrual pauses and `xhash` pairs switch back to solo until recovery. Check backup `-o2` URLs. |
| Certificate error | Check that the host name matches the pool's certificate. For a private certificate, use `--tls-ca-file`. |
| A GPU keeps pausing | It reached a temperature limit: 85°C core or 79°C memory by default. It resumes at 75°C and 70°C. Improve cooling before raising the limits. |
| Rejected shares | Check the algorithm and wallet, then run `--self-test` for that algorithm. If you overclock, retest at stock clocks. |
| Low hashrate | Compare your clocks with the [benchmark](#benchmarks) clocks and run `--bench 15`. |

Still stuck? Ask in [Discord](https://discord.gg/rUVfTEQpRr) (`#support`) or [open an issue](https://github.com/HashSlingingSlasherNW/loominer/issues). Include your GPU, driver version, LooMiner version and command, with your wallet removed.

## Dev Fee

LooMiner mines for the developer 1% of the time, on all 10 algorithms.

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
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/SHA256SUMS.sig
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/allowed_signers
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/manifest.json
wget https://github.com/HashSlingingSlasherNW/loominer/releases/download/v1.0.4/manifest.json.sig

cut -d' ' -f3- allowed_signers | ssh-keygen -lf -
ssh-keygen -Y verify -f allowed_signers -I release@loominer -n loominer-release -s SHA256SUMS.sig < SHA256SUMS
ssh-keygen -Y verify -f allowed_signers -I release@loominer -n loominer-release -s manifest.json.sig < manifest.json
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
             │              ┌─────────────┴────────────┐              │
             └──────────────┤ Submit (User / Dev Sock) │◀─────────────┘
                            └──────────────────────────┘

  ┌─────────────────────────────┐         ┌───────────────────────────────────────┐
  │ NVML Core+HBM2 Guard        │         │ 127.0.0.1:4068 HTTP JSON/Metrics API  │
  │ (dlopen libnvidia-ml;       │─ ─ ─ ─ ▶│ (GET /, /summary, /metrics;           │
  │  guards sm_70 Kernels)      │         │  user-only ar; live NVML telemetry)   │
  └─────────────────────────────┘         └───────────────────────────────────────┘
```

Kernels are precompiled for Volta, so there is no compile step at startup. GPU waits use blocking sync, which keeps host CPU use under 5% on solo workloads on a dual-core Celeron 877.

</details>

## License

LooMiner is distributed as a signed, closed-source binary. You may use and share unmodified official releases for personal or commercial mining. You may not modify or reverse engineer them, or remove the dev fee. See [LICENSE](LICENSE) for the full terms and [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES) for third-party components.

---

<div align="center">

<img src="assets/loominer-logo.png" width="72" alt="LooMiner logo" />

[Discord](https://discord.gg/rUVfTEQpRr) · [Issues](https://github.com/HashSlingingSlasherNW/loominer/issues) · [Changelog](CHANGELOG.md) · [API](API.md) · [Security](SECURITY.md) · [License](LICENSE) · [Third-Party Notices](THIRD_PARTY_NOTICES)

</div>
