# syntax=docker/dockerfile:1
ARG NODE_IMAGE=docker.io/library/node:24-bookworm-slim
FROM ${NODE_IMAGE}

ARG ORCA_TAG
ARG ORCA_SHA256
ARG OMP_TAG
ARG OMP_SHA256
ARG CODEX_VERSION
ARG CURSOR_VERSION

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git openssh-client procps socat \
    && rm -rf /var/lib/apt/lists/*

RUN set -eu; \
    curl -fsSL --retry 3 --proto '=https' --proto-redir '=https' \
      "https://github.com/stablyai/orca/releases/download/${ORCA_TAG}/orca-server-linux-x64.tar.gz" -o /tmp/orca.tar.gz; \
    echo "${ORCA_SHA256}  /tmp/orca.tar.gz" | sha256sum --check; \
    mkdir /opt/orca-server; \
    tar -xzf /tmp/orca.tar.gz -C /opt/orca-server --strip-components=1; \
    rm /tmp/orca.tar.gz; \
    curl -fsSL --retry 3 "https://raw.githubusercontent.com/stablyai/orca/${ORCA_TAG}/LICENSE" -o /opt/orca-server/LICENSE; \
    curl -fsSL --retry 3 --proto '=https' --proto-redir '=https' \
      "https://github.com/can1357/oh-my-pi/releases/download/${OMP_TAG}/omp-linux-x64" -o /tmp/omp; \
    echo "${OMP_SHA256}  /tmp/omp" | sha256sum --check; \
    install -m 0755 /tmp/omp /usr/local/bin/omp; \
    rm /tmp/omp; \
    mkdir -p /usr/local/share/doc/oh-my-pi; \
    curl -fsSL --retry 3 "https://github.com/can1357/oh-my-pi/releases/download/${OMP_TAG}/LICENSE" \
      -o /usr/local/share/doc/oh-my-pi/LICENSE; \
    npm install --global "@openai/codex@${CODEX_VERSION}"; \
    npm cache clean --force; \
    install -d -o node -g node -m 0750 /run/orca-relay /home/node/workspaces

COPY --chmod=0755 entrypoint.sh install-cursor-agent /usr/local/bin/
RUN ln -s /home/node/.local/bin/cursor-agent /usr/local/bin/cursor-agent \
    && ln -s /home/node/.local/bin/cursor-agent /usr/local/bin/agent

ENV PATH=/opt/orca-server/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/node/.local/bin \
    HOME=/home/node \
    CURSOR_VERSION=${CURSOR_VERSION} \
    ORCA_BACKGROUND_LAUNCH=1 \
    ORCA_SERVE_RUNTIME=orcad

USER node
WORKDIR /home/node
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["serve", "--bind", "127.0.0.1", "--port", "6768", "--refuse-public", "--no-pairing"]
