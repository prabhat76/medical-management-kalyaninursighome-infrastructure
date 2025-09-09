#!/bin/bash
echo "🔧 Setting up Shared Infrastructure..."

# Create docker-compose.yml for local development
cat > docker-compose.yml << 'YAML'
version: '3.8'

services:
  # PostgreSQL Database
  postgres:
    image: postgres:15
    environment:
      POSTGRES_DB: medical_db
      POSTGRES_USER: medical_user
      POSTGRES_PASSWORD: medical_pass
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - medical-network

  # Redis Cache
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    networks:
      - medical-network

  # RabbitMQ Message Queue
  rabbitmq:
    image: rabbitmq:3-management
    environment:
      RABBITMQ_DEFAULT_USER: medical
      RABBITMQ_DEFAULT_PASS: medical123
    ports:
      - "5672:5672"
      - "15672:15672"
    networks:
      - medical-network

  # MongoDB for AI/ML data
  mongodb:
    image: mongo:7
    environment:
      MONGO_INITDB_ROOT_USERNAME: medical
      MONGO_INITDB_ROOT_PASSWORD: medical123
    ports:
      - "27017:27017"
    volumes:
      - mongodb_data:/data/db
    networks:
      - medical-network

  # Prometheus Monitoring
  prometheus:
    image: prom/prometheus:latest
    ports:
      - "9090:9090"
    volumes:
      - ./monitoring/prometheus.yml:/etc/prometheus/prometheus.yml
    networks:
      - medical-network

  # Grafana Dashboard
  grafana:
    image: grafana/grafana:latest
    ports:
      - "3000:3000"
    environment:
      GF_SECURITY_ADMIN_PASSWORD: admin123
    volumes:
      - grafana_data:/var/lib/grafana
    networks:
      - medical-network

volumes:
  postgres_data:
  mongodb_data:
  grafana_data:

networks:
  medical-network:
    driver: bridge
YAML

# Create monitoring config
mkdir -p monitoring
cat > monitoring/prometheus.yml << 'YAML'
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'dotnet-api'
    static_configs:
      - targets: ['host.docker.internal:5000']
  
  - job_name: 'spring-services'
    static_configs:
      - targets: ['host.docker.internal:8080']
  
  - job_name: 'ai-ml-services'
    static_configs:
      - targets: ['host.docker.internal:8001']
YAML

echo "✅ Infrastructure services configured"
echo "🚀 Run 'docker-compose up -d' to start all infrastructure services"
