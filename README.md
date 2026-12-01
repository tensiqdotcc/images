<p align="center">
  <a href="https://tensiq.cc">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset=".github/assets/tensiq-dark.svg">
      <img src=".github/assets/tensiq-light.svg" alt="Tensiq" width="260">
    </picture>
  </a>
</p>

<p align="center">
  The machine images behind <a href="https://tensiq.cc">Tensiq</a>, GPUs by the second.<br>
  Ubuntu, CUDA and the apps you rent a GPU for, booted the same way on every host.
</p>

<p align="center">
  <a href="https://github.com/tensiqdotcc/images/actions/workflows/check.yml"><img alt="check" src="https://github.com/tensiqdotcc/images/actions/workflows/check.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="Apache-2.0" src="https://img.shields.io/badge/license-Apache--2.0-2E7DFF"></a>
  <a href="https://tensiq.cc/docs"><img alt="docs" src="https://img.shields.io/badge/docs-tensiq.cc-07090D"></a>
</p>

## Images

| Image    | Runs                                               | App ports |
| -------- | -------------------------------------------------- | --------- |
| `core`   | Ubuntu 24.04, CUDA 12.9 compiler, Python 3.12, SSH |           |
| `torch`  | PyTorch 2.13 for CUDA 12.9, JupyterLab, on `core`  | 8888      |
| `lab`    | JupyterLab alone, on `core`                        | 8888      |
| `chat`   | Ollama with Open WebUI in front, on `core`         | 8080      |
| `flow`   | ComfyUI with its manager, on `torch`               | 8188      |
| `canvas` | Stable Diffusion WebUI Forge, on `torch`           | 7860      |

Published as `ghcr.io/tensiqdotcc/images/<image>:<release>`, for `linux/amd64`. PyTorch for CUDA
12.9 carries kernels from Volta to Blackwell and runs on drivers from 525, so one image serves
every GPU from a V100 to a B200.

## Run one

```bash
docker run -d --gpus all -p 2222:22 -v tensiq-data:/mnt \
  -e PUBLIC_KEY="$(cat ~/.ssh/id_ed25519.pub)" \
  ghcr.io/tensiqdotcc/images/torch:r3

ssh -p 2222 -L 8888:localhost:8888 root@localhost   # then open http://localhost:8888
```

SSH takes keys only, and every app listens on `127.0.0.1`: you reach it through your SSH tunnel,
never from the open internet. A volume at `/mnt` becomes `/data`, where models and caches persist.

## What a machine does when it starts

1. **A clean start.** `init` boots the machine once per container start, then holds it under
   `tini` with nothing in the environment but its own settings: no key or password passed in at
   start is left in any process.
2. **Storage.** `/data` when a volume is mounted, `/workspace` when not; Hugging Face and app
   caches follow it.
3. **SSH.** Host keys are made if missing, our own `sshd` listens, and `authorized_keys` is kept to
   keys and their options.
4. **Apps.** Each script in `/opt/tensiq/app/services` runs under `supervise`, restarted with
   backoff and logged to `/var/log/tensiq/<name>.log`. On a stop, `hold` ends them in order so
   what they keep on `/data` is written out.
5. **A restart never touches your work.** First-start steps run once per container; a later start
   of the same machine is never refused and changes nothing you made.

## On the machine

```text
tensiq                 status: GPUs, stack, app, /data
tensiq gpu             check that the GPUs, driver and PyTorch run a kernel together
tensiq app logs        the app's log; `tensiq app restart` restarts it
tensiq version         this image's release, revision and versions
```

`pip install` works in `/opt/tensiq/env` and never replaces the image's PyTorch
(`/etc/tensiq/pip-constraints.txt`); `PIP_CONSTRAINT=/dev/null pip install …` overrides it once.

## Build

```bash
docker buildx build -f core/Dockerfile -t local/core:dev .
docker buildx build -f torch/Dockerfile --build-arg REGISTRY=local --build-arg RELEASE=dev -t local/torch:dev .
bash test/smoke.sh    # boots a slim core (no CUDA) and checks SSH, the banner, keys and restarts
```

Every version is pinned in its Dockerfile (`ARG`), apps by release or commit. Releases are tagged
`r1`, `r2`, …; the `images` workflow builds them in order and writes each digest to its summary.

## Operator hooks

An operator can add their own first-start check and upkeep in [`site/`](site/README.md). They are
mounted for one build step only, so nothing else from `site/` lands in an image layer.

## Contributing and security

Issues and pull requests are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). Report a
vulnerability privately as described in [SECURITY.md](SECURITY.md), never in a public issue.

## License

Apache-2.0, see [LICENSE](LICENSE). The images also contain third-party software under its own
licenses, listed in [NOTICE](NOTICE).
