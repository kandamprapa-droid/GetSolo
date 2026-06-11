FROM php:8.2-apache

# 1. ติดตั้ง Node.js (เพื่อใช้รัน npm)
RUN curl -sL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs

# 2. ติดตั้ง dependencies ที่จำเป็นสำหรับ PHP
RUN apt-get update && apt-get install -y \
    libpq-dev \
    git \
    unzip \
    && docker-php-ext-install pdo pdo_pgsql

# ติดตั้ง Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# ... (ส่วนบนเหมือนเดิม)
WORKDIR /var/www/html
COPY . .

# ติดตั้ง Composer และ NPM ให้สะอาด
RUN composer install --no-dev --optimize-autoloader
RUN npm ci && npm run build

# ... (ส่วนล่างเหมือนเดิม)
RUN php artisan migrate --force

# ตั้งค่า Permission
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
RUN chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# ตั้งค่า Apache
RUN sed -i 's|/var/www/html|/var/www/html/public|g' /etc/apache2/sites-available/000-default.conf
RUN a2enmod rewrite

