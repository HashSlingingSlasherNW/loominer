# Changelog

All notable changes to LooMiner are documented in this file.

## [1.0.3] - 2026-12-28

Delivers major Volta (`sm_70`) speedups on **Neural Engine Byte (`neb`, `NEB`)** (**`+65.3%`** V100 / **`+74.6%`** CMP 100-210 mainnet combined-ticket screening via N1/N2/N3/N6 + sync `k=3` digest tables with `--neb-table-gb`), **Cryptix (`cryptix_ox8`, `CPAY`)** (**`+6.70%`** V100 / **`+6.38%`** CMP 100-210, locked `640t` / `96` regs / `86,512 B` SMEM), and **Quantus (`quantus`, `QUAN`)** (Narrowed Row 13 stall trim + `qsass.py` hard verifier), adds **NVML handle caching + opt-in diagnostic queries**, and fixes **5 shipped bugs** across `cryptix_ox8`, `xhash`, `neb`, `DualStreamGate`, TLS, and shutdown locking. Pure `sm_70` cubins (`CUBINS=11 PTX=0`, `0` register spills `LOCAL:0`; 4 `mca` helpers keep static stack frames), flat `1.00%` dev fee (`9/9 CONFIGURED`), static OpenSSL `3.5.10`, `MAX_GLIBC=GLIBC_2.34`, `DT_NEEDED=Clean`, and `19/19` test suites (`18/18` ASan/UBSan + `18/18` TSan).

### Added
- **NEB Sync `k=3` VRAM Budget Control (`--neb-table-gb`):** Restored synchronous `k=3` digest-table building by default (`3,491.12 MiB` / `~3.4 GiB` VRAM on mainnet profile) with `--neb-table-gb GB` cap (`0` disables `k=3`, default `auto`).
- **Quantus Opt-In Diagnostics (`LOOMINER_QP_KTIME=1`):** Added per-batch GPU-only `BENCH KTIME` event timing and opt-in `BENCH NVML` diagnostics (`mem_clock`, `pstate`, `throttle OR`, steady power min/max).
- **Multi-Arch Source Guards (`cryptix_ox8`):** Added compile-time `sm_75..sm_120` guards (`sm_75` `384t` `53,680 B` compact fallback, `OX8_DUAL_PIPE_IMAD` on `sm_70 || sm_80`) with byte-identical `sm_70` SASS invariance.

### Changed
- **Neural Engine Byte (`neb`) Volta `sm_70` Optimization (N1/N2/N3/N6 + sync `k=3`):**
  - `N1`: BLAKE3 full-round rolled loop with FMA-pipe message rotations (`+24.7%` mainnet vs. prior baseline).
  - `N2`: Stage-1 BLAKE3 zero-word skip and precomputed Round 0 (`+3.6%` vs. N1).
  - `N3`: ChaCha8 full double-round rolled loop (`+7.0%` vs. N2, `+38.4%` vs. A0) + screening selector recalibration (`4.49 B/s`).
  - `N6`: Raised `k=3` active-sample threshold to `960/900` (`+17.95%` net mainnet).
  - Combined V100 mainnet screen **`582.63 -> 962.95 MH/s` (`+65.3%`)**; CMP 100-210 **`494.97 -> 864.00 MH/s` (`+74.6%`)**.
- **Cryptix (`cryptix_ox8`) Locked Volta `sm_70` Optimization (`242.15 -> 258.38 MH/s` V100, `207.22 -> 220.44 MH/s` CMP):**
  - `OX8_SBOX_QTAB=1` now default (`__constant__` 32-entry S-box query offset table + single `IMAD`; `make OX8_SBOX_QTAB=0` still builds the `v1.0.2` S-box path).
  - Stage 4 `i=11` 2-limb octonion + Stage 5+6 Pass-1 `vrep1` replication; bit-interleaved Keccak with const-odd Stage 0 folding (`ox8_scan_kernel<false>` / fused `<true>` for 3B extranonce).
  - By-value `PowR0Folded` in `c[0x0]` (`LDG 69 -> 9`), Stage 7 BLAKE3 commuted ahead of Stage 5+6 with rotating-reg FMA `IMAD`, Magic-IMAD PEXT/PDEP (`sm_70`/`sm_80`), and `640` threads/CTA (`5` warps/SMSP) via L2-resident `.cg` `d_q_persist`.
  - Final footprint: **`96` regs**, **`86,512 B` SMEM** (`4,592 B` static + `81,920 B` `ubuf`), **`0` spills (`LOCAL:0`)**, **`STACK:0`**.
- **Quantus (`quantus`) Narrowed Row 13 Stall Trim & `qsass.py` Hard Verifier:** Ported narrowed Row 13 stall trim alongside hard structural verification in `qsass.py` (Quantus cubin MD5 `928bc79ca9b1df64769fc1ce50edfce7`).
- **NVML Monitor Handle Caching & Opt-In Diagnostics:** Added thread-safe per-BDF `nvmlDevice_t` handle caching inside `NvmlMonitor`, and gated `nvmlDeviceGetClockInfo(MEM)` + `nvmlDeviceGetPerformanceState` strictly behind `include_diagnostics` (used only with `LOOMINER_QP_KTIME=1`) to eliminate extra NVML ioctls from default `NvmlBenchPoller` ticks and production polling.
- **Packaging, Hardening & CI Sync:** Moved `check-devfee-release` and `check-elf-hardening` ahead of `strip` in `scripts/package.sh` with post-strip `.symtab`/`.debug_` check; added `DT_NEEDED` check to `check-elf-hardening`; tightened `scripts/check_public_isolation.sh` (extra workflow/editor dir exclusions, host/build path leak patterns, and shorter secret chunk matching); bumped version, HiveOS kit (`CUSTOM_VERSION=1.0.3`), `API.md`, `SECURITY.md`, and `packaging/manifest.json` to `1.0.3`.
- **CLI Validation & Help Text (pre-ship catches):** Rejected empty/non-numeric `--neb-table-gb`, hardened `--dual-max-primary-loss`, `--trigger-sub`, and `--bench` finiteness checks, and fixed `--neb-table-gb` help text (`async k=3` → `sync k=3`).

### Fixed
- **Cryptix (`cryptix_ox8`) Timestamp-Only Stratum Refresh:** Extracted `RecomputeTimestampDerivedState` (`pow_midstate`, `theta_c`, `pow_r0_base`) and called it from `PrepareJob`, Stratum fast-refresh, and `HashCpu`, fixing stale derived state on timestamp-only refreshes (regression test added).
- **Parallax (`xhash`) `mining.set_extranonce` Stale-Share Drop:** Bumped `clean_epoch` on any `mining.set_extranonce` change (same-length or length-changing) and propagated it to the job snapshot while keeping non-clean notify valid (regression test added).
- **NEB Error/VRAM Lifecycle & Worker Backoff:** Threw on digest-table build errors, freed stale `k=3` VRAM on fallback/downgrade, invalidated model cache properly on error, and added non-progressing worker backoff + bounded OOM retry.
- **`DualStreamGate` Reset Race:** Added `MixEventGuard` + `ClearMixEventAndDrain` to clear `mix_start_event` and serialize primary worker reset against in-flight `WaitExternalEvent` calls (concurrency test added).
- **Shutdown, TLS & API Defaults:** Moved `ShareVerifier::Stop` `threads_.clear()` / `started_=false` under `mu_`; failed closed when `SSL_CTX_set_min_proto_version != 1`; defaulted `MinerStatsSnapshot::version` to `kVersionStr`.

### Verified Performance (Fresh `v1.0.3` RC, Locked `1350 / 810 MHz`, `250 W` PL, `SwPowerCap = 0`, `0` Register Spills)
- **Tesla V100-PCIE-12GB (`80` SM):** `tenq` **`5.03 MH/s`** (`182.4 W`, `27.59 kH/s/W`, `1.86%` CPU) | `xhash` Ep85 **`80.97 MH/s`** (`168.7 W`, `0.480 MH/s/W`, `2.46%` CPU) | `neb` mainnet screen combined† **`962.95 MH/s`** (`4.2334 GH/s` raw, `190.7 W`, `5,049.55 kH/s/W`, `3.49%` CPU, `3,491.12 MiB` VRAM; `mainnet-noskip` `12.48 MH/s`, `mature` `2,417.89 MH/s`, `mature-noskip` `987.07 MH/s` synthetic stress, `dense` `7.90 MH/s` / `dense-1793b` `7.91 MH/s`) | `quantus` **`468.09 MH/s`** (`184.1 W`, `2.54 MH/s/W`, `2.59%` CPU; cool `34°C` single-run `469.41` wall / `469.57` GPU-only) | `proxima` aligned-504B **`4,203.00 MH/s`** (`149.5 W`, `28.11 MH/s/W`, `2.24%` CPU) / ordinary-369B **`3,008.30 MH/s`** (`165.8 W`, `18.14 MH/s/W`, `2.38%` CPU) | `qhash` **`1,758.24 MH/s`** (`159.5 W`, `11.02 MH/s/W`, `2.31%` CPU) | `cryptix_ox8` **`258.38 MH/s`** (`148.4 W`, `1.74 MH/s/W`, `2.30%` CPU) | `mca` **`12.67 kH/s`** (`162.5 W`, `78.0 H/s/W`) | `sha256d_csd` **`2,773.85 MH/s`** (`137.3 W`, `20.20 MH/s/W`, `2.31%` CPU).
- **NVIDIA CMP 100-210 (`68` SM; NVML power caveat applies):** `tenq` **`4.82 MH/s`** (`171.0 W`, `28.19 kH/s/W`, `2.04%` CPU) | `xhash` Ep85 **`79.66 MH/s`** (`162.7 W`, `0.490 MH/s/W`, `2.58%` CPU) | `neb` mainnet screen combined† **`864.00 MH/s`** (`3.7984 GH/s` raw, `169.4 W`, `5,100.36 kH/s/W`, `3.44%` CPU, `3,491.12 MiB` VRAM; `mainnet-noskip` `10.67 MH/s`, `mature` `2,057.63 MH/s`, `mature-noskip` `900.18 MH/s` synthetic stress, `dense` `6.72 MH/s` / `dense-1793b` `6.75 MH/s`) | `quantus` **`398.60 MH/s`** (`157.2 W`, `2.54 MH/s/W`, `2.47%` CPU) | `proxima` aligned-504B **`3,597.40 MH/s`** (`131.0 W`, `27.46 MH/s/W`, `2.32%` CPU) / ordinary-369B **`2,547.20 MH/s`** (`139.3 W`, `18.29 MH/s/W`, `2.26%` CPU) | `qhash` **`1,495.31 MH/s`** (`136.2 W`, `10.98 MH/s/W`, `2.26%` CPU) | `cryptix_ox8` **`220.44 MH/s`** (`129.4 W`, `1.70 MH/s/W`, `2.23%` CPU) | `mca` **`10.85 kH/s`** (`141.3 W`, `76.8 H/s/W`) | `sha256d_csd` **`2,388.25 MH/s`** (`117.3 W`, `20.36 MH/s/W`, `2.23%` CPU).
- **Dual Mining (`1350 / 810 MHz`, `--dual-ratio auto`, 8 Pairs):**
  - **V100 (`80` SM):** `xhash+quantus` cool `auto` (`R=256`) **`134.13%`** (`73.48M` `-10.36%` + `208.54M`, `207.9 W`, `5.32%` CPU; cool fixed `R=256` `133.66%`; warm `76°C` HBM2 cutoff `R=64` `118.26%`) | `xhash+qhash` **`122.79%`** (`R=256`) | `xhash+proxima` **`119.05%`** (`R=256`) | `xhash+csd` **`117.96%`** (`R=256`) | `mca+csd` **`104.93%`** (`R=128`) | `mca+quantus` **`103.68%`** (`R=256`) | `mca+qhash` **`101.91%`** (`R=256`) | `mca+proxima` **`101.09%`** (`R=128`).
  - **CMP 100-210 (`68` SM):** `xhash+quantus` **`129.87%`** (`R=256`, `69.47M` `-13.99%` + `173.13M`, `196.8 W`, `5.30%` CPU) | `xhash+qhash` **`117.97%`** (`R=256`) | `xhash+csd` **`114.48%`** (`R=256`) | `xhash+proxima` **`112.05%`** (`R=256`) | `mca+csd` **`105.92%`** (`R=256`) | `mca+quantus` **`103.97%`** (`R=64`) | `mca+qhash` **`101.32%`** (`R=256`) | `mca+proxima` **`100.67%`** (`R=256`).
- † **`NEB_SPLIT_CLI_MISSING`:** Standalone Kepler (Slot 0) / TESS (Slot 1) `--bench` flags are not yet implemented; reported NEB figures are combined-ticket rates (`M0=3050/13404 22.75% L=2 1793B fmt=0/0/0/0 | M1=866/7089 12.22% L=3 2465B fmt=1/1/1/1 | P_joint=0.2275`).

## [1.0.2] - 2026-12-26

Adds **Parallax (`xhash`, `LAX`)** and **Neural Engine Byte (`neb`, `NEB`)** for **NVIDIA Volta (`sm_70`)**, delivers the **Tenrai (`tenq`) Step 4** kernel speedup (`+1.8%` on V100, `+1.7%` on CMP 100-210), eliminates the live `xhash` inter-batch idle gap (`81.79 MH/s` V100 live steady), graduates **dual mining** across **8 supported pairs** (up to `134.37%` `auto` / `133.08%` `R=256` V100 at `-10.10%` / `-11.06%` `xhash` loss; `126.19%` pre-Gate-3/4 CMP on `xhash+quantus`), adds **Phase 4.5 ops & telemetry** (per-lane `-o2` failover, circuit breakers, zero-drag Lane-1 auto-park, 9-algo wallet validation, NVML throttle reasons, unified Stratum RTT, auditable `dev_fee` counters, `--exit-on-gpu-error`), and closes audit findings **`F-1`..`F-6`** (`0317699`). Pure `sm_70` cubins (`CUBINS=11 PTX=0`, `0` register spills `LOCAL:0`; 4 `mca` helpers keep static stack frames), flat `1.00%` zero-disconnect dual-socket dev fee across all 9 algorithms (`9/9` dev-fee guard, `0%` in `--self-test`/`--bench`), static OpenSSL `3.5.10`, and `19/19` test suites.

### Added
- **Parallax (`xhash`, `LAX` — `3d5dd2e`, `115e12d`):** Clean-room CPU reference (`ParallaxProtocol/xhash`, Apache-2.0; strict GPL-3.0 firewall against `hashwarp`), `StratumEthash` (`EthereumStratum/1.0.0` & `ETHPROXY`), Barrett32 + 11-SASS FNV1 solo `v0.cg` kernel (`--xhash-epoch`, default `85`), and 36-reg L0I-fit split dual engine.
- **Neural Engine Byte (`neb`, `NEB` — `8f3e956`, `f441a2c`, `f03ce8f`):** Clean-room KEP1 combined-ticket CPU reference, `StratumNeb` (`neb-pool/1`, dataset hash check), 1-warp/nonce packed `int4`/`int8`/`int12` Slot-Split Volta `sm_70` engine, zero-grad `k=0..3` digest tables, `k_one` IMAD offload, and 3-profile bench (`--neb-dataset`, `--neb-bench-profile dense|mainnet|mature`, `--neb-no-skip`).
- **Dual-Mining Graduation (`5f3734a`, `3d9e5d4`):** Same-SM spatial co-residency for `xhash+{quantus,qhash,proxima,csd}`, small-CTA `qp_scan_dual` (`256t`), and `mca+{csd,quantus,qhash,proxima}` (8 supported pairs total). `tenq` and `neb` remain solo-only.
- **Phase 4.5 Operations & Telemetry (`9939b33`, `206998a`):**
  - Repeatable per-lane `-o2`/`-u2`/`-p2` failover pools, circuit breakers (`--max-consecutive-rejects`, `--job-timeout`), zero-drag Lane-1 auto-park with debounced solo switchback on `xhash` and paused Lane-1 dev-fee accrual, and 9-algorithm startup wallet validator (`--no-wallet-check` opt-out; never bypasses `tenq --pool` 41-byte Bech32m payout guard).
  - Strictly additive `GET /` & `GET /summary` fields: `devices[].throttle_mask`, `devices[].throttle_reasons`, `pool_rtt_ms`, `pool_rtt_ewma_ms`, `dual.pool_rtt_ms`, `dual.pool_rtt_ewma_ms`, `dev_fee.{target_pct,user_hash_sec,dev_fee_hash_sec,observed_fee_pct,windows_completed,grace_period_active}`, and `dual.dev_fee` (`null` pre-share RTT semantics).
- **Dev-Fee Release Guard Expansion (`9/9`):** Expanded `scripts/check_devfee_release.sh` to enforce `CONFIGURED` across all 9 algorithms (`mca`, `sha256d_csd`, `quantus`, `cryptix_ox8`, `tenq`, `proxima`, `qhash`, `xhash`, `neb`) with `DEV_STRING_LEAKS=0`.

### Changed
- **TenQ (`tenq`) Volta `sm_70` Step 4 Optimization (`5ef73a1` + `16c4b80`, `+1.8%` V100 / `+1.7%` CMP @ locked `1350 / 810 MHz`):**
  - Repacked `d_records` AoSoA layout to `kTileHashes = 8` × `uint4` (`STG.E.128` / `LDG.E.128`, eliminating loop-carried `carry` in `tenq_final*` via `ldg_xor_odd_head_u128` + `ldg_u32_nc`).
  - Added 2-bank GPR coloring, `.reuse` tagging (strictly without yield `Y`), and 2-reg `IADD3 -> IMAD.IADD` offload in `tenq_sass_patcher.cpp`, preserving `REG=72 STACK:0 LOCAL:0` on all 4 `tenq` kernels (`0` register spills, `compute-sanitizer` `0` errors).
  - **Closed solo `sm_70` dead ends:** `4A` Folded-D `LOP3(0x96)` (`STACK=32/48` spill cliff at `REG=72`), `4B-ext` SMEM-staged `z` drain (`+4.13 kH/s`), `4C` `W4/W5` barrier split + `raw1-post-LDS` reorder (`-1.26 kH/s`), `P2b` paced `80`-CTA low-prio `FINAL` (`+8.65 kH/s`), and `P3` warp-persistent Search (`intra_CV=1.483%`).
- **Unified Steady-State NVML Bench Poller (`3d9e5d4`):** Replaced ad-hoc cold-start sampling with `NvmlBenchPoller` across all 9 algorithms, fixing `proxima` wattage under-reporting (`138.9 W` aligned-504B / `153.7 W` ordinary-369B on V100).
- **HiveOS & Version Sync:** Bumped `include/loominer/version.h`, `scripts/package.sh` (`CUBINS=11`, `loominer-1.0.2_hiveos_sm70.tar.gz`), `packaging/hiveos/h-manifest.conf`, `packaging/hiveos/h-run.sh` (`--exit-on-gpu-error`), `packaging/hiveos/h-stats.sh`, `API.md`, `README.md`, and version-locked tests to `1.0.2` (`loominer-1.0.2`).
- **`DualAutoTuner` (`--dual-ratio auto`) Combined-Efficiency Rewrite (`5d635d9`):** Optimizes `p/p_solo + s/s_solo` against the true solo baseline rather than capping primary loss by default (default remains `--dual-ratio 32`; recommended `auto` maximizes combined hashrate, not profit). `--dual-max-primary-loss PCT` is now optional (`0.5..25.0`, disabled by default). Raises V100 `mca+proxima` to `101.46%` (`auto`, `R=128`, `-4.36%` primary loss) vs pre-Gate-3/4 CMP `99.81%`.

### Fixed
- **Audit Remediation `F-1`..`F-6` (`0317699`):**
  - Multi-chunk `neb` Eval-All offsets.
  - Swapped-slot SMEM cap in `neb_volta`.
  - Bounded `block_hits` atomic CAS for multi-GPU block-hit quotas in `worker_pool.cpp`.
  - Dual-park auto-tuner lock guard and solo-fallback flag reset on worker exit/exception.
  - CMP 68-SM `qp_scan_dual` batch floor (`std::max(gpu_.BatchQuantum() * 80U, 6553600U)`).
  - `xhash` `StratumDiffToBoundary` `uint64_t` upper bound (`< 18446744073709551616.0`).
- **Multi-GPU Thermal-Pause Dev-Fee Accrual (`9939b33`):** Paused dev-fee accrual while thermal limits pause hashing.
- **Parallax (`xhash`) `ETHPROXY` CSPRNG Nonce Base:** Seeded extranonce-less sessions (`extranonce_size == 0`) with a non-zero 64-bit OS CSPRNG starting nonce (`getrandom`, entropy-mixed fallback) and strictly disjoint per-GPU `slice_hi` intervals with safe `2^32` wrap clamping, while preserving pool-assigned `EthereumStratum/1.0.0` top extranonce bytes untouched.
- **Silent-Pool Failover Default (`180 s`):** Restored `--job-timeout` default from `600` back to `180` seconds (3 minutes), preserving `IsValidServerJsonFrame()` reset semantics and `--job-timeout <sec>` / `0` override.
- **Parallax (`xhash`) Live Idle-Gap Fix (`4ed49b2`):** Replaced polling wait with blocking `done_ev` watcher and 2-slot solo pipeline, eliminating the live inter-batch idle gap (`81.79 MH/s` V100 live steady, `81.46 MH/s` `--bench 15`).
- **Bounded GPU Error Retry & `--exit-on-gpu-error` (`de3608b`):** Added bounded interruptible backoff (`5s`/`15s`/`30s`, max `3` retries) with worker recreation and accrual resume for transient/non-sticky exceptions. `--exit-on-gpu-error` (enabled by default in HiveOS `packaging/hiveos/h-run.sh`) exits cleanly with code `2` (no in-process `cudaDeviceReset()`) on sticky CUDA errors after `>= 10m` clean mining (10-min restart-loop guard; excludes bus/ECC faults) so `systemd` and HiveOS watchdogs can restart a clean CUDA context.

### Verified Performance (Locked `1350 / 810 MHz`, `250 W` PL, `0` Register Spills)
- **Tesla V100-PCIE-12GB (`80` SM):** `tenq` **`5.04 MH/s`** (`172.0 W`, `29.28 kH/s/W`, `1.39%` CPU) | `xhash` Ep85 **`81.79 MH/s`** live steady / `81.46 MH/s` `--bench 15` (`151.9 W`, `0.538 MH/s/W`, `1.62%` CPU) | `neb` mainnet screen **`582.63 MH/s`** (`159.1 W`, `3,661.49 kH/s/W`; `11.79 MH/s` Eval-All, `7.90 MH/s` dense) | `quantus` `468.72 MH/s` (`170.7 W`) | `proxima` aligned-504B `4.20 GH/s` (`138.9 W`, `30.21 MH/s/W`) / ordinary-369B `3.01 GH/s` (`153.7 W`, `19.58 MH/s/W`) | `qhash` `1,748.87 MH/s` (`137.6 W`) | `cryptix_ox8` `242.15 MH/s` (`128.1 W`) | `mca` `12.70 kH/s` (`151.1 W`) | `sha256d_csd` `2.75 GH/s` (`112.2 W`).
- **NVIDIA CMP 100-210 (`68` SM, measured pre-Gate-3/4; NVML caveat applies):** `tenq` **`4.82 MH/s`** (`165.3 W` ext / `170.8 W` in-app, `28.27 kH/s/W`, `2.02%` CPU) | `xhash` Ep85 **`79.79 MH/s`** (`159.9 W` ext, `0.499 MH/s/W`, `1.70%` CPU) | `neb` mainnet screen **`494.97 MH/s`** (`147.9 W` ext / `143.2 W` in-app, `3,456.34 kH/s/W`; `10.07 MH/s` Eval-All, `6.75 MH/s` dense) | `quantus` `398.08 MH/s` (`155.0 W`) | `proxima` aligned-504B `3.55 GH/s` (`127.3 W`) / ordinary-369B `2.51 GH/s` (`136.1 W`) | `qhash` `1,494.80 MH/s` (`134.1 W`) | `cryptix_ox8` `207.22 MH/s` (`124.1 W`) | `mca` `10.90 kH/s` (`141.9 W`) | `sha256d_csd` `2.35 GH/s` (`117.9 W`).
- **Dual Mining Highlights (`1350 / 810 MHz`):** V100 Gate 4B `xhash+quantus` `auto` (`R=256`) **`134.37%`** (`-10.10%` `xhash` loss; `R=256` fixed `133.08%`, `-11.06%`), `xhash+qhash` `auto` (`R=256`) **`123.22%`** (`-26.37%`; fixed `122.49%`), `mca+quantus` `auto` (`R=128`) **`104.90%`** (`-3.96%`; fixed `103.91%`), `mca+qhash` `auto` (`R=256`) **`101.86%`** (`-3.81%`; fixed `101.30%`), `mca+proxima` `auto` (`R=128`) **`101.46%`** (`-4.36%`; fixed `101.27%`); pre-Gate-3/4 V100 `xhash+proxima` `120.61%`, `xhash+csd` `117.08%`, `mca+csd` `104.06%`; pre-Gate-3/4 CMP 100-210 `xhash+quantus` `R=256` **`126.19%`** (`-17.75%`, `198.8 W` ext), `mca+csd` `R=256` **`103.53%`** (`143.3 W` ext), `mca+proxima` `R=256` `99.81%` (`142.5 W` ext).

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
