# python-runtime: a small, reusable multi-arch base image — python:3.15-slim with
# requests + cryptography preinstalled. Intended for scripts / Kubernetes CronJobs that
# make authenticated HTTPS/API calls without a runtime `pip install` (which fails on
# clusters that restrict egress to PyPI). Consumers provide their own script and command.
FROM python:3.15-slim

LABEL org.opencontainers.image.source="https://github.com/Marck/python-runtime" \
      org.opencontainers.image.description="python:3.15-slim with requests + cryptography preinstalled" \
      org.opencontainers.image.licenses="MIT"

# Versions live in requirements.txt, so Renovate can update them. The import check
# stops a broken update from being published, on every architecture.
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
 && python -c 'import requests; from cryptography.hazmat.primitives.ciphers import Cipher' \
 && rm -rf /root/.cache /tmp/requirements.txt

# No ENTRYPOINT/CMD override — inherits the python base default. Consumers set their own
# command (e.g. a chart's `command: ["python", "/scripts/app.py"]`).
