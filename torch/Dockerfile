# syntax=docker/dockerfile:1.7
# Tensiq Torch: PyTorch for CUDA 12.9 (Hopper to Blackwell, drivers from 525) with JupyterLab.
ARG REGISTRY=registry.invalid/tensiq
ARG RELEASE=r1
FROM ${REGISTRY}/core:${RELEASE}
ARG RELEASE=r1
ARG REVISION=dev
ARG BUILT=unknown
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ARG TORCH=2.13.0
ARG TORCH_INDEX=https://download.pytorch.org/whl/cu129
ARG JUPYTERLAB=4.6.6
ARG IPYWIDGETS=8.1.9

RUN pip install --no-cache-dir "torch==${TORCH}" torchvision torchaudio --index-url "${TORCH_INDEX}" \
 && pip freeze | grep -iE '^(torch|torchvision|torchaudio|triton)==' > /etc/tensiq/pip-constraints.txt \
 && pip install --no-cache-dir "jupyterlab==${JUPYTERLAB}" "ipywidgets==${IPYWIDGETS}" \
 && /opt/tensiq/bin/stamp image=torch app=pytorch python_bin=/opt/tensiq/env/bin/python \
      torch="$(python -c 'import torch; print(torch.__version__.split("+")[0])')" \
      torch_cuda="$(python -c 'import torch; print(torch.version.cuda)')"

COPY shared/jupyter/ /opt/tensiq/app/
COPY torch/app/ /opt/tensiq/app/
RUN chmod -R 755 /opt/tensiq/app/services && { [ ! -x /opt/tensiq/once/guard ] || /opt/tensiq/once/guard --quiet; }

LABEL org.opencontainers.image.title="Tensiq Torch" \
      org.opencontainers.image.description="PyTorch and JupyterLab on a Tensiq GPU machine." \
      org.opencontainers.image.vendor="Tensiq" \
      org.opencontainers.image.url="https://tensiq.cc" \
      org.opencontainers.image.documentation="https://tensiq.cc/docs" \
      org.opencontainers.image.version="${RELEASE}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.created="${BUILT}" \
      com.tensiq.image="torch"
