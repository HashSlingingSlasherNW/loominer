# Security Policy

## Supported Versions

| Version | Status | Notes |
| :--- | :---: | :--- |
| `v1.0.x` | Supported | Active security, protocol, and Volta `sm_70` maintenance (`v1.0.4` current) |
| `< v1.0.0` | Unsupported | Pre-release / private development builds |

---

## Reporting a Vulnerability

Please report security vulnerabilities **exclusively via GitHub Private Vulnerability Reporting** in this repository's **Security** tab (`Report a vulnerability`).

- Do **not** open public GitHub Issues for undisclosed security bugs, parser crashes, TLS validation flaws, or reward-lock bypasses.
- Please include exact miner version (`./loominer --version`), SHA-256 of the binary, reproduction steps or sanitized input payloads, and expected vs. observed behavior.

---

## Security Architecture & Release Guarantees

LooMiner `v1.0.4` supports **10 solo algorithms** (`tenq`, `xhash`, `neb`, `quantus`, `z0`, `proxima`, `qhash`, `cryptix_ox8`, `mca`, `sha256d_csd`) and **10 dual-mining pairs** (`xhash+{quantus,z0,qhash,proxima,csd}` and `mca+{csd,quantus,z0,qhash,proxima}`) on NVIDIA Volta (`sm_70`):

1. **Transport Security (Strict TLS + Post-Quantum TLS 1.3):**
   - Statically links **OpenSSL `3.5.10`** (`libssl.a` / `libcrypto.a`) with zero runtime `libssl.so` or `libcrypto.so` dependency.
   - Enables TLS 1.2+ with SNI, system CA chain validation, and hostname/IP SAN verification by default on `stratum+ssl://` / `stratum+tls://` connections (`--tls-ca-file` for private CAs; `--tls-no-verify` is strictly opt-in).
   - Supports **TLS 1.3 `X25519MLKEM768`** post-quantum key exchange and ALPN (`tenrai-mining/1`) for Tenrai (`tenq`), plus mandatory non-bypassable `--pool` 41-byte Bech32m reward-lock verification on `mining.notify` jobs.

2. **Minimal Attack Surface & Loopback HTTP API:**
   - The read-only HTTP JSON/Prometheus telemetry API (`GET /`, `GET /summary`, `GET /metrics`) binds strictly to loopback (`127.0.0.1:4068`) by default (`-b 0` disables it completely).
   - Rejects non-`GET` methods (`405`), unknown routes (`404`), and malformed, oversized (`> 2048 B`), or NUL-containing frames (`400`).

3. **Binary Hardening & Transparency (Zero Packers / Zero UPX):**
   - Compiled with release ELF hardening flags and audited via `make check-elf-hardening`:
     - `RELRO=Full` (`GNU_RELRO` + `BIND_NOW`)
     - `Canary=Yes` (`-fstack-protector-strong`)
     - `NX=Yes` (non-executable stack)
     - `PIE=Yes` (`-fPIE -pie`)
     - `FORTIFY=Yes` (`-D_FORTIFY_SOURCE=2`)
     - `MAX_GLIBC=GLIBC_2.34` (`<= 2.35` Ubuntu 22.04 LTS compatibility)
   - Release binaries ship **unpacked and stripped** (`strip --strip-unneeded`, never UPX or obfuscation packers), containing **`11` pure `sm_70` cubins**, **`0` raw PTX**, **`0` register spills (`LOCAL:0`)**, **`0` workspace/build-tree path leaks** (verified by `check-elf-hardening` against source-tree and Windows workspace prefixes; statically linked OpenSSL `3.5.10` retains its compile-time `/home/loominer/opt/loominer-openssl35` prefix paths), and **`0` debug/test strings**.

4. **Automated Pre-Release Verification Gates:**
   - **`10/10` dev-fee release guard** verifying uniform `1.00%` dual-socket dev-fee configuration across all 10 algorithms with zero plaintext dev-fee chunks or test-hook strings in production binaries.
   - **`23/23` test suites** (`22/22` pure-host CI suites + `test_multi_algo` CUDA suite) plus **6 parser fuzz harnesses** (`fuzz_stratum_json`, `fuzz_stratum_ethash`, `fuzz_stratum_neb`, `fuzz_stratum_proxima`, `fuzz_http_api`, `fuzz_cli_url`).
   - All GPU share candidates are re-verified on CPU before pool submission.

---

## Shipped Release Archive Contents (`v1.0.4`)

Both archives contain the exact same byte-identical stripped `loominer` ELF binary.

### `loominer-1.0.4-linux-x86_64-sm70.tar.gz` (12 files)

```text
loominer-1.0.4-linux-x86_64-sm70/API.md
loominer-1.0.4-linux-x86_64-sm70/CHANGELOG.md
loominer-1.0.4-linux-x86_64-sm70/LICENSE
loominer-1.0.4-linux-x86_64-sm70/README.md
loominer-1.0.4-linux-x86_64-sm70/SECURITY.md
loominer-1.0.4-linux-x86_64-sm70/THIRD_PARTY_NOTICES
loominer-1.0.4-linux-x86_64-sm70/allowed_signers
loominer-1.0.4-linux-x86_64-sm70/loominer
loominer-1.0.4-linux-x86_64-sm70/packaging/hiveos/h-config.sh
loominer-1.0.4-linux-x86_64-sm70/packaging/hiveos/h-manifest.conf
loominer-1.0.4-linux-x86_64-sm70/packaging/hiveos/h-run.sh
loominer-1.0.4-linux-x86_64-sm70/packaging/hiveos/h-stats.sh
```

### `loominer-1.0.4_hiveos_sm70.tar.gz` (7 files)

```text
loominer/LICENSE
loominer/THIRD_PARTY_NOTICES
loominer/h-config.sh
loominer/h-manifest.conf
loominer/h-run.sh
loominer/h-stats.sh
loominer/loominer
```

---

## Release Integrity & Signing Key

Every official `v1.0.4` release publishes **7 assets**: `loominer-1.0.4-linux-x86_64-sm70.tar.gz`, `loominer-1.0.4_hiveos_sm70.tar.gz`, `SHA256SUMS`, `SHA256SUMS.sig`, `allowed_signers`, `manifest.json`, and `manifest.json.sig`. Release notes include VirusTotal scan permalinks for both `.tar.gz` archives and the unpacked `loominer` binary.

- **Release Signing Key (`ED25519`):** `SHA256:/uBWuDFnhL9tWn4sk/6uhzLLMLZzvmFbGDLHm20FZnA` (`release@loominer`, namespace `loominer-release`, public key in [`allowed_signers`](allowed_signers))

```bash
cut -d' ' -f3- allowed_signers | ssh-keygen -lf -
ssh-keygen -Y verify -f allowed_signers -I release@loominer -n loominer-release -s SHA256SUMS.sig < SHA256SUMS
ssh-keygen -Y verify -f allowed_signers -I release@loominer -n loominer-release -s manifest.json.sig < manifest.json
sha256sum -c --ignore-missing SHA256SUMS
```
