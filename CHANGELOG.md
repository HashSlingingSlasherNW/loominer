# Changelog

All notable changes to LooMiner are documented in this file.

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
