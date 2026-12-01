# syntax=docker/dockerfile:1.7
# Tensiq Flow: ComfyUI with its manager, on Tensiq Torch.
ARG REGISTRY=registry.invalid/tensiq
ARG RELEASE=r1
FROM ${REGISTRY}/torch:${RELEASE}
ARG RELEASE=r1
ARG REVISION=dev
ARG BUILT=unknown
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
# ComfyUI v0.46.0, by its commit.
ARG COMFYUI=a277b5bf213e8a44fa34817b7770b54f86ef4cea

RUN git init --quiet /opt/tensiq/apps/comfyui \
 && cd /opt/tensiq/apps/comfyui \
 && git remote add origin https://github.com/Comfy-Org/ComfyUI.git \
 && git fetch --quiet --depth 1 origin "${COMFYUI}" && git checkout --quiet FETCH_HEAD \
 && pip install --no-cache-dir -r requirements.txt -r manager_requirements.txt \
 && rm -rf /opt/tensiq/app/services/jupyter \
 && /opt/tensiq/bin/stamp image=flow app=comfyui comfyui="${COMFYUI:0:8}"

COPY flow/app/ /opt/tensiq/app/
RUN chmod -R 755 /opt/tensiq/app/services && { [ ! -x /opt/tensiq/once/guard ] || /opt/tensiq/once/guard --quiet; }

LABEL org.opencontainers.image.title="Tensiq Flow" \
      org.opencontainers.image.description="ComfyUI on a Tensiq GPU machine." \
      org.opencontainers.image.vendor="Tensiq" \
      org.opencontainers.image.url="https://tensiq.cc" \
      org.opencontainers.image.documentation="https://tensiq.cc/docs" \
      org.opencontainers.image.version="${RELEASE}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.created="${BUILT}" \
      com.tensiq.image="flow"
