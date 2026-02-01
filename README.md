# WordPress DevOps Project

A complete WordPress DevOps project with Terraform infrastructure, Docker Compose for local development, and AWS Elastic Beanstalk deployment. This project follows DevOps best practices with Infrastructure as Code (IaC), automated deployments, and comprehensive documentation.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Local Development](#local-development)
- [AWS Deployment](#aws-deployment)
- [Project Structure](#project-structure)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Cost Estimation](#cost-estimation)
- [Security](#security)

## 🎯 Overview

This project provides:

- **Local Development**: Docker Compose environment with WordPress, MySQL, and phpMyAdmin
- **Infrastructure as Code**: Terraform modules for AWS resources (Elastic Beanstalk, RDS, VPC)
- **Automated Deployment**: Scripts for building and deploying WordPress to AWS
- **Best Practices**: Security groups, IAM roles, encrypted storage, and proper tagging
- **Multi-Environment**: Support for dev and prod environments

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     AWS Cloud                                │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │         Elastic Beanstalk Environment                  │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐ │  │
│  │  │   EC2 (t3)   │  │   EC2 (t3)   │  │   EC2 (t3)  │ │  │
│  │  │  WordPress   │  │  WordPress   │  │  WordPress  │ │  │
│  │  └──────────────┘  └──────────────┘  └─────────────┘ │  │
│  │           │                │                │          │  │
│  │           └────────────────┼────────────────┘          │  │
│  │                            │                            │  │
│  │                    ┌───────▼───────┐                   │  │
│  │                    │ Load Balancer │                   │  │
│  │                    └───────┬───────┘                   │  │
│  └────────────────────────────┼────────────────────────────┘  │
│                                │                                │
│  ┌────────────────────────────▼────────────────────────────┐  │
│  │                    RDS MySQL                            │  │
│  │              (Multi-AZ in Production)                   │  │
│  └────────────────────────────────────────────────────────┘  │
│                                                               │
└───────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                  Local Development                           │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │  WordPress    │  │    MySQL     │  │ phpMyAdmin   │      │
│  │  (Port 8080)  │  │  (Port 3306)│  │ (Port 8081) │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│                                                              │
└───────────────────────────────────────────────────────────────┘
```

## 📦 Prerequisites

### Required Tools

- **Docker** (20.10+) and **Docker Compose** (1.29+)
- **Terraform** (>= 1.5.0)
- **AWS CLI** (2.0+)
- **Git**
- **Bash** (for scripts)

### AWS Requirements

- AWS Account with appropriate permissions
- AWS CLI configured (`aws configure`)
- IAM permissions for:
  - Elastic Beanstalk
  - RDS
  - EC2
  - VPC
  - IAM (for role creation)
  - CloudWatch

### Installation

**macOS:**
```bash
# Install Docker Desktop
brew install --cask docker

# Install Terraform
brew install terraform

# Install AWS CLI
brew install awscli
```

**Linux:**
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Terraform
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/
```

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd wordpress-devops
```

### 2. Local Development Setup

```bash
# Setup local environment
./scripts/setup-local.sh

# Access WordPress
open http://localhost:8080
```

### 3. AWS Deployment

```bash
# Configure AWS credentials
aws configure

# Deploy infrastructure (dev environment)
cd terraform
terraform init
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars

# Create and deploy WordPress source bundle
cd ..
./scripts/create-source-bundle.sh
# Upload the generated ZIP file via AWS Console or EB CLI
```

## 💻 Local Development

### Starting the Environment

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down -v
```

### Accessing Services

- **WordPress**: http://localhost:8080
- **phpMyAdmin**: http://localhost:8081
- **MySQL**: `localhost:3306`

### Database Credentials

Default credentials (can be changed in `.env`):
- Database: `wordpress`
- Username: `wordpress`
- Password: `wordpress`
- Root Password: `rootpassword`

### WordPress Installation

1. Open http://localhost:8080
2. Select your language
3. Fill in site information
4. Use database credentials from `.env`
5. Complete installation

### Environment Variables

Copy `.env.example` to `.env` and customize:

```bash
cp .env.example .env
```

Key variables:
- `MYSQL_DATABASE`: Database name
- `MYSQL_USER`: Database user
- `MYSQL_PASSWORD`: Database password
- `WORDPRESS_DEBUG`: Enable debugging (1 or 0)

## ☁️ AWS Deployment

### Infrastructure Setup

#### 1. Configure Terraform Variables

Edit `terraform/environments/dev/terraform.tfvars`:

```hcl
aws_region = "eu-central-1"
project_name = "wordpress-devops"
environment = "dev"

# Database password (CHANGE THIS!)
db_password = "YourSecurePassword123!"

# Instance sizes
db_instance_class = "db.t3.micro"
instance_type = "t3.small"
```

#### 2. Initialize Terraform

```bash
cd terraform
terraform init
```

#### 3. Plan Infrastructure

```bash
terraform plan -var-file=environments/dev/terraform.tfvars
```

#### 4. Apply Infrastructure

```bash
terraform apply -var-file=environments/dev/terraform.tfvars
```

This creates:
- RDS MySQL instance
- Elastic Beanstalk application and environment
- Security groups
- IAM roles
- VPC configuration (if not using default)

#### 5. Get Outputs

```bash
terraform output
```

Note the `elastic_beanstalk_environment_url` for accessing your WordPress site.

### WordPress Deployment

#### Option 1: Using Scripts (Recommended)

```bash
# Create source bundle
./scripts/create-source-bundle.sh

# Upload via AWS Console:
# 1. Go to Elastic Beanstalk Console
# 2. Select your environment
# 3. Click "Upload and deploy"
# 4. Upload the generated ZIP file
```

#### Option 2: Using EB CLI

```bash
# Install EB CLI
pip install awsebcli

# Initialize EB
eb init -p php-8.2 wordpress-devops

# Create environment
eb create wordpress-devops-dev

# Deploy
eb deploy
```

#### Option 3: Using AWS CLI

```bash
# Create application version
aws elasticbeanstalk create-application-version \
  --application-name wordpress-devops-dev \
  --version-label v1.0.0 \
  --source-bundle S3Bucket=your-bucket,S3Key=wordpress-beanstalk.zip

# Update environment
aws elasticbeanstalk update-environment \
  --environment-name wordpress-devops-dev \
  --version-label v1.0.0
```

### Environment Management

**Deploy to Production:**
```bash
terraform apply -var-file=environments/prod/terraform.tfvars
```

**Destroy Infrastructure:**
```bash
terraform destroy -var-file=environments/dev/terraform.tfvars
```

## 📁 Project Structure

```
wordpress-devops/
├── docker-compose.yml              # Local development environment
├── .env.example                    # Environment variables template
├── .gitignore                      # Git ignore rules
├── README.md                       # This file
│
├── terraform/                      # Infrastructure as Code
│   ├── main.tf                     # Main Terraform configuration
│   ├── variables.tf                # Variable definitions
│   ├── outputs.tf                  # Output values
│   ├── terraform.tfvars.example    # Example variables
│   │
│   ├── modules/                    # Reusable modules
│   │   ├── elastic-beanstalk/     # EB module
│   │   │   ├── main.tf
│   │   │   ├── variables.tf
│   │   │   └── outputs.tf
│   │   ├── rds/                    # RDS module
│   │   │   ├── main.tf
│   │   │   ├── variables.tf
│   │   │   └── outputs.tf
│   │   └── vpc/                    # VPC module (optional)
│   │
│   └── environments/              # Environment configs
│       ├── dev/
│       │   └── terraform.tfvars
│       └── prod/
│           └── terraform.tfvars
│
├── wordpress/                      # WordPress application
│   ├── .ebextensions/              # EB configuration files
│   │   ├── 01-php.config           # PHP settings
│   │   ├── 02-wp-config.config    # WordPress config
│   │   └── 03-apache.config        # Apache settings
│   ├── wp-config.php               # WordPress config template
│   └── .htaccess                   # Apache rewrite rules
│
└── scripts/                        # Deployment scripts
    ├── deploy.sh                   # Terraform deployment
    ├── create-source-bundle.sh     # Create EB source bundle
    └── setup-local.sh              # Local setup
```

## ⚙️ Configuration

### Terraform Variables

Key variables in `terraform/variables.tf`:

- `aws_region`: AWS region (default: eu-central-1)
- `project_name`: Project name for resource naming
- `environment`: Environment name (dev/prod)
- `db_instance_class`: RDS instance type
- `instance_type`: EC2 instance type for EB
- `min_size`/`max_size`: Auto-scaling limits

### Elastic Beanstalk Configuration

Configuration files in `wordpress/.ebextensions/`:

- **01-php.config**: PHP memory limits, upload sizes, extensions
- **02-wp-config.config**: WordPress configuration via environment variables
- **03-apache.config**: Apache security headers, compression, caching

### WordPress Environment Variables

Set in Elastic Beanstalk environment:

- `DB_HOST`: RDS endpoint
- `DB_PORT`: RDS port (3306)
- `DB_NAME`: Database name
- `DB_USER`: Database username
- `DB_PASSWORD`: Database password
- `WP_DEBUG`: Enable debugging
- `WP_HOME`: WordPress home URL
- `WP_SITEURL`: WordPress site URL

## 🔧 Troubleshooting

### Local Development Issues

**Containers won't start:**
```bash
# Check logs
docker-compose logs

# Restart containers
docker-compose restart

# Rebuild containers
docker-compose up -d --build
```

**Database connection errors:**
- Verify `.env` file exists and has correct credentials
- Check if MySQL container is running: `docker-compose ps`
- Wait a few seconds for MySQL to initialize

**Port already in use:**
- Change ports in `docker-compose.yml`
- Or stop conflicting services

### AWS Deployment Issues

**Terraform errors:**
```bash
# Validate configuration
terraform validate

# Format code
terraform fmt

# Check state
terraform state list
```

**Elastic Beanstalk deployment fails:**
- Check EB logs: `eb logs` or via AWS Console
- Verify `.ebextensions` files are valid YAML
- Check environment variables are set correctly
- Ensure source bundle includes `.ebextensions` directory

**RDS connection issues:**
- Verify security groups allow traffic from EB to RDS (port 3306)
- Check RDS endpoint is correct in environment variables
- Verify database credentials

**High costs:**
- Use `db.t3.micro` for development
- Enable auto-scaling to scale down during low traffic
- Set up CloudWatch alarms for cost monitoring
- Use reserved instances for production

### Common Errors

**Error: "InvalidParameterValue"**
- Check variable values match AWS requirements
- Verify instance types are available in your region

**Error: "ResourceConflictException"**
- Resource name already exists
- Use different project_name or environment

**Error: "UnauthorizedOperation"**
- Check IAM permissions
- Verify AWS credentials: `aws sts get-caller-identity`

## 💰 Cost Estimation

### Development Environment (eu-central-1)

- **RDS db.t3.micro**: ~$15/month
- **EC2 t3.small** (EB): ~$15/month
- **Load Balancer**: ~$16/month
- **Data Transfer**: ~$5/month
- **Storage (20GB)**: ~$2/month
- **Total**: ~$53/month

### Production Environment

- **RDS db.t3.small (Multi-AZ)**: ~$60/month
- **EC2 t3.medium x2** (EB): ~$60/month
- **Load Balancer**: ~$16/month
- **Data Transfer**: Variable
- **Storage (100GB)**: ~$11/month
- **Backups**: ~$5/month
- **Total**: ~$152/month + data transfer

**Cost Optimization Tips:**
- Use smaller instances for development
- Enable auto-scaling to scale down during off-hours
- Use S3 for media files instead of EBS
- Set up CloudWatch billing alerts
- Use Reserved Instances for production (save up to 75%)

## 🔒 Security

### Best Practices Implemented

- ✅ **Encrypted RDS storage** at rest
- ✅ **Security groups** with least privilege
- ✅ **IAM roles** instead of access keys
- ✅ **Secrets management** via environment variables
- ✅ **HTTPS** support (configure SSL certificate)
- ✅ **VPC** isolation (optional)
- ✅ **Database backups** enabled
- ✅ **Security headers** in Apache config

### Additional Security Recommendations

1. **Enable HTTPS:**
   - Request SSL certificate via AWS Certificate Manager
   - Configure in Elastic Beanstalk environment

2. **Use AWS Secrets Manager:**
   - Store database passwords in Secrets Manager
   - Reference in Terraform/EB config

3. **Enable CloudTrail:**
   - Log all API calls
   - Monitor for suspicious activity

4. **Regular Updates:**
   - Keep WordPress core and plugins updated
   - Update Terraform providers regularly
   - Apply security patches promptly

5. **Backup Strategy:**
   - Automated RDS backups (already configured)
   - Export WordPress database regularly
   - Backup wp-content/uploads to S3

## 📚 Additional Resources

- [AWS Elastic Beanstalk Documentation](https://docs.aws.amazon.com/elasticbeanstalk/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [WordPress Documentation](https://wordpress.org/documentation/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test locally and on AWS
5. Submit a pull request

## 📝 License

This project is provided as-is for educational and development purposes.

## 🆘 Support

For issues and questions:
1. Check the [Troubleshooting](#troubleshooting) section
2. Review AWS CloudWatch logs
3. Check Elastic Beanstalk environment logs
4. Open an issue in the repository

---

**Happy Deploying! 🚀**
