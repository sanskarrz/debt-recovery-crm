#!/bin/bash

# Debt Recovery CRM - Production Deployment Script
# This script helps deploy the CRM system to production

set -e

echo "🚀 Debt Recovery CRM - Production Deployment"
echo "============================================="

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create necessary directories
echo "📁 Creating directories..."
mkdir -p nginx/ssl
mkdir -p logs
mkdir -p backups

# Check if environment file exists
if [ ! -f .env ]; then
    echo "⚠️  Environment file not found!"
    echo "Please copy env.prod.example to .env and configure it:"
    echo "cp env.prod.example .env"
    echo "nano .env"
    exit 1
fi

# Validate required environment variables
echo "🔍 Validating environment configuration..."
source .env

required_vars=("POSTGRES_PASSWORD" "JWT_SECRET" "ASTERISK_PASSWORD" "DOMAIN_NAME")
for var in "${required_vars[@]}"; do
    if [ -z "${!var}" ]; then
        echo "❌ Required environment variable $var is not set"
        exit 1
    fi
done

# Generate SSL certificates if they don't exist
if [ ! -f nginx/ssl/cert.pem ] || [ ! -f nginx/ssl/key.pem ]; then
    echo "🔐 Generating self-signed SSL certificates..."
    echo "⚠️  For production, replace with proper SSL certificates from Let's Encrypt or your CA"
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout nginx/ssl/key.pem \
        -out nginx/ssl/cert.pem \
        -subj "/C=IN/ST=State/L=City/O=Organization/CN=${DOMAIN_NAME}"
fi

# Pull latest images
echo "📥 Pulling latest Docker images..."
docker-compose -f docker-compose.prod.yml pull

# Build application images
echo "🔨 Building application images..."
docker-compose -f docker-compose.prod.yml build

# Stop existing containers
echo "🛑 Stopping existing containers..."
docker-compose -f docker-compose.prod.yml down

# Start services
echo "🚀 Starting services..."
docker-compose -f docker-compose.prod.yml up -d

# Wait for services to be healthy
echo "⏳ Waiting for services to be ready..."
sleep 30

# Check service health
echo "🏥 Checking service health..."
services=("postgres" "redis" "asterisk" "backend" "frontend" "dialer")
for service in "${services[@]}"; do
    if docker-compose -f docker-compose.prod.yml ps | grep -q "$service.*Up"; then
        echo "✅ $service is running"
    else
        echo "❌ $service is not running"
        docker-compose -f docker-compose.prod.yml logs "$service"
    fi
done

# Display access information
echo ""
echo "🎉 Deployment completed!"
echo "======================="
echo "Frontend: https://${DOMAIN_NAME}"
echo "Admin Panel: https://${DOMAIN_NAME}/admin"
echo "Backend API: https://${DOMAIN_NAME}/api"
echo ""
echo "Default admin credentials:"
echo "Username: admin"
echo "Password: admin123"
echo ""
echo "⚠️  Please change the default password immediately!"
echo ""
echo "📊 Monitor logs with:"
echo "docker-compose -f docker-compose.prod.yml logs -f"
echo ""
echo "🔄 Update with:"
echo "git pull && ./deploy.sh"

# Setup backup cron job
echo "📋 Setting up backup cron job..."
(crontab -l 2>/dev/null; echo "${BACKUP_SCHEDULE} /path/to/debt-recovery-crm/backup.sh") | crontab -

echo "✅ Deployment complete!"
