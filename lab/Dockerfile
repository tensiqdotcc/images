# syntax=docker/dockerfile:1.7
# Tensiq Lab: JupyterLab, nothing else installed.
ARG REGISTRY=registry.invalid/tensiq
ARG RELEASE=r1
FROM ${REGISTRY}/core:${RELEASE}
ARG RELEASE=r1
ARG REVISION=dev
ARG BUILT=unknown
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ARG JUPYTERLAB=4.6.6
ARG IPYWIDGETS=8.1.9

RUN pip install --no-cache-dir "jupyterlab==${JUPYTERLAB}" "ipywidgets==${IPYWIDGETS}" \
 && /opt/tensiq/bin/stamp image=lab app=jupyter

COPY shared/jupyter/ /opt/tensiq/app/
COPY lab/app/ /opt/tensiq/app/
RUN chmod -R 755 /opt/tensiq/app/services && { [ ! -x /opt/tensiq/once/guard ] || /opt/tensiq/once/guard --quiet; }

LABEL org.opencontainers.image.title="Tensiq Lab" \
      org.opencontainers.image.description="JupyterLab on a Tensiq GPU machine." \
      org.opencontainers.image.vendor="Tensiq" \
      org.opencontainers.image.url="https://tensiq.cc" \
      org.opencontainers.image.documentation="https://tensiq.cc/docs" \
      org.opencontainers.image.version="${RELEASE}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.created="${BUILT}" \
      com.tensiq.image="lab"
