FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
RUN apt-get update && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/*

COPY . /src
# Cherche le backend (requirements.txt + app/main.py) dans le dépôt ou dans n'importe quel ZIP
RUN set -e; \
    mkdir -p /tmp/x; \
    for z in /src/*.zip; do [ -f "$z" ] && unzip -oq "$z" -d "/tmp/x/$(basename "$z" .zip)" || true; done; \
    B=""; \
    for f in $(find /src /tmp/x -name requirements.txt | sort); do \
      d="$(dirname "$f")"; \
      if [ -f "$d/app/main.py" ]; then B="$d"; break; fi; \
    done; \
    [ -n "$B" ] || { echo "Backend introuvable. Contenu :"; find /src /tmp/x | head -60; exit 1; }; \
    echo "Backend trouvé : $B"; \
    cp -r "$B" /srv/ohmlab; \
    rm -rf /src /tmp/x

WORKDIR /srv/ohmlab
RUN pip install --no-cache-dir -r requirements.txt && mkdir -p data
EXPOSE 8000
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
