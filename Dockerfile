FROM php:8.2-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libzip-dev \
    zip \
    unzip \
    && docker-php-ext-install zip \
    && a2enmod rewrite

# Set working directory
WORKDIR /var/www/html

# Copy composer files
COPY composer.json composer.lock* ./

# Install dependencies (if any)
RUN if [ -f composer.json ]; then \
    curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer && \
    composer install --no-dev --no-scripts --no-autoloader; \
    fi

# Copy application files
COPY . .

# Set proper permissions
RUN chown -R www-data:www-data /var/www/html && \
    chmod 755 /var/www/html && \
    chmod 666 /var/www/html/users.json 2>/dev/null || true && \
    chmod 666 /var/www/html/error.log 2>/dev/null || true && \
    touch /var/www/html/users.json /var/www/html/error.log && \
    chmod 666 /var/www/html/users.json /var/www/html/error.log

# Clean up
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

EXPOSE 80

CMD ["apache2-foreground"]