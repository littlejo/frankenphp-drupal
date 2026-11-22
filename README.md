# Drupal + FrankenPHP

Demo for the talk **"Containeriser une app PHP avec FrankenPHP"** (DevFest Dijon 2026).

A Drupal site in **a single container**: [FrankenPHP](https://frankenphp.dev) replaces the nginx + PHP-FPM pair.

```
browser ──▶ :8000 ──▶ [ FrankenPHP (Caddy + PHP) + Drupal ] ──▶ [ PostgreSQL ]
```

## Getting started

Requirements: Docker with Docker Compose.

```sh
cp .env.example .env
docker compose up --build
```

Then open http://localhost:8000 and follow the Drupal installer.
At the "Database configuration" step, choose **PostgreSQL** (the host is under "Advanced options"):

| Field         | Value      |
|---------------|------------|
| Database name | `drupal`   |
| Username      | `drupal`   |
| Password      | `drupal`   |
| Host          | `postgres` |

> ⚠️ This is a demo: the database is **not persisted**.
> After a `docker compose down`, Drupal has to be installed again.

With [mise](https://mise.jdx.dev), the same commands are available as tasks:

```sh
mise tasks       # list tasks
mise run build   # build the image
mise run up      # start Drupal and PostgreSQL
mise run logs    # follow FrankenPHP logs
mise run down    # stop everything (the database is lost)
```

## What's inside

### `Dockerfile`

Multi-stage build based on the official `dunglas/frankenphp` image:

1. **base**: FrankenPHP image + PHP extensions required by Drupal (`install-php-extensions`);
2. **init**: generates a `drupal/recommended-project` project to get `composer.json` / `composer.lock`;
3. **build**: `composer install --no-dev`;
4. **runtime**: final image, containing only the built application (no Composer).

> In a real application, `composer.json` and `composer.lock` are versioned with the code:
> the **init** stage only exists for the demo.

### `compose.yaml`

FrankenPHP is configured through **environment variables**, with no configuration file to write:

| Variable                        | Purpose                                                                      |
|---------------------------------|------------------------------------------------------------------------------|
| `SERVER_ROOT`                   | web root (`/app/web` for Drupal)                                             |
| `SERVER_NAME`                   | `:80`: plain HTTP, no automatic TLS (behind a reverse proxy / Ingress)       |
| `CADDY_SERVER_EXTRA_DIRECTIVES` | extra Caddy directives (here: JSON access logs on standard output)          |

## Going further

- FrankenPHP documentation: https://frankenphp.dev/docs/
- FrankenPHP in production (non-root user, etc.): https://frankenphp.dev/docs/docker/
- My blog: https://blog.littlejo.link/
