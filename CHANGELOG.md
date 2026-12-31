# Changelog

All notable changes to `sinfallas/karatelabs` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.1.6] - 2026-12-31

### Security
- Added Maven `dependencyManagement` overrides pinning `com.aayushatharva.brotli4j:brotli4j`, `native-linux-x86_64`, and `native-linux-aarch64` to `1.24.0` (and pruning stale `1.18.*` JARs) to resolve `CRITICAL` `GHSA-x524-jrqf-vwq6`.
- Rebuilt multi-architecture image on refreshed Ubuntu `26.04` security packages (`0 HIGH/CRITICAL` CVEs).

### Changed
- Unified image version metadata to `2.1.6` across `Dockerfile`, `docker-bake.hcl`, `build.sh`, `README.md`, `DOCKERHUB.md`, and `example/health_offline.feature` (resolving prior `2.1.4` vs `2.1.5` drift).
- Restored `$BUILDPLATFORM` native Maven warmup in `Dockerfile` with explicit `arm64` `brotli4j:native-linux-aarch64:1.24.0` prefetch and bounded TLS retries to avoid slow/flaky QEMU Maven downloads.
- Added standalone Docker Hub overview (`DOCKERHUB.md`).

## [2.1.5] - 2026-12-18

### Changed
- Converted `Dockerfile` to a multi-stage build (`ubuntu:26.04` target-arch builder → clean `ubuntu:26.04` runtime), removing build-only `python3` from the final image while preserving arch-specific native Maven artifacts (`amd64` / `arm64`).
- Restored executable mode (`+x`) on `build.sh` and updated `README.md`.
- Migrated legacy `changelog` to Keep a Changelog format (`CHANGELOG.md`).

### Security
- Pruned unused Canonical `/usr/bin/pebble` binary embedded in `ubuntu:26.04` (compiled with Go `1.27.3`) to resolve 6 `HIGH` Go stdlib CVEs (`CVE-2026-97044`, `CVE-2026-97047`, `CVE-2026-97048`, `CVE-2026-97049`, `CVE-2026-97050`, `CVE-2026-97053`).

### Fixed
- Pinned Apache Maven `3.9.16` (SHA-512 verified) instead of unverified `maven-metadata.xml` `<release>` (which resolved to prerelease `4.0.0-rc-7`), verified Guava `33.8.0-jre` by SHA-256, and pinned `karatelabs/karate-template` to commit `8ea33694bf44f2d50cda87e0a290126901a2ad99`.

## [2.1.4] - 2026-12-02

### Added
- Added offline `example/` Karate BDD suite (positive + negative `.feature`), `docker-bake.hcl`, Trivy `0.76.2` gate, and updated `README.md`.

### Fixed
- Fixed `docker-compose.yml` restart policy (`restart: "no"`) and aligned SPDX license metadata to `GPL-2.0-only`.

## [2026-11-13]

### Security
- Hardened image as non-root (`10001:10001`) with pre-warmed offline `/opt/m2/repository` Maven cache and updated BOM overrides for QA-11X v2.

## [2024-09-26]

### Added
- Initial release of `sinfallas/karatelabs`.
