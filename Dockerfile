# syntax=docker/dockerfile:1.7
#
# oc-base: imagen genérica de desarrollo con OpenCode + pnpm.
# Sin nada específico de ningún proyecto.
#
#   docker build -t oc-base:1 .
#
FROM node:24-bookworm-slim

ARG OPENCODE_VERSION=2.2.0
ARG PNPM_VERSION=11.24.0
ARG TARGETARCH

ENV DEBIAN_FRONTEND=noninteractive \
    HOME=/home/node

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      git \
      jq \
      less \
      libstdc++6 \
      openssh-client \
      procps \
      ripgrep \
      unzip \
 && rm -rf /var/lib/apt/lists/*

# Herramientas globales en /usr/local (root). Se instalan ANTES de cambiar
# el prefijo de npm, para que el usuario 'node' no necesite escribirlas.
#
# @opencode/cli es un wrapper con 12 binarios opcionales (uno por plataforma,
# ~250 MB cada uno) y npm no filtra bien: acaba instalando varios. Instalamos
# directamente el paquete de la plataforma y lo exponemos con un symlink.
RUN case "$TARGETARCH" in \
      amd64) pkg="@opencode/cli-linux-x64" ;; \
      arm64) pkg="@opencode/cli-linux-arm64" ;; \
      *) echo "arquitectura no soportada: $TARGETARCH" >&2; exit 1 ;; \
    esac \
 && echo "opencode platform package: ${pkg}@${OPENCODE_VERSION}" \
 && npm install -g --prefix /usr/local --no-fund --no-audit \
      "pnpm@${PNPM_VERSION}" \
      "${pkg}@${OPENCODE_VERSION}" \
 && ln -sf "/usr/local/lib/node_modules/${pkg}/bin/opencode" /usr/local/bin/opencode \
 && npm cache clean --force \
 && node --version \
 && pnpm --version \
 && opencode --version

# A partir de aquí, los `npm install -g` y `pnpm add -g` del usuario 'node'
# van a su propio home, sin necesidad de root.
#
# npm_config_store_dir: sin esto, pnpm crea `.pnpm-store` DENTRO del proyecto
# montado (lo elige por unidad de disco). Así el store va siempre al volumen.
ENV NPM_CONFIG_PREFIX=/home/node/.local \
    PNPM_HOME=/home/node/.local/share/pnpm \
    PNPM_CONFIG_STORE_DIR=/home/node/.local/share/pnpm/store \
    PATH=/home/node/.local/bin:/home/node/.local/share/pnpm/bin:$PATH

RUN mkdir -p \
      /workspace \
      /workspace/node_modules \
      /home/node/.local/share/opencode \
      /home/node/.local/share/pnpm/store \
      /home/node/.config/opencode \
      /home/node/.local/state \
      /home/node/.cache \
      /home/node/.npm \
 && printf 'store-dir=/home/node/.local/share/pnpm/store\n' > /home/node/.npmrc \
 && chown -R node:node \
      /workspace \
      /home/node/.local \
      /home/node/.config \
      /home/node/.cache \
      /home/node/.npm \
      /home/node/.npmrc \
 && git config --system --add safe.directory '*' \
 && git config --system core.autocrlf input

COPY <<'EOF' /usr/local/bin/entrypoint.sh
#!/usr/bin/env bash
set -euo pipefail

# Instala dependencias si el directorio de trabajo actual es un proyecto pnpm.
# Docker ya sitúa el proceso en el WORKDIR (o en el -w indicado), así que
# funciona igual con /workspace, /app o cualquier otra ruta.
if [ -f pnpm-lock.yaml ]; then
  lock_hash="$(sha256sum pnpm-lock.yaml | cut -d' ' -f1)"
  installed_hash="$(cat node_modules/.lock-hash 2>/dev/null || true)"

  if [ "$lock_hash" != "$installed_hash" ]; then
    echo "[entrypoint] dependencias desactualizadas, ejecutando pnpm install..."
    pnpm install --frozen-lockfile --prefer-offline
    mkdir -p node_modules
    printf '%s' "$lock_hash" > node_modules/.lock-hash
  fi
fi

exec "$@"
EOF

RUN chmod 755 /usr/local/bin/entrypoint.sh

WORKDIR /workspace
USER node

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
