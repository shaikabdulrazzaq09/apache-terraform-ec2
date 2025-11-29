#!/bin/bash
apt-get update
apt-get install -y openjdk-17-jdk-headless wget curl net-tools vim
# Install Kafka CLI tools
wget https://archive.apache.org/dist/kafka/3.6.1/kafka_2.13-3.6.1.tgz -O /tmp/kafka.tgz
tar -xzf /tmp/kafka.tgz -C /opt/
ln -s /opt/kafka_2.13-3.6.1 /opt/kafka
