FROM dunglas/frankenphp:1.12-php8.5 AS base

RUN install-php-extensions \
    pdo_pgsql \
    gd \
    intl \
    opcache \
    zip

FROM base AS build-base

COPY --from=composer /usr/bin/composer /usr/bin/composer

FROM build-base AS init

RUN composer create-project drupal/recommended-project /app-init

FROM build-base AS build

COPY --from=init /app-init/composer.json /app
COPY --from=init /app-init/composer.lock /app

WORKDIR /app

RUN composer install \
    --no-dev \
    --optimize-autoloader \
    --no-interaction

FROM base AS runtime

WORKDIR /app

COPY --from=build /app /app
COPY Caddyfile /etc/frankenphp/Caddyfile
