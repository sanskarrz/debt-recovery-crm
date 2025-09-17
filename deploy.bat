@echo off
REM Debt Recovery CRM - Windows Production Deployment Script

echo 🚀 Debt Recovery CRM - Production Deployment
echo =============================================

REM Check if Docker is installed
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Docker is not installed. Please install Docker Desktop first.
    pause
    exit /b 1
)

REM Check if Docker Compose is installed
docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Docker Compose is not installed. Please install Docker Compose first.
    pause
    exit /b 1
)

REM Create necessary directories
echo 📁 Creating directories...
if not exist "nginx\ssl" mkdir nginx\ssl
if not exist "logs" mkdir logs
if not exist "backups" mkdir backups

REM Check if environment file exists
if not exist ".env" (
    echo ⚠️  Environment file not found!
    echo Please copy env.prod.example to .env and configure it:
    echo copy env.prod.example .env
    echo notepad .env
    pause
    exit /b 1
)

REM Generate SSL certificates if they don't exist
if not exist "nginx\ssl\cert.pem" (
    echo 🔐 Generating self-signed SSL certificates...
    echo ⚠️  For production, replace with proper SSL certificates from Let's Encrypt or your CA
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout nginx\ssl\key.pem -out nginx\ssl\cert.pem -subj "/C=IN/ST=State/L=City/O=Organization/CN=localhost"
)

REM Pull latest images
echo 📥 Pulling latest Docker images...
docker-compose -f docker-compose.prod.yml pull

REM Build application images
echo 🔨 Building application images...
docker-compose -f docker-compose.prod.yml build

REM Stop existing containers
echo 🛑 Stopping existing containers...
docker-compose -f docker-compose.prod.yml down

REM Start services
echo 🚀 Starting services...
docker-compose -f docker-compose.prod.yml up -d

REM Wait for services to be healthy
echo ⏳ Waiting for services to be ready...
timeout /t 30 /nobreak >nul

REM Check service health
echo 🏥 Checking service health...
docker-compose -f docker-compose.prod.yml ps

REM Display access information
echo.
echo 🎉 Deployment completed!
echo =======================
echo Frontend: https://localhost
echo Admin Panel: https://localhost/admin
echo Backend API: https://localhost/api
echo.
echo Default admin credentials:
echo Username: admin
echo Password: admin123
echo.
echo ⚠️  Please change the default password immediately!
echo.
echo 📊 Monitor logs with:
echo docker-compose -f docker-compose.prod.yml logs -f
echo.
echo 🔄 Update with:
echo git pull ^&^& deploy.bat

echo ✅ Deployment complete!
pause
