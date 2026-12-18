FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
RUN apt-get update && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/*

COPY . /src
# Cas 1 : dossier backend/ présent dans le dépôt. Cas 2 : backend dans un ZIP à la racine.
RUN set -e; \
    if [ -f /src/backend/requirements.txt ]; then \
      B=/src/backend; \
    else \
      mkdir -p /tmp/x; \
      for z in /src/*.zip; do unzip -oq "$z" -d "/tmp/x/$(basename "$z" .zip)" || true; done; \
      B="$(dirname "$(find /tmp/x -path '*/backend/requirements.txt' | head -1)")"; \
    fi; \
    test -f "$B/requirements.txt" || { echo "Backend introuvable"; exit 1; }; \
    cp -r "$B" /srv/ohmlab 2>/dev/null || { mkdir -p /srv && cp -r "$B" /srv/ohmlab; }; \
    rm -rf /src /tmp/x

WORKDIR /srv/ohmlab
RUN pip install --no-cache-dir -r requirements.txt && mkdir -p data
EXPOSE 8000
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
