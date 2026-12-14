FROM python:3.15.2-slim-trixie@sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e

# Unbuffered logs reach `docker compose logs` immediately; the root filesystem
# is read-only at runtime, so skip writing bytecode caches.
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

WORKDIR /app
COPY requirements.txt .

# requirements.txt carries hashes, so pip verifies every package it installs.
RUN pip3 install --no-cache-dir --require-hashes -r requirements.txt \
    && useradd --system --no-create-home --uid 10001 app

COPY app.py gunicorn_config.py ./

USER 10001

EXPOSE 8085

CMD ["gunicorn", "--config", "gunicorn_config.py", "app:app"]
