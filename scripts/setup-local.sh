#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "🚀 Setting up local WordPress development environment..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create .env file if it doesn't exist
if [ ! -f "${PROJECT_ROOT}/.env" ]; then
    echo "📝 Creating .env file from .env.example..."
    cp "${PROJECT_ROOT}/.env.example" "${PROJECT_ROOT}/.env"
    echo "✅ Created .env file. Please update it with your settings if needed."
else
    echo "ℹ️  .env file already exists, skipping..."
fi

# Create WordPress directory structure if it doesn't exist
if [ ! -d "${PROJECT_ROOT}/wordpress/wp-content" ]; then
    echo "📁 Creating WordPress directory structure..."
    mkdir -p "${PROJECT_ROOT}/wordpress/wp-content/themes"
    mkdir -p "${PROJECT_ROOT}/wordpress/wp-content/plugins"
    mkdir -p "${PROJECT_ROOT}/wordpress/wp-content/uploads"
    echo "✅ Created WordPress directories."
fi

# Start Docker Compose
echo "🐳 Starting Docker containers..."
cd "${PROJECT_ROOT}"
docker-compose up -d

echo "⏳ Waiting for services to be ready..."
sleep 10

# Check if containers are running
if docker-compose ps | grep -q "Up"; then
    echo "✅ Docker containers are running!"
    echo ""
    echo "📋 Service URLs:"
    echo "   WordPress:   http://localhost:8080"
    echo "   phpMyAdmin:  http://localhost:8081"
    echo ""
    echo "📝 Database credentials (from .env):"
    echo "   Database: ${MYSQL_DATABASE:-wordpress}"
    echo "   Username: ${MYSQL_USER:-wordpress}"
    echo "   Password: ${MYSQL_PASSWORD:-wordpress}"
    echo ""
    echo "🎉 Local development environment is ready!"
    echo ""
    echo "Next steps:"
    echo "1. Open http://localhost:8080 in your browser"
    echo "2. Complete the WordPress installation"
    echo "3. Start developing!"
    echo ""
    echo "To stop the environment, run: docker-compose down"
else
    echo "❌ Failed to start containers. Check logs with: docker-compose logs"
    exit 1
fi
