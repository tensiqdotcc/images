# Security

## Report a vulnerability

Report it privately through GitHub: **Security → Report a vulnerability** on this repository.
Please do not open a public issue. Include the image and release (`tensiq version` prints both),
what you did and what happened. We aim to reply within three working days and to fix confirmed
issues in the next release.

## In scope

The images and everything in this repository: boot and init, SSH setup, `authorized_keys`
handling, app services and their network exposure, and the build workflows.

A problem in an upstream project (Ubuntu, CUDA, PyTorch, Ollama, Open WebUI, ComfyUI, Forge)
belongs to that project; tell us too if our images are affected and we will update them.

## Supported releases

Only the latest release (`rN`) receives fixes. Pin images by digest and move to new releases.
