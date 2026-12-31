# Changelog

Every LooMiner release, newest first.
Downloads, checksums and full benchmark tables are on the [Releases page](https://github.com/HashSlingingSlasherNW/loominer/releases).

| Version | Date | Highlights |
| :--- | :--- | :--- |
| [1.0.4](#104---2026-12-31) | 2026-12-31 | Adds z0 Network solo and dual mining (10 algorithms, 10 dual pairs). Proxima 369B +34.8%, Qubitcoin +15.9%, Compute Substrate +15.1%. Config file, opt-in overclocking and Prometheus metrics. |
| [1.0.3](#103---2026-12-28) | 2026-12-28 | Neural Engine Byte +65.3%, Cryptix +6.7% on Tesla V100. Stale-share and stability fixes. |
| [1.0.2](#102---2026-12-26) | 2026-12-26 | Adds Parallax and Neural Engine Byte. Dual mining grows to 8 pairs. |
| [1.0.1](#101---2026-12-22) | 2026-12-22 | Adds Proxima and Qubitcoin. |
| [1.0.0](#100---2026-12-17) | 2026-12-17 | First release: Tenrai, Cryptix, Quantus, MercaHash V2 and Compute Substrate. |

## [Unreleased]

## [1.0.4] - 2026-12-31

Adds **z0 Network (`z0`)** solo and dual mining, faster Volta kernels for Proxima, Qubitcoin and Compute Substrate, plus a config file, opt-in overclocking and Prometheus metrics.

### Upgrade notes

- **Your command line still works.** Every v1.0.3 flag and its default are unchanged. Overclocking stays off unless you pass one of the new flags.
- **Dual mining:** the first `--dual-ratio auto` run tunes once and saves the result. Later starts reuse it. Add `--re-tune` to tune again.
- **Neural Engine Byte (NEB):** digest tables now reserve up to 15% spare GPU memory, so a model update rarely needs a new allocation. `--neb-table-gb` still sets the cap for the largest table.
- **Benchmark power:** `--bench` now averages the card's energy counter where the driver has one. Compare watts with v1.0.3 with care.

### Performance

Locked `1350 / 810 MHz` (`250 W` PL, `SwPowerCap = 0`) sweep on the final `v1.0.4` binary (V100 `GpcClkVfOffset=+250`, CMP `+300`).

Tesla V100-PCIE-12GB (`80` SM), solo, `--bench`:

| Coin | Algorithm | v1.0.3 | v1.0.4 | Change |
| :--- | :--- | ---: | ---: | ---: |
| Proxima (PROX), 369-byte jobs | `proxima` | `3.01 GH/s` | **`4.05 GH/s`** | **`+34.79%`** |
| Qubitcoin (QTC) | `qhash` | `1.76 GH/s` | **`2.04 GH/s`** | **`+15.85%`** |
| Compute Substrate (CSD) | `sha256d_csd` | `2.77 GH/s` | **`3.19 GH/s`** | **`+15.12%`** |
| Tenrai (TRAI) | `tenq` | `5.03 MH/s` | **`5.09 MH/s`** | **`+1.19%`** |
| z0 Network (Z0) | `z0` | — | **`468.20 MH/s`** | New |

NVIDIA CMP 100-210 (`68` SM), solo, `--bench`:

| Coin | Algorithm | v1.0.3 | v1.0.4 | Change |
| :--- | :--- | ---: | ---: | ---: |
| Proxima (PROX), 369-byte jobs | `proxima` | `2.55 GH/s` | **`3.46 GH/s`** | **`+35.65%`** |
| Qubitcoin (QTC) | `qhash` | `1.50 GH/s` | **`1.74 GH/s`** | **`+16.59%`** |
| Compute Substrate (CSD) | `sha256d_csd` | `2.39 GH/s` | **`2.76 GH/s`** | **`+15.60%`** |
| Tenrai (TRAI) | `tenq` | `4.82 MH/s` | **`4.89 MH/s`** | **`+1.41%`** |
| z0 Network (Z0) | `z0` | — | **`399.67 MH/s`** | New |

- **Conditions:** one GPU at 1350 MHz core and 810 MHz memory, 250 W limit. Onboard NVML wattage on CMP 100-210 (`10de:1d84`) can read below wall power.
- **Proxima:** pools that offer the aligned 504-byte job stay at about `4.20 GH/s` on V100 (`3.59 GH/s` on CMP 100-210). The speedup is for pools sending ordinary 369-byte jobs.
- **NEB:** standalone Kepler (Slot 0: `1.33 GH/s` V100 / `1.16 GH/s` CMP), TESS (Slot 1: `3.27 GH/s` / `2.88 GH/s`), combined-ticket mainnet effective rates (`969.78 MH/s` / `868.11 MH/s`, `+0.71%` / `+0.48%`) and the frozen model/sparsity tag are listed in the [release notes](https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.4).
- **All algorithms and 10 dual pairs (including `xhash+z0` and `mca+z0`):** see the [release notes](https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.4). Combined dual-mining percentages use the new faster `qhash` and `sha256d_csd` solo baselines, so don't compare them directly against v1.0.3.

### Added

- **z0 Network (`z0`):** solo mining over TCP/TLS Stratum (verified on InnovLab and miners.science) plus dual mining with Parallax (`xhash+z0`) and MercaHash V2 (`mca+z0`), growing dual mining to 10 pairs. Validates 62-, 69- and 2,873-character Bech32m addresses alongside pool `z0w...` worker IDs, and randomizes starting nonces so multi-rig setups don't repeat work.
- **Config file:** `--config miner.json` loads pools, devices, temperature limits and most other options. Command-line flags override the file. Send `SIGHUP` to reload temperature limits, log level, status interval and overclock settings LooMiner already controls, without stopping the miner.
- **Overclocking, opt-in:** `--lock-cclock`, `--cclock`, `--mclock` and `--pl` set core clocks, clock offsets and power limits per GPU (requires root).
  - Previous settings are restored on exit unless you pass `--oc-no-reset`.
  - Unsafe Volta core offsets are refused unless you pass `--oc-allow-unsafe`; `--oc-dry-run` checks values without applying them.
  - Volta does not support locked memory clocks, so `--lock-mclock` is refused; use `--mclock` for an offset.
- **Prometheus metrics:** `GET /metrics` on the stats API. See [API.md](API.md).
- **Saved dual-mining tuning:** `--dual-ratio auto` results are cached per GPU, clock, driver and version. New flags: `--re-tune`, `--no-tune-cache` and `--tune-cache-path`.
- **NEB benchmark per model:** `--neb-bench-slot kepler`, `tess` or `split` measures Kepler (Slot 0) and TESS (Slot 1) independently alongside the combined mainnet rate.
- **Quieter logs:** `--log-level quiet` hides routine messages while keeping warnings and errors.
- **API fields:** each GPU now reports its overclock state, clock offsets and power limit.

### Changed

- **Proxima, Qubitcoin and Compute Substrate:** reworked Volta kernels.
- **Tenrai (`tenq`):** less waiting between batches.
- **MercaHash V2 (`mca`):** less idle time between batches (`12.70 kH/s` V100 `+0.24%`, `10.90 kH/s` CMP `+0.43%` locked `--bench`).
- **Lower host CPU use:** measured on a dual-core 1.4 GHz Celeron with a Tesla V100, `qhash` drops from 9.73% to 2.74%, `neb` (dense model) from 10.77% to 3.31%, `xhash+quantus` from 5.47% to 5.29%, `xhash+csd` from 6.30% to 4.42% (with faster secondary throughput), and `xhash+proxima` from 6.10% to 5.44% (`32 Mi` spatial cap preserved to retain `R=256` / `118.89%` combined efficiency, with 6 ms `AbortWatcher` poll).

### Fixed

- **Cryptix (`cryptix_ox8`):** keeps the nonce counter running when a pool re-sends the same work at a lower difficulty or under a new job ID. Before, v1.0.3 restarted the counter and could resend duplicate shares.
- **Dual mining (`mca+*`):** the second coin now keeps submitting shares across clean job rotations and resumes properly after LooMiner recovers from a GPU error. Before, either event could leave the second coin idle until a restart while the API still showed its old hashrate.
- **HiveOS:** stats follow the port set with `-b` or `--api-bind` in Extra config arguments. Before, HiveOS kept polling the default port and showed no stats.
- **Stats API:** a slow or stalled client is dropped after 1 second instead of blocking other requests.
- **Quantus:** pool response time (`pool_rtt_ms`) is now reported.
- **NEB self-test:** no longer fails when the GPU finishes the test batch before the stop signal arrives.

### Known issues

- **Solo only:** Tenrai (`tenq`) and Neural Engine Byte (`neb`) can't be dual mined.
- **z0 Network (`z0`) pools:** TCP/TLS Stratum pools (such as InnovLab and miners.science) are supported; QUIC-only pools (`pool.z0.network`, AriaBrain) are planned for a follow-up update.

## [1.0.3] - 2026-12-28

A big speedup for Neural Engine Byte, a faster Cryptix kernel, and fixes for stale shares and dual-mining stability.

### Upgrade notes

- **Neural Engine Byte (NEB):** the default now uses about 3.4 GiB of GPU memory. Cap it with `--neb-table-gb GB`, or pass `0` to turn the largest table off.

### Performance

| Coin | Algorithm | Tesla V100 | vs v1.0.2 | CMP 100-210 | vs v1.0.2 |
| :--- | :--- | ---: | ---: | ---: | ---: |
| Neural Engine Byte (NEB) | `neb` | **962.95 MH/s** | **+65.3%** | **864.00 MH/s** | **+74.6%** |
| Cryptix (CPAY) | `cryptix_ox8` | **258.38 MH/s** | **+6.7%** | **220.44 MH/s** | **+6.4%** |

- **Conditions:** one GPU at 1350 MHz core and 810 MHz memory, 250 W limit. NEB is the combined mainnet screening rate.
- **All other algorithms and dual pairs:** see the [v1.0.3 release notes](https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.3).

### Added

- **NEB memory cap:** `--neb-table-gb GB` limits the memory used by the largest digest table.
- **Quantus diagnostics:** set `LOOMINER_QP_KTIME=1` to print GPU-only batch times and extra sensor readings during a benchmark.

### Changed

- **NEB and Cryptix:** reworked Volta kernels.
- **Monitoring:** GPU sensor handles are cached, and extra sensor queries run only when you ask for them.
- **Input checks:** `--dual-max-primary-loss`, `--trigger-sub` and `--bench` now reject invalid numbers.

### Fixed

- **Cryptix:** a job update that changes only the timestamp no longer leaves the miner on out-of-date job data.
- **Parallax (`xhash`):** any `mining.set_extranonce` change now restarts work, so old shares aren't sent.
- **NEB:** table build errors are reported, unused table memory is freed, and a worker that makes no progress backs off.
- **Dual mining:** fixed a race when the first coin's worker resets while the second is waiting on it.
- **TLS:** the connection is refused if the minimum TLS version can't be set.
- **Shutdown:** fixed a race while the share checker stops.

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
- **Correction (2026-12-30):** The v1.0.1 V100 `proxima` aligned-504B power figure (`104.2 W`, `39.38 MH/s/W`) predated steady-state NVML polling; steady V100 power is `138.9 W` (`30.21 MH/s/W`), as recorded in v1.0.2.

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

[1.0.4]: https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.4
[1.0.3]: https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.3
[1.0.2]: https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.2
[1.0.1]: https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.1
[1.0.0]: https://github.com/HashSlingingSlasherNW/loominer/releases/tag/v1.0.0
