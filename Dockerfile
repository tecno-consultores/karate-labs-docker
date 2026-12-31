# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 Jesus Palencia <sinfallas@gmail.com> (Creado en Tecno Consultores)
# Imagen Base Oficial QA 11X para Karate Labs BDD (Ephemeral No-Root Runner)

FROM --platform=$BUILDPLATFORM ubuntu:26.04 AS builder

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

ARG TARGETARCH

ARG MAVEN_VERSION="3.9.16"
ARG MAVEN_SHA512="831a8591fe20c8243b1dbe7d71e3244f31d1665b0804b2e825e38cbbe5ce0cafb8338851f90780735568773e0a6cd07bbec107cda0b896b008b861075358b6f6"
ARG GUAVA_VERSION="33.8.0-jre"
ARG GUAVA_SHA256="97b79ec3f2c0a6313a0c2df51ce1abdf8907e6531803467b81efcaaf99b35161"
ARG BROTLI4J_VERSION="1.24.0"
ARG BROTLI4J_ARM64_JAR_SHA256="25a03e939aba702375563c9248797cc9c76480b91dbd92dfe4a21fc51ce0ffdf"
ARG BROTLI4J_ARM64_POM_SHA256="90afa5e7f7c1f991ff55e633c9126c67c6509e8a3042e97cda37cb766f56f1b5"
ARG KARATE_TEMPLATE_SHA="8ea33694bf44f2d50cda87e0a290126901a2ad99"

ENV DEBIAN_FRONTEND=noninteractive \
    MAVEN_HOME=/opt/maven

RUN apt-get update -qq \
    && apt-get -y install --no-install-recommends --no-install-suggests \
        ca-certificates curl git python3 openjdk-26-jdk-headless \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/maven /opt/m2/repository /tmp/dl \
    && curl -fsSL "https://downloads.apache.org/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz" \
       -o /tmp/dl/maven.tar.gz \
    && printf '%s  %s\n' "${MAVEN_SHA512}" "/tmp/dl/maven.tar.gz" | sha512sum -c - \
    && tar -xzf /tmp/dl/maven.tar.gz --strip-components=1 -C /opt/maven \
    && rm -f /opt/maven/lib/guava-*.jar \
    && curl -fsSL "https://repo1.maven.org/maven2/com/google/guava/guava/${GUAVA_VERSION}/guava-${GUAVA_VERSION}.jar" \
       -o "/opt/maven/lib/guava-${GUAVA_VERSION}.jar" \
    && printf '%s  %s\n' "${GUAVA_SHA256}" "/opt/maven/lib/guava-${GUAVA_VERSION}.jar" | sha256sum -c - \
    && printf '%s\n' \
        '<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"' \
        '          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"' \
        '          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0 https://maven.apache.org/xsd/settings-1.0.0.xsd">' \
        '</settings>' \
        > /opt/maven/conf/settings.xml \
    && rm -rf /tmp/dl

WORKDIR /app

RUN git init /app \
    && git -C /app remote add origin https://github.com/karatelabs/karate-template.git \
    && git -C /app fetch --depth 1 origin "${KARATE_TEMPLATE_SHA}" \
    && git -C /app checkout --detach FETCH_HEAD \
    && [[ "$(git -C /app rev-parse HEAD)" == "${KARATE_TEMPLATE_SHA}" ]] \
    && rm -rf /app/.git /app/src/test/java/examples/users \
    && mkdir -p /app/src/test/java/examples/test \
    && python3 -c "import xml.etree.ElementTree as ET; \
p='/app/pom.xml'; ns='http://maven.apache.org/POM/4.0.0'; ET.register_namespace('', ns); \
tree=ET.parse(p); root=tree.getroot(); q=lambda t: f'{{{ns}}}{t}'; \
props=root.find(q('properties')); \
[setattr(props.find(q(k)), 'text', v) for k,v in [('maven.compiler.version','3.14.0'),('maven.surefire.version','3.5.3'),('karate.version','1.5.2')] if props.find(q(k)) is not None]; \
dm=ET.Element(q('dependencyManagement')); deps=ET.SubElement(dm, q('dependencies')); \
add_dep=lambda g,a,v,t=None,sc=None: [ET.SubElement(d,q('groupId')).__setattr__('text',g), ET.SubElement(d,q('artifactId')).__setattr__('text',a), ET.SubElement(d,q('version')).__setattr__('text',v), t and ET.SubElement(d,q('type')).__setattr__('text',t), sc and ET.SubElement(d,q('scope')).__setattr__('text',sc)] if (d:=ET.SubElement(deps,q('dependency'))) is not None else None; \
add_dep('com.fasterxml.jackson','jackson-bom','2.23.0','pom','import'); \
add_dep('io.netty','netty-bom','4.2.20.Final','pom','import'); \
add_dep('io.micrometer','micrometer-bom','1.17.2','pom','import'); \
add_dep('com.aayushatharva.brotli4j','brotli4j','1.24.0'); \
add_dep('com.aayushatharva.brotli4j','native-linux-x86_64','1.24.0'); \
add_dep('com.aayushatharva.brotli4j','native-linux-aarch64','1.24.0'); \
add_dep('commons-io','commons-io','2.22.0'); \
add_dep('org.thymeleaf','thymeleaf','3.1.7.RELEASE'); \
add_dep('org.codehaus.plexus','plexus-utils','4.1.0'); \
root.insert(list(root).index(root.find(q('dependencies'))), dm); \
build=root.find(q('build')); plugins=build.find(q('plugins')); \
[ET.SubElement(ET.SubElement(ET.SubElement(plugins,q('plugin')),q('groupId')).__setattr__('text','org.apache.maven.plugins') or plugins[-1], q('artifactId')).__setattr__('text', art) or ET.SubElement(plugins[-1], q('version')).__setattr__('text', ver) for art,ver in [('maven-clean-plugin','3.5.0'),('maven-resources-plugin','3.3.1')]]; \
[ [ET.SubElement(pdeps,q('dependency')).__setattr__('text',None) or [ET.SubElement(pdeps[-1],q('groupId')).__setattr__('text',g), ET.SubElement(pdeps[-1],q('artifactId')).__setattr__('text',a), ET.SubElement(pdeps[-1],q('version')).__setattr__('text',v)] for g,a,v in [('commons-io','commons-io','2.22.0'),('org.codehaus.plexus','plexus-utils','4.1.0')]] for pl in plugins.findall(q('plugin')) if (pdeps:=ET.SubElement(pl,q('dependencies'))) is not None ]; \
tree.write(p, encoding='UTF-8', xml_declaration=True)" \
    && for attempt in 1 2 3; do \
         /opt/maven/bin/mvn -B -ntp -Dmaven.repo.local=/opt/m2/repository -Dhttp.keepAlive=false clean test && break; \
         [[ "$attempt" -lt 3 ]] && sleep 5 || exit 1; \
       done \
    && if [[ "${TARGETARCH:-amd64}" == "arm64" ]]; then \
         arm_dir="/opt/m2/repository/com/aayushatharva/brotli4j/native-linux-aarch64/${BROTLI4J_VERSION}"; \
         mkdir -p "${arm_dir}"; \
         curl -fsSL "https://repo1.maven.org/maven2/com/aayushatharva/brotli4j/native-linux-aarch64/${BROTLI4J_VERSION}/native-linux-aarch64-${BROTLI4J_VERSION}.jar" \
           -o "${arm_dir}/native-linux-aarch64-${BROTLI4J_VERSION}.jar"; \
         printf '%s  %s\n' "${BROTLI4J_ARM64_JAR_SHA256}" "${arm_dir}/native-linux-aarch64-${BROTLI4J_VERSION}.jar" | sha256sum -c -; \
         curl -fsSL "https://repo1.maven.org/maven2/com/aayushatharva/brotli4j/native-linux-aarch64/${BROTLI4J_VERSION}/native-linux-aarch64-${BROTLI4J_VERSION}.pom" \
           -o "${arm_dir}/native-linux-aarch64-${BROTLI4J_VERSION}.pom"; \
         printf '%s  %s\n' "${BROTLI4J_ARM64_POM_SHA256}" "${arm_dir}/native-linux-aarch64-${BROTLI4J_VERSION}.pom" | sha256sum -c -; \
       fi \
    && find /opt/m2/repository -type f -name '_remote.repositories' -delete \
    && find /opt/m2/repository -type f -name '*.jar' \( -path '*/commons-io/commons-io/2.11.*' -o -path '*/org/codehaus/plexus/plexus-utils/3.*' -o -path '*/org/codehaus/plexus/plexus-utils/4.0.1' -o -path '*/org/codehaus/plexus/plexus-utils/4.0.2' -o -path '*/com/aayushatharva/brotli4j/*/1.18.*' \) -delete \
    && /opt/maven/bin/mvn -B -o -ntp -Dmaven.repo.local=/opt/m2/repository clean test \
    && if [[ "${TARGETARCH:-amd64}" == "arm64" ]]; then \
         MAVEN_OPTS="-Dos.arch=aarch64" /opt/maven/bin/mvn -B -o -ntp -Dmaven.repo.local=/opt/m2/repository test-compile; \
       fi \
    && rm -rf /app/target /root/.m2 /tmp/*

FROM ubuntu:26.04

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    DEBIAN_FRONTEND=noninteractive \
    HOME=/tmp \
    MAVEN_HOME=/opt/maven

WORKDIR /app

RUN apt-get update -qq \
    && apt-get -y dist-upgrade \
    && apt-get -y install --no-install-recommends --no-install-suggests \
        ca-certificates curl wget git zip unzip nano locales tzdata openjdk-26-jdk-headless \
    && locale-gen en_US.UTF-8 \
    && update-locale LANG=en_US.UTF-8 \
    && apt-get clean \
    && apt-get -y autoremove --purge \
    && rm -rf /usr/bin/pebble /var/lib/pebble /var/lib/apt/lists/* /var/cache/apt/archives/* /tmp/*

COPY --from=builder /opt/maven /opt/maven
COPY --from=builder /opt/m2 /opt/m2
COPY --from=builder /app /app

RUN groupadd -g 10001 appgroup \
    && useradd -u 10001 -g appgroup -m -d /home/appuser -s /usr/sbin/nologin appuser \
    && printf '%s\n' \
        '#!/usr/bin/env sh' \
        'set -eu' \
        'HAS_REPO_LOCAL=0' \
        'HAS_BATCH=0' \
        'for arg in "$@"; do' \
        '  case "$arg" in' \
        '    -Dmaven.repo.local=*) HAS_REPO_LOCAL=1 ;;' \
        '    -B|--batch-mode) HAS_BATCH=1 ;;' \
        '  esac' \
        'done' \
        'EXTRA_ARGS=""' \
        'if [ "$HAS_REPO_LOCAL" -eq 0 ]; then' \
        '  USER_M2="${MAVEN_USER_REPO:-${HOME:-/tmp}/.m2/repository}"' \
        '  if [ ! -f "${USER_M2}/.qa11x_seeded" ]; then' \
        '    mkdir -p "${USER_M2}"' \
        '    cp -r --update=none /opt/m2/repository/. "${USER_M2}/"' \
        '    chmod -R u+w "${USER_M2}"' \
        '    touch "${USER_M2}/.qa11x_seeded"' \
        '  fi' \
        '  EXTRA_ARGS="-Dmaven.repo.local=${USER_M2}"' \
        'fi' \
        'if [ "$HAS_BATCH" -eq 0 ] && [ ! -t 0 ]; then' \
        '  EXTRA_ARGS="${EXTRA_ARGS} -B"' \
        'fi' \
        'export MAVEN_OPTS="${MAVEN_OPTS:-} -Duser.home=${HOME:-/tmp}"' \
        '# shellcheck disable=SC2086' \
        'exec /opt/maven/bin/mvn $EXTRA_ARGS "$@"' \
        > /usr/local/bin/mvn \
    && chmod 0755 /usr/local/bin/mvn \
    && chmod -R a+rX /opt/m2 /opt/maven /app/pom.xml /app/src \
    && chown -R 10001:10001 /app /home/appuser \
    && chmod 1777 /app \
    && rm -rf /tmp/*

ARG BUILD_DATE=""
ARG KARATE_IMAGE_VERSION="2.1.6"
LABEL org.opencontainers.image.authors="Jesus Palencia <sinfallas@gmail.com> (Creado en Tecno Consultores)" \
      org.opencontainers.image.title="sinfallas/karatelabs" \
      org.opencontainers.image.description="Karate Labs BDD ephemeral non-root QA 11X v2 runner (OpenJDK 26 + Maven 3.9.16 + Karate 1.5.2 + pre-warmed Maven cache)" \
      org.opencontainers.image.source="https://github.com/tecno-consultores/karate-labs-docker" \
      org.opencontainers.image.url="https://hub.docker.com/r/sinfallas/karatelabs" \
      org.opencontainers.image.licenses="GPL-2.0-only" \
      org.opencontainers.image.version="${KARATE_IMAGE_VERSION}" \
      org.opencontainers.image.created="${BUILD_DATE}"

USER 10001:10001
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD java -version >/dev/null 2>&1 && /opt/maven/bin/mvn -v >/dev/null || exit 1
CMD ["mvn", "-B", "clean", "test"]
