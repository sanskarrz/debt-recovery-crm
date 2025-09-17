# 🚀 Quick Git Deployment Guide

## Step 1: Create Remote Repository

### Option A: GitHub (Recommended)
1. Go to [GitHub.com](https://github.com) and sign in
2. Click "New repository" (green button)
3. Repository name: `debt-recovery-crm`
4. Description: `Debt Recovery Call Center CRM with SIP Trunk & GSM Gateway Integration`
5. Set to **Public** or **Private** (your choice)
6. **Don't** initialize with README (we already have one)
7. Click "Create repository"

### Option B: GitLab
1. Go to [GitLab.com](https://gitlab.com) and sign in
2. Click "New project" → "Create blank project"
3. Project name: `debt-recovery-crm`
4. Set visibility level
5. **Don't** initialize with README
6. Click "Create project"

### Option C: Bitbucket
1. Go to [Bitbucket.org](https://bitbucket.org) and sign in
2. Click "Create repository"
3. Repository name: `debt-recovery-crm`
4. Set access level
5. **Don't** initialize with README
6. Click "Create repository"

## Step 2: Connect Local Repository to Remote

```bash
# Add remote origin (replace with your repository URL)
git remote add origin https://github.com/YOUR_USERNAME/debt-recovery-crm.git

# Verify remote
git remote -v

# Push to remote repository
git push -u origin main
```

## Step 3: Production Deployment

### Quick Deploy (Linux/Mac)
```bash
# Clone repository on your server
git clone https://github.com/YOUR_USERNAME/debt-recovery-crm.git
cd debt-recovery-crm

# Copy production environment
cp env.prod.example .env

# Edit environment variables
nano .env

# Deploy
chmod +x deploy.sh
./deploy.sh
```

### Quick Deploy (Windows)
```bash
# Clone repository on your server
git clone https://github.com/YOUR_USERNAME/debt-recovery-crm.git
cd debt-recovery-crm

# Copy production environment
copy env.prod.example .env

# Edit environment variables (use notepad or VS Code)
notepad .env

# Deploy
deploy.bat
```

## Step 4: Access Your Application

After deployment, access your CRM at:
- **Frontend**: `https://your-domain.com`
- **Admin Panel**: `https://your-domain.com/admin`
- **API**: `https://your-domain.com/api`

Default credentials:
- Username: `admin`
- Password: `admin123`

⚠️ **Change the default password immediately!**

## Step 5: Configure SIP Trunk & GSM Gateway

1. Login to Admin Panel
2. Go to **SIP Trunk Configuration**
3. Add your telecom provider details
4. Go to **GSM Gateway Setup**
5. Configure your hardware gateway
6. Test connections before going live

## Step 6: Start Using the System

1. **Create Users**: Add supervisors and agents
2. **Upload Allocations**: Import customer data via CSV/Excel
3. **Create Campaigns**: Set up debt recovery campaigns
4. **Start Calling**: Begin debt recovery operations

## 🔧 Environment Variables

Edit `.env` file with your configuration:

```env
# Required
POSTGRES_PASSWORD=your-secure-password
JWT_SECRET=your-super-secret-jwt-key
ASTERISK_PASSWORD=your-asterisk-password
DOMAIN_NAME=your-domain.com

# Optional
SMTP_HOST=smtp.your-provider.com
SMTP_USER=your-email@domain.com
SMTP_PASSWORD=your-email-password
```

## 📊 Monitoring

```bash
# View logs
docker-compose -f docker-compose.prod.yml logs -f

# Check service status
docker-compose -f docker-compose.prod.yml ps

# Monitor resources
docker stats
```

## 🔄 Updates

```bash
# Pull latest changes
git pull origin main

# Redeploy
./deploy.sh
```

## 🆘 Support

- Check logs for errors
- Verify configuration settings
- Ensure all services are running
- Review troubleshooting section in README.md

---

**Your Debt Recovery CRM is now ready for production! 🎉**
