FROM php:8.2-apache

# ติดตั้ง dependencies ที่จำเป็นสำหรับ Laravel
RUN apt-get update && apt-get install -y \
    libpq-dev \
    git \
    unzip \
    && docker-php-ext-install pdo pdo_pgsql

# ติดตั้ง Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# ตั้งค่า Working Directory
WORKDIR /var/www/html

# คัดลอกไฟล์ทั้งหมด
COPY . .

# รัน composer install เพื่อสร้างโฟลเดอร์ vendor
RUN composer install --no-dev --optimize-autoloader

# ตั้งค่า Permission
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

# ตั้งค่า Apache
RUN sed -i 's|/var/www/html|/var/www/html/public|g' /etc/apache2/sites-available/000-default.conf
RUN a2enmod rewrite