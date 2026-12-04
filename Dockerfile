# Node.js (solo para copiar binario y npm)
FROM node:24-bookworm-slim AS node

# Rust (>= 1.99 requerido por Laravel Rust; "1" = última estable)
FROM rust:1-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    procps \
    git \
    unzip \
    xz-utils \
    curl \
    ca-certificates \
    pkg-config \
    libssl-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

WORKDIR /var/www/html

ARG UID=1000
ARG GID=1000

RUN groupadd -g ${GID} appuser && useradd -u ${UID} -g ${GID} -m appuser \
    && mkdir -p /home/appuser/.cargo /home/appuser/target \
    && chown -R appuser:appuser /var/www/html /home/appuser

RUN apt-get update \
    && install -d /usr/share/postgresql-common/pgdg \
    && curl -fsSL -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
        https://www.postgresql.org/media/keys/ACCC4CF8.asc \
    && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt bookworm-pgdg main" \
        > /etc/apt/sources.list.d/pgdg.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client-17 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER appuser

# Cargo y target fuera del proyecto (van en volúmenes nombrados)
ENV CARGO_HOME=/home/appuser/.cargo \
    CARGO_TARGET_DIR=/home/appuser/target \
    PATH="/home/appuser/.laravel/bin:/home/appuser/.cargo/bin:/usr/local/cargo/bin:${PATH}"

# Laravel CLI (instalador oficial)
RUN curl -fsSL https://laravel.com/install.sh | sh