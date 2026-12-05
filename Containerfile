# SPDX-FileCopyrightText: © 2026 Nfrastack <code@nfrastack.com>
#
# SPDX-License-Identifier: MIT

ARG \
    BASE_IMAGE

FROM ${BASE_IMAGE}

LABEL \
        org.opencontainers.image.title="Matrix Authentication Service" \
        org.opencontainers.image.description="Helper for authentication for Matrix HomeserversProxy to your Matrix Homeserver" \
        org.opencontainers.image.url="https://hub.docker.com/r/nfrastack/matrix-authentication-service" \
        org.opencontainers.image.documentation="https://github.com/nfrastack/container-matrix-authentication-service/blob/main/README.md" \
        org.opencontainers.image.source="https://github.com/nfrastack/container-matrix-authentication-service.git" \
        org.opencontainers.image.authors="Nfrastack <code@nfrastack.com>" \
        org.opencontainers.image.vendor="Nfrastack <https://www.nfrastack.com>" \
        org.opencontainers.image.licenses="MIT"

ARG \
    MAS_VERSION="v1.31.0" \
    MAS_REPO_URL="https://github.com/element-hq/matrix-authentication-service" \
 \
    GIT_SHA
COPY CHANGELOG.md /usr/src/container/CHANGELOG.md
COPY LICENSE /usr/src/container/LICENSE
COPY README.md /usr/src/container/README.md

ENV \
    IMAGE_NAME="nfrastack/matrix-authentication-service" \
    IMAGE_REPO_URL="https://github.com/nfrastack/container-matrix-authentication-service/"

RUN echo "" && \
    set -a && \
    eval "$(nfx info)" && \
    BUILD_ENV=" \
                ENABLE_NGINX=FALSE \
                NGINX_SITE_ENABLED=matrix_authentication_service \
                NGINX_CREATE_SAMPLE_HTML=FALSE \
              " \
              && \
    MAS_BUILD_DEPS_ALPINE=" \
                                curl \
                                #$nodejs \
                                #$npm \
                                #$rust \
                            " \
                            && \
    \
    MAS_BUILD_DEPS_DEBIAN=" \
                                curl \
                                git \
                            " \
                            && \
    MAS_RUN_DEPS_ALPINE=" \
                            gcompat \
                          " \
                          && \
    MAS_RUN_DEPS_DEBIAN=" \
                            " \
                            && \
    \

    nfx user add --uid 1000 --gid 1000 --group mas --home /dev/null --shell /sbin/nologin mas && \
    nfx build log image && \
    nfx package update && \
    nfx package upgrade && \
    nfx package install \
                    MAS_BUILD_DEPS \
                    MAS_RUN_DEPS \
                    && \
    mkdir /usr/src/mas && \
    curl -ssL "${MAS_REPO_URL}/releases/download/${MAS_VERSION}/mas-cli-${arch}-linux.tar.gz" | tar xvfz - --strip 1 -C /usr/src/mas/ && \
    mv /usr/src/mas/mas-cli /usr/local/bin/mas-cli && \
    chmod +x /usr/local/bin/mas-cli && \
    mkdir -p /container/data/mas && \
    mv /usr/src/mas/* /container/data/mas/ && \
    /usr/local/bin/mas-cli config generate > /container/data/mas/config.yaml.example && \
    chown -R mas:mas /container/data/mas && \
    nfx build log add "Matrix Authentication Service" "${MAS_VERSION}" "${MAS_REPO_URL}" && \
    nfx package cleanup && \
    nfx build sbom snapshot

COPY rootfs /

