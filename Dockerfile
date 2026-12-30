FROM php:8.2-cli

# System packages and PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    git unzip libzip-dev libicu-dev ca-certificates \
    && docker-php-ext-install zip pdo pdo_mysql intl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /app
COPY . .

ENV APP_ENV=prod APP_DEBUG=0
RUN composer install --no-dev --optimize-autoloader --no-interaction --no-scripts \
    && php bin/console importmap:install \
    && php bin/console asset-map:compile \
    && php bin/console cache:clear --no-warmup \
    && chmod -R 777 var public/uploads

EXPOSE 10000
# Render sets $PORT; default 10000.
CMD php bin/console cache:warmup && php -S 0.0.0.0:${PORT:-10000} -t public
