FROM php:8.2-apache

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev libicu-dev libzip-dev libpng-dev libjpeg-dev libfreetype6-dev libxml2-dev curl unzip \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) pgsql intl zip gd soap exif opcache bcmath \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN { \
    echo 'max_input_vars = 5000'; \
    echo 'memory_limit = 256M'; \
    echo 'upload_max_filesize = 100M'; \
    echo 'post_max_size = 100M'; \
    } > /usr/local/etc/php/conf.d/moodle.ini

RUN rm -rf /var/www/html/* \
    && curl -fSL https://packaging.moodle.org/stable405/moodle-latest-405.tgz -o /tmp/moodle.tar.gz \
    && tar -xzf /tmp/moodle.tar.gz --strip-components=1 -C /var/www/html \
    && rm /tmp/moodle.tar.gz \
    && mkdir -p /var/www/moodledata \
    && chown -R www-data:www-data /var/www/html /var/www/moodledata

COPY entrypoint.sh /entrypoint.sh
RUN sed -i '1s/^\xef\xbb\xbf//;s/\r$//' /entrypoint.sh && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]