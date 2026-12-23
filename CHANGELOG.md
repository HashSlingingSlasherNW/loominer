# Changelog

All notable changes to LooMiner are documented in this file.

## [1.0.1] - 2026-12-22

Adds **Proxima (`proxima`, `PROX`)** and **Qubitcoin QHash (`qhash`, `QTC`)** for **NVIDIA Volta (`sm_70`)**, delivers a `+1.5%`–`+2.0%` **`cryptix_ox8`** optimization, and closes remaining pre-`v1.0.1` hardening findings (`A-19`..`A-25`, `F-1`..`F-3`). Pure `sm_70` cubins (`CUBINS=9 PTX=0`, `0` register spills), flat `1.00%` zero-disconnect dual-socket dev fee across all 7 algorithms (`0%` in `--self-test`/`--bench`), static OpenSSL `3.5.10`, and `244/244` tests.

### Added
- **Proxima (`proxima`, `PROX` — `txid-blake2b`):** Clean-room CPU reference, `proxima.aligned-tail.v1` Stratum client (automatic fallback on pools without aligned-tail), and CuAssembler `psass.py` `Y=16` L0I-lockstep aligned + generic `K_XU=2` Volta `sm_70` kernels (`proxima-blake2b-volta`, `0` spills).
- **Qubitcoin QHash (`qhash`, `QTC`):** Clean-room CPU reference with exact `O(16)` transfer-matrix contraction, Stratum V1 client, L0I-fit rolled SHA-256 + SMEM trig LUT + warp-uniform abort poller Volta `sm_70` FP32 kernel (`qhash-fp32-volta`, `0` spills), and mandatory exact FP64 CPU re-verification before submit.
- **Dev-Fee Release Guard Expansion:** Extended release guard coverage to `7/7` algorithms (`mca`, `sha256d_csd`, `quantus`, `cryptix_ox8`, `tenq`, `proxima`, `qhash`) with zero-leak binary verification.

### Changed
- **`cryptix_ox8` Algebraic Optimization (`+1.5%`–`+2.0%`):** Implemented `16xM_odd` Byte-3 NibbleMix, signed-`b` `20+20+24` Octonion arithmetic, and opaque BLAKE3 IMAD (`0` register spills).

### Fixed
- **Hardening & Audit Remediation (`A-19`..`A-25`, `F-1`..`F-3`):** Closed deferred P2 audit findings `A-19`..`A-25` with LF `.gitattributes` enforcement, and fixed pre-`v1.0.1` P1 findings `F-1`..`F-3` (`proxima` `en2` wrap, partial-warp abort mask, and `cryptix_ox8` device-flags ordering).
- **HiveOS & Version Sync:** Bumped binary, manifest, and HiveOS fallback telemetry version strings to `1.0.1` (`loominer-1.0.1`).

### Verified Performance (Locked `1350 / 810 MHz`, `0` Register Spills)
- **`proxima` (aligned-504B):** V100 **`4.10 GH/s`** (`104.2 W`, **`39.38 MH/s/W`**) | CMP 100-210 **`3.55 GH/s`** (`127.3 W`, **`27.93 MH/s/W`**).
- **`proxima` (ordinary-369B):** V100 **`2.95 GH/s`** (`118.3 W`, **`24.90 MH/s/W`**) | CMP 100-210 **`2.51 GH/s`** (`136.1 W`, **`18.44 MH/s/W`**).
- **`qhash` (`QTC`):** V100 **`1,748.87 MH/s`** (`137.6 W`, **`12.71 MH/s/W`**) | CMP 100-210 **`1,494.80 MH/s`** (`134.1 W`, **`11.15 MH/s/W`**).
- **`cryptix_ox8` (`CPAY`):** V100 **`242.15 MH/s`** (`128.1 W`, **`1.89 MH/s/W`**, up from `238.68`) | CMP 100-210 **`207.22 MH/s`** (`124.1 W`, **`1.67 MH/s/W`**, up from `203.18`).
- **Unchanged `1350 / 810 MHz` Baselines:** `tenq` (`4.95 / 4.74 MH/s`), `quantus` (`468.60 / 398.08 MH/s`), `mca` (`12.69 / 10.90 kH/s`), `sha256d_csd` (`2.75 / 2.35 GH/s`).

## [1.0.0] - 2026-12-17

Initial `v1.0.0` release of **LooMiner** for **NVIDIA Volta (`sm_70`)** GPUs on Linux x86_64 (Ubuntu 22.04+ / `GLIBC >= 2.34`).

### Added
- **Five Supported Algorithms (Pure `sm_70` Cubins, `0` Raw PTX, `0` Register Spills):**
  - **Tenrai TenQ (`tenq`, `TRAI`):** Clean-room CPU reference (full + light mode), Bech32m reward-lock verifier (`--pool` solo vs pool payout safety guard, `--chain-id` override), `StratumTenrai` (`tenrai-mining-v1`, TCC-0007, `single_block` / `block_quota`, `85 req/s` priority submit token bucket), 1,024-cut background epoch pre-build + double-buffered 2 GiB VRAM, zero-NVRTC `sm_70` in-memory SASS patcher (`dlopen("libcuda.so.1")`), 32-hash AoSoA + `FINAL` Round-23 early-exit, `sm70-sass-hpb8` pure-transposed scratchpad (`-80.1%` SMEM bank conflicts) + wave-exact per-SM chunking, and CUDA 12.4 zero-spill Conditional `WHILE+IF` graph (`-78%` host CPU).
  - **CryptixHash v2 (`cryptix_ox8`, `CPAY`):** Clean-room CPU/GPU implementation (`500/500` Go/JS/C++ parity), Phase D4 Volta kernel (`104` regs, `1.02–1.61 ms` job abort), and upward vardiff Stratum V1 client.
  - **Quantus QPoW (`quantus`, `QUAN`):** Hand-scheduled `sm_70` Poseidon2-Goldilocks SASS kernel (`64` regs, `2,450` insns), mapped-memory abort polling, and Stratum failover client.
  - **MercaHash V2 (`mca`, `MCA`):** Two-Pass Zero-DRAM Fill + Fused Regen-Bind (`--kernel fused`, `--super-k 8` default, `<= 86 ms` abort latency).
  - **Compute Substrate (`sha256d_csd`, `CSD`):** Clean-room 84-byte SHA-256d Stratum client + `40`-reg `sm_70` scan kernel (live-pool mining, dual-mining secondary, `--self-test`, `--bench`).
- **Volta Dual-Mining & `DualAutoTuner` (`mca+csd`, `mca+quantus`):**
  - Dual-lane `MiningLane` orchestration, `volta_mix` CUDA-event scheduler (`carveout=100` SM co-execution), per-GPU `--dual-ratio auto` binary knee tuner (`--dual-max-primary-loss`), soft thermal throttling, 50%-staggered 1.00% dev fee (`DevFeeStaggerGate`), and additive `"dual"` HTTP JSON telemetry.
- **Static OpenSSL `3.5.10` PQ-TLS & Failover:**
  - Statically linked `libssl.a` / `libcrypto.a` (`0` runtime `libssl.so`/`libcrypto.so`, `MAX_GLIBC=GLIBC_2.34`) supporting TLS 1.3 `X25519MLKEM768` post-quantum key exchange + ALPN (`tenrai-mining/1`) for `tenq`, TLS 1.2+ with SNI and strict CA/SAN checks, and repeatable failover pools with automatic Pool 0 recovery.
- **Security Hardening, Reliability & Diagnostics:**
  - Unpacked, stripped ELF hardening (`RELRO=Full`, `Canary=Yes`, `NX=Yes`, `PIE=Yes`, `FORTIFY=Yes`), `178/178` unit/ASan/UBSan/TSan tests, `9.73M`-exec parser fuzzing, and clean `g++ -fanalyzer -Wformat=2`.
  - Loopback HTTP JSON API (`GET /`, `GET /summary` on `127.0.0.1:4068`), `dlopen("libnvidia-ml.so.1")` core + HBM2 (`NVML_FI_DEV_MEMORY_TEMP=82`) thermal hysteresis, terminal status UI (`--color`, `--no-color`, `--no-banner`, `--status-interval`), and uniform 1.00% dual-socket dev-fee multiplexing (`DevFeeProtocolMux` `job_epoch` unmapping fix).
  - Ready-to-use HiveOS custom miner integration in `packaging/hiveos/` (`h-manifest.conf`, `h-config.sh`, `h-run.sh`, `h-stats.sh`).

### Verified Performance (Tesla V100-PCIE-12GB, locked `1350 / 810 MHz`, `0` register spills)
- **`tenq`:** V100 **`4.95 MH/s`** (`170.8 W` steady NVML, **`28.98 kH/s/W`**, `2.02%` CPU) & CMP 100-210 **`4.74 MH/s`** (`167.3 W`, **`28.31 kH/s/W`**, wave-exact `chunk=26112`, `1.90%` CPU) @ `1350/810 MHz` (`sm70-sass-hpb8`, `72` regs, `32,768 B` SMEM, `3 blks/SM`, `0` spills).
- **`cryptix_ox8`:** **`238.68 MH/s`** (`133.6 W`, **`1.79 MH/s/W`**, `104` regs, `1.02–1.61 ms` abort).
- **`quantus`:** **`468.60 MH/s`** (`170.7 W`, **`2.75 MH/s/W`**, `64` regs).
- **`mca`:** **`12.69 kH/s`** (`151.1 W`, `8.25x` stock OpenCL baseline).
- **`sha256d_csd`:** **`2.75 GH/s`** (`112.2 W`, `24.5 MH/s/W`, `40` regs).
- **Dual-mining (`mca+csd --dual-ratio auto`, `ratio=120`):** **`12.44 kH/s`** (`-1.74%`) + **`147.24 MH/s`** (`103.67%` combined, `154.1 W` avg).

### Planned (`v1.1+`)
- Multi-architecture CUDA `12.8+` build (`sm_75`, `sm_80`, `sm_86`, `sm_89`, `sm_120`) alongside `proxima` (`PROX`) and `qhash` (`QTC`).
