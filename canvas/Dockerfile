# syntax=docker/dockerfile:1.7
# Tensiq Canvas: Stable Diffusion WebUI Forge, on Tensiq Torch.
ARG REGISTRY=registry.invalid/tensiq
ARG RELEASE=r1
FROM ${REGISTRY}/torch:${RELEASE}
ARG RELEASE=r1
ARG REVISION=dev
ARG BUILT=unknown
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
# Stable Diffusion WebUI Forge (the maintained "neo" line), by its commit.
ARG FORGE=6d5aa3bc0c9316a0764a4b61ea76835fb4d82fb1

# Its own environment, so its pinned packages never disturb the machine's Python; the machine's
# PyTorch is seen through one path file, so there is one PyTorch, the one built for these GPUs.
RUN git init --quiet /opt/tensiq/apps/forge \
 && cd /opt/tensiq/apps/forge \
 && git remote add origin https://github.com/Haoming02/sd-webui-forge-classic.git \
 && git fetch --quiet --depth 1 origin "${FORGE}" && git checkout --quiet FETCH_HEAD \
 && python3 -m venv venv \
 && echo "$(/opt/tensiq/env/bin/python -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])')" \
      > "$(venv/bin/python -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])')/machine.pth" \
 && venv/bin/python -c 'import torch, torchvision' \
 && mkdir -p /tmp/forge-seed \
 && venv/bin/python launch.py --skip-torch-cuda-test --skip-python-version-check --exit --data-dir /tmp/forge-seed \
 && test "$(venv/bin/python -c 'import torch; print(torch.__version__)')" = "$(/opt/tensiq/env/bin/python -c 'import torch; print(torch.__version__)')" \
 && rm -rf /tmp/forge-seed /opt/tensiq/app/services/jupyter \
 && /opt/tensiq/bin/stamp image=canvas app=stable-diffusion python_bin=/opt/tensiq/apps/forge/venv/bin/python forge="${FORGE:0:8}"

COPY canvas/app/ /opt/tensiq/app/
RUN chmod -R 755 /opt/tensiq/app/services && { [ ! -x /opt/tensiq/once/guard ] || /opt/tensiq/once/guard --quiet; }

LABEL org.opencontainers.image.title="Tensiq Canvas" \
      org.opencontainers.image.description="Stable Diffusion WebUI Forge on a Tensiq GPU machine." \
      org.opencontainers.image.vendor="Tensiq" \
      org.opencontainers.image.url="https://tensiq.cc" \
      org.opencontainers.image.documentation="https://tensiq.cc/docs" \
      org.opencontainers.image.version="${RELEASE}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.created="${BUILT}" \
      com.tensiq.image="canvas"
