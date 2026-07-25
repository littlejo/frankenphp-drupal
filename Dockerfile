FROM dunglas/frankenphp:1.12-php8.5 AS init

RUN install-php-extensions \
    pdo_mysql \
    gd \
    intl \
    opcache \
    zip

COPY --from=composer /usr/bin/composer /usr/bin/composer

RUN composer create-project drupal/recommended-project /app-init

FROM dunglas/frankenphp:1.12-php8.5 AS build

RUN install-php-extensions \
    pdo_mysql \
    gd \
    intl \
    opcache \
    zip

COPY --from=composer /usr/bin/composer /usr/bin/composer
COPY --from=init /app-init/composer.json /app
COPY --from=init /app-init/composer.lock /app

WORKDIR /app

RUN composer install \
    --no-dev \
    --optimize-autoloader \
    --no-interaction

FROM dunglas/frankenphp:1.12-php8.5

WORKDIR /app

RUN install-php-extensions \
    pdo_mysql \
    gd \
    intl \
    opcache \
    zip

COPY --from=build /app /app
COPY Caddyfile /etc/frankenphp/Caddyfile
