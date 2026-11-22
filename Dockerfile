# --- base: FrankenPHP (Caddy + PHP) + the PHP extensions Drupal needs ---
FROM dunglas/frankenphp:1.14-php8.5 AS base

# Helper shipped with the image: installs PHP extensions in one command
RUN install-php-extensions \
    pdo_pgsql \
    gd \
    intl \
    zip

WORKDIR /app

# --- build-base: base + Composer (build stages only, not in the final image) ---
FROM base AS build-base

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# --- init: demo only, generates a Drupal project to get composer.json/composer.lock ---
# In a real application, these files are versioned with the code.
FROM build-base AS init

RUN composer create-project drupal/recommended-project /app-init

# --- build: installs the application dependencies ---
FROM build-base AS build

COPY --from=init /app-init/composer.json /app
COPY --from=init /app-init/composer.lock /app

RUN composer install \
    --no-dev \
    --optimize-autoloader \
    --no-interaction

# --- runtime: final image, only the built application ---
# FrankenPHP serves /app/web (see SERVER_ROOT in compose.yaml)
FROM base AS runtime

COPY --from=build /app /app
