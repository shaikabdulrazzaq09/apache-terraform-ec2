# Getting Started: 5-Step Apache Kafka Deployment

## Step 1: Prerequisites (2 minutes)

```bash
# Install Terraform
wget https://releases.hashicorp.com/terraform/1.7.0/terraform_1.7.0_linux_amd64.zip
unzip terraform_1.7.0_linux_amd64.zip && sudo mv terraform /usr/local/bin/

# Verify Terraform
terraform version

# Configure AWS CLI
aws configure
```

## Step 2: Create EC2 Key Pair (1 minute)

```bash
aws ec2 create-key-pair --key-name kafka-prod \
  --query 'KeyMaterial' --output text > my-aws-key.pem
chmod 600 my-aws-key.pem

# Verify
ls -lh my-aws-key.pem
```

## Step 3: Configure Terraform (2 minutes)

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars

# Edit configuration
nano terraform.tfvars

# Key settings to verify:
# - key_pair_name = "kafka-prod"
# - aws_region = "us-west-2"
# - kafka_broker_count = 3
# - enable_monitoring = true
```

## Step 4: Deploy Apache Kafka (15 minutes)

```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan -out=tfplan

# Deploy
terraform apply tfplan

# Wait for completion (watch the progress)
```

## Step 5: Verify Deployment (1 minute)

```bash
# Get all outputs
terraform output

# Save important values
export BASTION_IP=$(terraform output -raw bastion_public_ip)
export KAFKA_BOOTSTRAP=$(terraform output -raw kafka_bootstrap_servers)
export KAFKA_IPS=$(terraform output -json kafka_broker_ips)

# Test bastion connectivity
ssh -i my-aws-key.pem ubuntu@$BASTION_IP

# From bastion, test Kafka brokers
ssh ubuntu@10.0.11.x  # Broker 1
nc -zv 10.0.11.x 9092  # Test port 9092
```

## 🎉 Your Apache Kafka Cluster is Ready!

### Next Steps

1. **Access Outputs**
```bash
terraform output
```

2. **Connect to Brokers**
```bash
ssh -i my-aws-key.pem ubuntu@<bastion-ip>
# From bastion, SSH to brokers
ssh ubuntu@10.0.11.x
```

3. **Monitor Dashboard**
```
Grafana: http://<monitoring-ip>:3000
Username: admin
Password: admin
```

4. **Create First Topic**
```bash
kafka-topics.sh --bootstrap-server <bootstrap-servers> \
  --create --topic test-topic \
  --partitions 3 --replication-factor 3
```

5. **Produce & Consume**
```bash
# Produce
kafka-console-producer.sh --broker-list <bootstrap-servers> \
  --topic test-topic

# Consume
kafka-console-consumer.sh --bootstrap-server <bootstrap-servers> \
  --topic test-topic --from-beginning
```

## 💡 Useful Commands

### SSH Access
```bash
# To Bastion (from your machine)
ssh -i my-aws-key.pem ubuntu@<bastion-public-ip>

# To Broker (from bastion)
ssh ubuntu@10.0.11.x  # Private IP
```

### Kafka CLI Tools (available on bastion)
```bash
# Create topic
kafka-topics.sh --bootstrap-server <bootstrap-servers> \
  --create --topic my-topic \
  --partitions 6 --replication-factor 3

# List topics
kafka-topics.sh --bootstrap-server <bootstrap-servers> --list

# Describe topic
kafka-topics.sh --bootstrap-server <bootstrap-servers> \
  --describe --topic my-topic

# Delete topic
kafka-topics.sh --bootstrap-server <bootstrap-servers> \
  --delete --topic my-topic
```

### Monitoring
```bash
# Prometheus targets
curl http://<monitoring-ip>:9090/api/v1/targets

# Kafka JMX metrics
nc -zv <broker-ip> 9999
```

### Logs
```bash
# Terraform debug
TF_LOG=DEBUG terraform apply

# Kafka logs (from broker)
sudo journalctl -u kafka -f
```

### Cleanup
```bash
# Destroy everything
terraform destroy

# Confirm with: yes
```

## ⚠️ Common Mistakes to Avoid

❌ **Running without configuring key_pair_name**
✅ Fix: Ensure key_pair_name in terraform.tfvars matches your created EC2 key

❌ **AWS credentials not configured**
✅ Fix: Run `aws configure` first

❌ **Trying to SSH directly to brokers**
✅ Fix: Use bastion host as jump server

❌ **Not waiting for brokers to fully start**
✅ Fix: Wait 3-5 minutes after deployment before testing

## 📊 Verify Installation

```bash
# From bastion, check broker status
kafka-broker-api-versions.sh --bootstrap-server 10.0.11.x:9092

# Check brokers are in cluster
kafka-metadata.sh --snapshot /data/kafka/__cluster_metadata-0/00000000000000000000.log --print

# View broker logs
sudo tail -50 /var/log/kafka/kafka.log
```

## ✅ Deployment Checklist

- [ ] AWS credentials configured
- [ ] EC2 key pair created and saved
- [ ] terraform.tfvars configured
- [ ] `terraform plan` reviewed
- [ ] `terraform apply` completed
- [ ] Brokers fully started (wait 3-5 min)
- [ ] Can SSH to bastion
- [ ] Can connect to brokers from bastion
- [ ] Grafana accessible and showing metrics
- [ ] First topic created successfully

---

**Congratulations! Your Apache Kafka cluster is running.** 🎉

For advanced topics, see README.md and inline Terraform comments.

**Questions?** Check the Apache Kafka documentation or troubleshooting section above.
