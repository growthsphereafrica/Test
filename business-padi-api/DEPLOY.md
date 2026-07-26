# Business Padi API — Deployment Guide

## Prerequisites

- PHP 8.3+ (8.2 works with minor workarounds)
- PostgreSQL 14+
- Redis 7+
- Composer
- Node.js (for Flutter frontend)

## Quick Start (Docker)

```bash
cd business-padi-api

# Copy environment file
cp .env.example .env
php artisan key:generate

# Start all services
docker compose up -d

# Run migrations
docker compose exec api php artisan migrate --force

# Seed admin user
docker compose exec api php artisan tinker
>>> App\Models\User::create(['phone'=>'0240000000','email'=>'admin@businesspadi.com','password'=>bcrypt('0240000000')]);
>>> // Then assign admin role via DB or create a seeder

# Generate API docs
docker compose exec api php artisan l5-swagger:generate
```

API available at `http://localhost:8000`
Swagger docs at `http://localhost:8000/api/documentation`

## Manual Setup (Ubuntu/Debian)

```bash
# Install PHP 8.3 + extensions
sudo apt update
sudo apt install php8.3-cli php8.3-pgsql php8.3-mbstring php8.3-xml \
    php8.3-curl php8.3-gd php8.3-redis php8.3-bcmath php8.3-exif unzip

# Install PostgreSQL
sudo apt install postgresql postgresql-contrib
sudo -u postgres createdb business_padi
sudo -u postgres psql -c "CREATE USER businesspadi WITH PASSWORD 'your_password';"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE business_padi TO businesspadi;"
sudo -u postgres psql -d business_padi -c "GRANT ALL ON SCHEMA public TO businesspadi;"

# Install Redis
sudo apt install redis-server

# Install Composer
curl -sS https://getcomposer.org/installer | php
sudo mv composer.phar /usr/local/bin/composer

# Clone and setup
git clone <repo-url> && cd business-padi-api
cp .env.example .env
composer install --ignore-platform-reqs
php artisan key:generate

# Configure .env
# Set DB_*, REDIS_*, PAYSTACK_*, GHANANLP_API_KEY, etc.

# Run migrations
php artisan migrate --force

# Cache config for production
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Generate API docs
php artisan l5-swagger:generate
```

## Production (Nginx + PHP-FPM)

```bash
# Install PHP-FPM
sudo apt install php8.3-fpm

# Copy nginx config
sudo cp nginx.conf /etc/nginx/sites-available/business-padi-api.conf
sudo ln -s /etc/nginx/sites-available/business-padi-api.conf /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx

# SSL with Certbot
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d api.businesspadi.com
```

## Environment Variables

Key variables to set in `.env`:

| Variable | Description |
|----------|-------------|
| `APP_KEY` | Generated via `php artisan key:generate` |
| `APP_URL` | Production URL (e.g., `https://api.businesspadi.com`) |
| `DB_HOST` | PostgreSQL host |
| `DB_DATABASE` | Database name |
| `DB_USERNAME` | Database user |
| `DB_PASSWORD` | Database password |
| `REDIS_HOST` | Redis host |
| `PAYSTACK_SECRET_KEY` | Paystack secret key (production: `sk_live_*`) |
| `PAYSTACK_WEBHOOK_SECRET` | Paystack webhook signing secret |
| `GHANANLP_API_KEY` | GhanaNLP API key for TTS/ASR |
| `CORS_ALLOWED_ORIGINS` | Comma-separated allowed origins |
| `SANCTUM_STATEFUL_DOMAINS` | Domains for Sanctum stateful auth |
| `SENTRY_DSN` | Sentry error tracking DSN |

## API Documentation

Swagger/OpenAPI docs are generated via L5-Swagger:

```bash
# Generate docs
php artisan l5-swagger:generate

# Access Swagger UI
# https://api.businesspadi.com/api/documentation
```

## Monitoring

- **Telescope**: Available at `/telescope` (admin only)
- **Sentry**: Error tracking via `SENTRY_DSN`
- **Health check**: `GET /api/health`

## Queue Workers (if needed)

```bash
php artisan queue:work --sleep=3 --tries=3
```

For production, use Supervisor:

```ini
[program:business-padi-worker]
command=php /var/www/html/artisan queue:work --sleep=3 --tries=3
autostart=true
autorestart=true
user=www
numprocs=1
redirect_stderr=true
stdout_logfile=/var/www/html/storage/logs/worker.log
```
