#!/bin/bash
set -e

apt-get update
apt-get install -y curl wget docker.io

# Start Docker
systemctl start docker
systemctl enable docker

# Create Prometheus config for Apache Kafka monitoring
cat > /tmp/prometheus.yml << 'PROMEOF'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'apache-kafka'
    static_configs:
      - targets: ['${kafka_broker_ips}:9999']

  - job_name: 'node'
    static_configs:
      - targets: ['${kafka_broker_ips}:9100']

  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
PROMEOF

# Run Prometheus container
docker run -d --name prometheus \
  -p 9090:9090 \
  -v /tmp/prometheus.yml:/etc/prometheus/prometheus.yml \
  prom/prometheus

# Run Grafana container
docker run -d --name grafana \
  -p 3000:3000 \
  -e GF_SECURITY_ADMIN_PASSWORD=admin \
  grafana/grafana

echo "Monitoring stack ready!"
echo "Prometheus: http://localhost:9090"
echo "Grafana: http://localhost:3000 (admin/admin)"
