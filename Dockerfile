FROM python:3.15.3-slim-trixie@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a

# Unbuffered logs reach `docker compose logs` immediately; the root filesystem
# is read-only at runtime, so skip writing bytecode caches.
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

WORKDIR /app
COPY requirements.txt .

# requirements.txt carries hashes, so pip verifies every package it installs.
# The app never runs pip, so remove it afterwards: its bundled libraries (such as
# setuptools) otherwise ship in the image and fail the security scan.
RUN pip3 install --no-cache-dir --require-hashes -r requirements.txt \
    && pip3 uninstall --yes pip \
    && useradd --system --no-create-home --uid 10001 app

COPY app.py gunicorn_config.py ./

USER 10001

EXPOSE 8085

CMD ["gunicorn", "--config", "gunicorn_config.py", "app:app"]
