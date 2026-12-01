# syntax=docker/dockerfile:1.7
# Tensiq Core: the base of every Tensiq machine. Ubuntu, the CUDA compiler and headers, Python
# in its own environment, SSH, and the Tensiq boot and `tensiq` command.
FROM ubuntu:26.04

ARG CUDA=12.9
ARG RELEASE=r1
ARG REVISION=dev
ARG BUILT=unknown
ARG SLIM=0
ARG CUDA_KEYRING_SHA256=d2a6b11c096396d868758b86dab1823b25e14d70333f1dfa74da5ddaf6a06dba
ARG UV=0.13.8
ARG HF_HUB=2.4.0
ARG UBUNTU_MIRROR=

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# A mirror for the build only (UBUNTU_MIRROR), and an update that survives a flaky network.
COPY rootfs/usr/local/sbin/apt-fetch /usr/local/sbin/apt-fetch
RUN apt-fetch \
 && apt-get install --yes --no-install-recommends \
      ca-certificates curl wget gnupg git git-lfs jq less nano vim-tiny tmux htop rsync zip unzip \
      procps psmisc iproute2 iputils-ping lsof pciutils util-linux tzdata \
      openssh-server openssh-client tini \
      python3 python3-venv python3-dev \
 && if [ "$SLIM" != 1 ]; then \
      apt-get install --yes --no-install-recommends \
        build-essential cmake ninja-build pkg-config nvtop ffmpeg \
        libgl1 libglib2.0-0 libsm6 libxext6 libxrender1 libegl1 libxkbcommon0 \
      && . /etc/os-release \
      && curl -fsSL "https://developer.download.nvidia.com/compute/cuda/repos/ubuntu${VERSION_ID//./}/x86_64/cuda-keyring_1.1-1_all.deb" -o /tmp/keyring.deb \
      && echo "${CUDA_KEYRING_SHA256}  /tmp/keyring.deb" | sha256sum --check --quiet - \
      && dpkg -i /tmp/keyring.deb && rm /tmp/keyring.deb \
      && apt-fetch \
      && V="${CUDA//./-}" \
      && apt-get install --yes --no-install-recommends \
           "cuda-compiler-$V" "cuda-cudart-dev-$V" "cuda-driver-dev-$V" "cuda-nvrtc-dev-$V" \
           "cuda-nvtx-$V" "cuda-nvml-dev-$V" "cuda-profiler-api-$V" "libcublas-dev-$V" \
      && ln -sfn "/usr/local/cuda-$CUDA" /usr/local/cuda \
      && find "/usr/local/cuda-$CUDA/lib64/" -maxdepth 1 -name '*.a' \
           ! -name libcudart_static.a ! -name libcudadevrt.a ! -name libculibos.a -delete; \
    fi \
 && git lfs install --system \
 && { userdel --remove ubuntu 2>/dev/null || true; } \
 && apt-get autoremove --yes && apt-get clean && apt-fetch --restore \
 && rm -rf /var/lib/apt/lists/* /etc/update-motd.d/* /etc/legal /etc/ssh/ssh_host_* \
 && : > /etc/motd

COPY rootfs/ /

RUN python3 -m venv /opt/tensiq/env \
 && /opt/tensiq/env/bin/pip install --no-cache-dir --upgrade pip setuptools wheel \
 && /opt/tensiq/env/bin/pip install --no-cache-dir "uv==${UV}" "huggingface_hub==${HF_HUB}" packaging ninja \
 && chmod 755 /opt/tensiq/bin/* \
 && ln -sfn /opt/tensiq/bin/tensiq /usr/local/bin/tensiq \
 && mkdir -p /run/sshd /workspace /var/log/tensiq /root/.ssh && chmod 700 /root/.ssh \
 && printf '\n[ -r /opt/tensiq/share/shell.sh ] && . /opt/tensiq/share/shell.sh\n' | tee -a /etc/bash.bashrc >> /root/.bashrc \
 && echo "$RELEASE" > /etc/tensiq/release \
 && /opt/tensiq/bin/stamp family=Tensiq image=core release="$RELEASE" revision="$REVISION" built="$BUILT" \
      ubuntu=24.04 cuda="$CUDA" python="$(python3 -c 'import sys;print("%d.%d" % sys.version_info[:2])')"

# An operator's own hooks (site/, see its README), mounted for this step only: what is installed
# stays, nothing else from site/ lands in a layer.
RUN --mount=type=bind,source=site,target=/tmp/site \
    if [ -d /tmp/site/once ]; then install -d -m 700 /opt/tensiq/once && cp -a /tmp/site/once/. /opt/tensiq/once/; fi \
 && if [ -f /tmp/site/settle ]; then install -D -m 755 /tmp/site/settle /opt/tensiq/site/settle; fi \
 && if [ -x /opt/tensiq/once/guard ]; then /opt/tensiq/once/guard --quiet; fi

ENV PATH=/opt/tensiq/env/bin:/usr/local/cuda/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    VIRTUAL_ENV=/opt/tensiq/env \
    CUDA_HOME=/usr/local/cuda \
    NVIDIA_DRIVER_CAPABILITIES=all

LABEL org.opencontainers.image.title="Tensiq Core" \
      org.opencontainers.image.description="The base of every Tensiq GPU machine." \
      org.opencontainers.image.vendor="Tensiq" \
      org.opencontainers.image.url="https://tensiq.cc" \
      org.opencontainers.image.documentation="https://tensiq.cc/docs" \
      org.opencontainers.image.version="${RELEASE}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.created="${BUILT}" \
      com.tensiq.image="core"

WORKDIR /root
EXPOSE 22
STOPSIGNAL SIGTERM
ENTRYPOINT ["/opt/tensiq/bin/init"]
CMD ["sleep", "infinity"]
