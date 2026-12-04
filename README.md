# Laravel Rust Template

Plantilla base para iniciar proyectos con **Laravel Rust + Inertia + React + TypeScript**, lista para desarrollo con Docker.

Incluye:

- **app**: contenedor Rust/Node con `laravel dev` (server + queue + Vite)
- **nginx**: puerta de entrada HTTP en el puerto `80`
- **db**: PostgreSQL 17
- **redis**: Redis 7

## Requisitos

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/) (plugin `docker compose`)

## Estructura

```text
.
├── compose.yml
├── Dockerfile
├── nginx/
│   └── default.conf
├── .env                 # variables usadas por Docker/compose
├── .env.example
└── laravel-rust/        # aplicación Laravel Rust
    ├── src/
    ├── resources/
    ├── public/
    ├── package.json
    ├── Cargo.toml
    ├── node_modules/    # dependencias JS en el proyecto
    ├── target/          # artefactos Cargo en el proyecto (se genera)
    └── .cargo-home/     # cache/registro Cargo en el proyecto (se genera)
```

> `node_modules`, `target` y `.cargo-home` se guardan dentro de `laravel-rust/` para que puedas ver las dependencias desde el explorador de archivos. No se usan volúmenes aparte para esto.

## 1. Configurar variables de entorno

Copia el archivo de ejemplo y ajusta los valores necesarios:

```bash
cp .env.example .env
```

Variables importantes a revisar:

```env
# Docker / permisos
USER_UID=1000
USER_GID=1000
NGINX_PORT=80
RESTART_POLICY=no

# App
APP_NAME=Laravel-Rust
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost
SERVER_HOST=0.0.0.0
SERVER_PORT=8000

# Base de datos
DB_CONNECTION=postgres
DB_HOST=db
DB_PORT=5432
DB_DATABASE=laravel-rust
DB_USERNAME=root
DB_PASSWORD=root

# Redis
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_PASSWORD=root
```

> Si tu usuario de Linux no es `1000:1000`, cambia `USER_UID` y `USER_GID` para evitar problemas de permisos en archivos creados por el contenedor.

Para obtener tu UID/GID:

```bash
id -u
id -g
```

## 2. Levantar el proyecto

Desde la raíz del template:

```bash
docker compose up -d --build
```

La primera vez puede tardar varios minutos porque:

- se construye la imagen Docker;
- Cargo descarga y compila dependencias Rust;
- Vite/NPM preparan el entorno de desarrollo.

Revisa los logs mientras arranca:

```bash
docker compose logs -f app
```

Cuando veas algo como:

```text
[server] Server running at `http://0.0.0.0:8000`. Press Ctrl+C to stop.
[vite]   VITE+ ... ready ...
```

la app ya está levantada.

## 3. Instalar dependencias (si hace falta)

Normalmente no necesitas instalar nada manualmente: el contenedor ya trae Node/NPM y `laravel dev` levanta el proyecto. Si cambiaste dependencias o falta `node_modules`, ejecuta:

```bash
docker compose exec app npm install
```

Para dependencias Rust, Cargo las descarga automáticamente al compilar. Si quieres forzar la descarga/compilación:

```bash
docker compose exec app cargo fetch
docker compose exec app cargo build
```

## 4. Ejecutar migraciones

Con los contenedores arriba, ejecuta:

```bash
docker compose exec app laravel migrate
```

Si el CLI `laravel` no estuviera disponible, puedes usar:

```bash
docker compose exec app cargo run -- migrate
```

## 5. Abrir la aplicación

- App (vía Nginx): [http://localhost](http://localhost)
- Vite dev server: [http://localhost:5173](http://localhost:5173)
- PostgreSQL: `localhost:5432`
- Redis: interno en Docker (`redis:6379`)

## Comandos útiles

```bash
# Ver estado de contenedores
docker compose ps

# Ver logs de la app
docker compose logs -f app

# Ver logs de todos los servicios
docker compose logs -f

# Entrar al contenedor
docker compose exec app bash

# Ejecutar comandos Laravel Rust
docker compose exec app laravel route:list
docker compose exec app laravel migrate

# Ejecutar tests
docker compose exec app cargo test

# Verificar frontend
docker compose exec app npm run types:check

# Detener servicios
docker compose down

# Detener y borrar volúmenes de datos (Postgres/Redis)
docker compose down -v
```

## Desarrollo

El código de la app está en `laravel-rust/` y se monta dentro del contenedor en `/var/www/html`.

- Cambios en `src/`, `Cargo.toml`, `Cargo.lock` o `.env`: `nodemon` reinicia el proceso de Rust.
- Cambios en `resources/`: Vite recarga el frontend.
- Dependencias JS: quedan en `laravel-rust/node_modules`.
- Dependencias/compilación Rust: quedan en `laravel-rust/.cargo-home` y `laravel-rust/target`.

## Notas

- Nginx actúa como puerta de entrada y reenvía a la app Rust en `app:8000`.
- La app escucha en `0.0.0.0:8000` dentro de Docker (`SERVER_HOST=0.0.0.0`).
- Si cambias configuración de Docker, Dockerfile o variables de entorno, reconstruye con:

```bash
docker compose up -d --build
```
