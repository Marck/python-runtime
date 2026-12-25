# python-runtime

A small, reusable **multi-arch** container image: `python:3.15-slim` with
[`requests`](https://pypi.org/project/requests/) and
[`cryptography`](https://pypi.org/project/cryptography/) preinstalled.

Intended as a runtime for scripts and Kubernetes CronJobs that make authenticated
HTTPS / API calls **without a runtime `pip install`** — which is slow on every start and
fails outright on clusters that restrict egress to PyPI.

## Image

- `ghcr.io/marck/python-runtime:1.2.0` (and `:latest`): **public**, no pull secret needed
- Platforms: `linux/amd64`, `linux/arm64`

## Contents

- Python: the base image in the [`Dockerfile`](Dockerfile)
- `requests` and `cryptography`: the versions in [`requirements.txt`](requirements.txt)

## Usage

Run a script mounted at runtime (e.g. from a Kubernetes ConfigMap):

```yaml
image: ghcr.io/marck/python-runtime:1.2.0
command: ["python", "/scripts/app.py"]
```

Or extend it in your own image:

```dockerfile
FROM ghcr.io/marck/python-runtime:1.2.0
COPY app.py /app/app.py
CMD ["python", "/app/app.py"]
```

## Build / publish

CI ([`.github/workflows/build.yml`](.github/workflows/build.yml)) builds and pushes both
architectures on any change to the `Dockerfile`, `requirements.txt` or the workflow, and on
manual dispatch. It does not push an image with a critical vulnerability that has a fix
([shared actions](https://github.com/Marck/actions)). A weekly check scans the published image
for high and critical vulnerabilities that have a fix: it starts a rebuild without the build
cache for system packages, and opens an issue for anything else.
Tick a box in that issue to let Renovate install an update it is holding back; `renovate.yml`
passes it on.

Renovate updates the packages in `requirements.txt`: minor and patch versions by itself once the
build passes, major versions through a PR. The image tag stays the same for these updates, so pin
the digest to follow them.

Locally (podman, multi-arch):

```bash
podman build --platform linux/amd64,linux/arm64 \
  --manifest ghcr.io/marck/python-runtime:1.2.0 -f Dockerfile .
podman manifest push --all ghcr.io/marck/python-runtime:1.2.0 \
  docker://ghcr.io/marck/python-runtime:1.2.0
```
