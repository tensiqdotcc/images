# syntax=docker/dockerfile:1.7
# Tensiq Chat: Ollama for open models, with Open WebUI in front.
ARG REGISTRY=registry.invalid/tensiq
ARG RELEASE=r1
FROM ${REGISTRY}/core:${RELEASE}
ARG RELEASE=r1
ARG REVISION=dev
ARG BUILT=unknown
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ARG UBUNTU_MIRROR=
ARG OLLAMA=0.40.17
ARG OLLAMA_SHA256=1df9d6228bac5a22e420b242708c0d10e5b886db97bab99d446a41760f4e79af
ARG OPENWEBUI=0.13.3

RUN apt-fetch && apt-get install --yes --no-install-recommends zstd && apt-fetch --restore && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL "https://github.com/ollama/ollama/releases/download/v${OLLAMA}/ollama-linux-amd64.tar.zst" -o /tmp/ollama.tar.zst \
 && echo "${OLLAMA_SHA256}  /tmp/ollama.tar.zst" | sha256sum --check --quiet - \
 && tar --zstd -xf /tmp/ollama.tar.zst -C /usr && rm /tmp/ollama.tar.zst \
 && test -x /usr/bin/ollama

RUN python3 -m venv /opt/tensiq/apps/webui \
 && /opt/tensiq/apps/webui/bin/pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu \
 && /opt/tensiq/apps/webui/bin/pip install --no-cache-dir "open-webui==${OPENWEBUI}" \
 && /opt/tensiq/bin/stamp image=chat app=ollama ollama="${OLLAMA}" open_webui="${OPENWEBUI}"

COPY chat/app/ /opt/tensiq/app/
RUN chmod -R 755 /opt/tensiq/app/services /opt/tensiq/app/env && { [ ! -x /opt/tensiq/once/guard ] || /opt/tensiq/once/guard --quiet; }

LABEL org.opencontainers.image.title="Tensiq Chat" \
      org.opencontainers.image.description="Ollama and Open WebUI on a Tensiq GPU machine." \
      org.opencontainers.image.vendor="Tensiq" \
      org.opencontainers.image.url="https://tensiq.cc" \
      org.opencontainers.image.documentation="https://tensiq.cc/docs" \
      org.opencontainers.image.version="${RELEASE}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.created="${BUILT}" \
      com.tensiq.image="chat"
