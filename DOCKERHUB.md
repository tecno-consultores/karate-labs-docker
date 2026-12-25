# sinfallas/karatelabs

[![Docker Pulls](https://img.shields.io/docker/pulls/sinfallas/karatelabs?style=flat&logo=docker&color=blue)](https://hub.docker.com/r/sinfallas/karatelabs)
[![Multi-Arch](https://img.shields.io/badge/Arch-linux%2Famd64%20%7C%20linux%2Farm64-informational)](https://hub.docker.com/r/sinfallas/karatelabs)
[![Non-Root](https://img.shields.io/badge/User-10001%3A10001%20non--root-brightgreen)](https://hub.docker.com/r/sinfallas/karatelabs)
[![License: GPL-2.0-only](https://img.shields.io/badge/License-GPL--2.0--only-blue.svg)](https://github.com/tecno-consultores/karate-labs-docker/blob/main/LICENSE)
[![Docs](https://img.shields.io/badge/Docs-EN%20%7C%20ES-0db7ed)](https://docs-11x.tecnoconsultores.net/qa-11x/docker-images/)

A ready-to-use, non-root, multi-architecture **Karate Labs BDD** API testing container built on Ubuntu `26.04` LTS with **OpenJDK `26`**, **Apache Maven `3.9`**, and **Karate `1.5.2`**. Its Maven dependency repository is pre-warmed inside `/opt/m2/repository`, so you can mount your `.feature` files and execute API/contract tests immediately — even offline — without downloading JARs at runtime.

**Works 100% standalone** in any local project, Docker Compose stack, or CI/CD pipeline. It is also used as an official BDD runner by the [QA-11X](https://docs-11x.tecnoconsultores.net/qa-11x/) ecosystem, though **no QA-11X setup is required**.

---

## Quick Start (Standalone Usage)

### 1. Run your Karate `.feature` tests and collect HTML reports

Place your `.feature` files inside `./test`:

```bash
mkdir -p test reports

docker run --rm \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -v "$(pwd)/test:/app/src/test/java/examples/test:ro" \
  -v "$(pwd)/reports:/app/target/karate-reports" \
  sinfallas/karatelabs:latest \
  mvn -B -o -ntp test
```

### 2. Optional: Air-gapped read-only execution (`--network none --read-only`)

Ideal for local mock-server or contract-validation tests with zero network access:

```bash
docker run --rm --restart=no --network none --read-only \
  --cap-drop=ALL --security-opt=no-new-privileges:true \
  --tmpfs /tmp:rw,exec,nosuid,nodev \
  --tmpfs /app/target:rw,nosuid,nodev \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -v "$(pwd)/test:/app/src/test/java/examples/test:ro" \
  sinfallas/karatelabs:latest \
  mvn -B -o -ntp test
```

---

## Supported Tags & Architectures

| Tag | Runtime / Base OS | Architectures | Notes |
| :--- | :--- | :--- | :--- |
| `latest`, `2.1.4` | Ubuntu `26.04` LTS + OpenJDK `26` + Karate `1.5.2` | `linux/amd64`, `linux/arm64` | Pre-warmed offline Maven cache |

---

## What's Included

- **Java & Build:** `openjdk-26-jdk-headless`, SHA-512 verified Apache Maven `3.9.16` (`/opt/maven`), non-root `/usr/local/bin/mvn` wrapper.
- **Karate Template & Offline Cache:** Pre-seeded Karate `1.5.2` Maven project in `/app` with all dependencies cached under `/opt/m2/repository` (ready for `mvn -o` offline mode).
- **System Utilities:** `ca-certificates`, `curl`, `wget`, `git`, `zip`, `unzip`, `nano`, `locales`, `tzdata`.
- **Container Defaults:** `USER 10001:10001` (`appuser`), `WORKDIR /app`, `HOME=/tmp`, `MAVEN_HOME=/opt/maven`, default `CMD ["mvn", "-B", "clean", "test"]`.

---

## Documentation, Source & Support

- **Full Standalone Guide, CI/CD & Compose Recipes:** [English](https://docs-11x.tecnoconsultores.net/qa-11x/docker-images/) · [Español](https://docs-11x.tecnoconsultores.net/es/qa-11x/docker-images/)
- **Docker Troubleshooting (UID/GID, caches & read-only tips):** [docs-11x.tecnoconsultores.net/qa-11x/docker-troubleshooting/](https://docs-11x.tecnoconsultores.net/qa-11x/docker-troubleshooting/)
- **Source Code, Dockerfile & Local Build Guide:** [github.com/tecno-consultores/karate-labs-docker](https://github.com/tecno-consultores/karate-labs-docker)
- **License:** [GPL-2.0-only](https://github.com/tecno-consultores/karate-labs-docker/blob/main/LICENSE) — Copyright (C) 2026 Jesus Palencia (Tecno Consultores)
