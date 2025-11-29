#!/bin/bash
set -e

echo "Starting Apache Kafka installation..."

# Update system
apt-get update
apt-get install -y openjdk-17-jdk-headless wget curl net-tools unzip

# Get broker ID from EC2 instance metadata
BROKER_ID=$(ec2-metadata --instance-id | cut -d " " -f 2 | cut -d "-" -f 4 | xargs printf "%d\n")
PRIVATE_IP=$(hostname -I | awk '{print $1}')

# Create kafka user
useradd -m -s /bin/bash kafka || true

# Install Apache Kafka
cd /opt
KAFKA_VERSION="${kafka_version}"
SCALA_VERSION="2.13"
wget https://archive.apache.org/dist/kafka/$KAFKA_VERSION/kafka_$SCALA_VERSION-$KAFKA_VERSION.tgz -q
tar -xzf kafka_$SCALA_VERSION-$KAFKA_VERSION.tgz
mv kafka_$SCALA_VERSION-$KAFKA_VERSION kafka
rm kafka_$SCALA_VERSION-$KAFKA_VERSION.tgz

# Create data and log directories
mkdir -p /data/kafka /var/log/kafka
chown -R kafka:kafka /opt/kafka /data/kafka /var/log/kafka

# Generate cluster ID for KRaft
CLUSTER_ID=$(curl -s http://169.254.169.254/latest/dynamic/instance-identity/document | grep region | cut -d: -f2 | tr -d '", ' | xargs -I {} printf "MQ=={}-{}\n" | head -c 12)$(date +%s | tail -c 4)

# Configure Kafka for KRaft mode
cat > /opt/kafka/config/server.properties << EOF
# Apache Kafka - KRaft Mode Configuration
node.id=$BROKER_ID
process.roles=broker,controller
controller.quorum.voters=1@10.0.11.x:9093,2@10.0.12.x:9093,3@10.0.13.x:9093

# Listeners
listeners=PLAINTEXT://$PRIVATE_IP:9092,CONTROLLER://$PRIVATE_IP:9093
advertised.listeners=PLAINTEXT://$PRIVATE_IP:9092
inter.broker.listener.name=PLAINTEXT
controller.listener.security.protocol.map=CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT
listener.security.protocol.map=CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT

# Log Configuration
log.dirs=/data/kafka
num.network.threads=8
num.io.threads=8
socket.send.buffer.bytes=102400
socket.receive.buffer.bytes=102400

# Replication Settings
default.replication.factor=3
min.insync.replicas=2
offsets.topic.replication.factor=3
transaction.state.log.replication.factor=3
transaction.state.log.min.isr=2

# Performance Tuning
log.segment.bytes=1073741824
log.retention.hours=168
log.cleanup.policy=delete
compression.type=snappy
num.replica.fetchers=4
replica.socket.receive.buffer.bytes=64000
replica.fetch.max.bytes=1048576

# JMX Monitoring
JMX_PORT=9999
EOF

# Set JVM heap size
sed -i "s/-Xmx1G/-Xmx${kafka_jvm_heap_size}m/g" /opt/kafka/bin/kafka-server-start.sh
sed -i "s/-Xms1G/-Xms${kafka_jvm_heap_size}m/g" /opt/kafka/bin/kafka-server-start.sh

# Create systemd service for Apache Kafka
cat > /etc/systemd/system/kafka.service << 'KAFKAEOF'
[Unit]
Description=Apache Kafka Broker (KRaft Mode)
After=network.target

[Service]
Type=simple
User=kafka
WorkingDirectory=/opt/kafka
Environment="JMX_PORT=9999"
ExecStart=/opt/kafka/bin/kafka-server-start.sh /opt/kafka/config/server.properties
Restart=on-failure
RestartSec=10
StandardOutput=journal
StandardError=journal
SyslogIdentifier=kafka

# Resource limits
LimitNOFILE=65536
LimitNPROC=65536

[Install]
WantedBy=multi-user.target
KAFKAEOF

# Enable and start Kafka
systemctl daemon-reload
systemctl enable kafka
systemctl start kafka

echo "Apache Kafka installation complete!"
echo "Broker ID: $BROKER_ID"
echo "Private IP: $PRIVATE_IP"
