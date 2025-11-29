# Apache Kafka on AWS EC2 - Complete Terraform Project

**Production-ready self-managed Apache Kafka cluster with 36% cost savings vs AWS MSK**

## 🎯 What's Inside

✅ **3-Broker Apache Kafka Cluster** (KRaft mode, no ZooKeeper)
✅ **Multi-AZ Deployment** across 3 availability zones
✅ **Prometheus + Grafana Monitoring** for Kafka metrics
✅ **Bastion Host** for secure SSH access
✅ **EBS Encryption** & CloudWatch monitoring
✅ **IAM Roles** with least-privilege permissions
✅ **Security Groups** with port 9092 (broker) + 9093 (KRaft controller)
✅ **Complete Documentation** & deployment scripts

## 🚀 Quick Start (5 Minutes)

```bash
# 1. Create EC2 key pair
aws ec2 create-key-pair --key-name kafka-prod \
  --query 'KeyMaterial' --output text > my-aws-key.pem
chmod 600 my-aws-key.pem

# 2. Configure project
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit: key_pair_name = "kafka-prod"

# 3. Deploy
terraform init && terraform plan && terraform apply

# 4. Get outputs
terraform output
```

## 💰 Cost Breakdown

- 3× Brokers (t4g.large): $145/month
- Monitoring (t4g.large): $49/month
- Bastion (t4g.micro): $4/month
- Storage & Networking: $152/month
- **Total: ~$350/month** (vs MSK ~$607 = 42% savings!)

## 📦 Project Structure

```
apache-kafka-terraform/
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── modules/
│       ├── vpc/
│       ├── security_groups/
│       ├── kafka_brokers/
│       ├── monitoring/
│       └── bastion/
├── README.md
├── GETTING_STARTED.md
└── scripts/
    ├── deploy.sh
    └── destroy.sh
```

## 🔧 Architecture

```
AWS VPC (10.0.0.0/16) Multi-AZ
├── Public Subnets
│   ├── AZ-1a: Bastion SSH access
│   ├── AZ-1b: NAT Gateway
│   └── AZ-1c: NAT Gateway
│
└── Private Subnets
    ├── AZ-1a: Kafka Broker 1 (KRaft mode)
    ├── AZ-1b: Kafka Broker 2 (KRaft mode)
    └── AZ-1c: Kafka Broker 3 + Monitoring (Prometheus/Grafana)
```

## 🔑 Key Features

### Apache Kafka (KRaft Mode)
- No ZooKeeper required
- Simplified deployment
- Built-in controller election
- Ports: 9092 (client), 9093 (controller)

### Monitoring
- Prometheus collects metrics from JMX port 9999
- Grafana dashboards for visualization
- Node Exporter for system metrics
- CloudWatch integration

### Security
- Private subnets for all brokers
- Bastion host for SSH access only
- EBS encryption enabled
- Security groups with least-privilege rules

## 🎯 Common Tasks

### Connect to Kafka Cluster
```bash
# SSH via bastion
ssh -i my-aws-key.pem ubuntu@<bastion-public-ip>

# Create topic (from bastion)
kafka-topics.sh --bootstrap-server 10.0.11.x:9092,10.0.12.x:9092,10.0.13.x:9092 \
  --create --topic my-topic --partitions 3 --replication-factor 3

# List topics
kafka-topics.sh --bootstrap-server <bootstrap-servers> --list

# Describe topic
kafka-topics.sh --bootstrap-server <bootstrap-servers> \
  --describe --topic my-topic
```

### Monitor Cluster
```bash
# Access Grafana (from your local machine or via bastion)
# URL: http://<monitoring-ip>:3000
# Username: admin
# Password: admin
```

### View Kafka Logs
```bash
# SSH to broker via bastion
ssh -i my-aws-key.pem ubuntu@<bastion-ip>
ssh ubuntu@10.0.11.x

# Check Kafka service
sudo systemctl status kafka

# View logs
sudo tail -f /var/log/kafka/kafka.log
```

### Scale Brokers
```hcl
# Edit terraform.tfvars
kafka_broker_count = 5

# Apply
terraform apply
```

## 📊 Customization Examples

### Development Setup (~$75/month)
```hcl
kafka_broker_count = 1
kafka_instance_type = "t4g.medium"
enable_monitoring = false
```

### High-Performance (~$800/month)
```hcl
kafka_broker_count = 5
kafka_instance_type = "t4g.2xlarge"
kafka_ebs_volume_size = 500
```

## 🚨 Troubleshooting

### Broker fails to start
```bash
# SSH to broker and check logs
sudo journalctl -u kafka -n 50 --no-pager
```

### No JMX metrics in Prometheus
```bash
# Verify JMX port is open
netstat -tulpn | grep 9999

# Check Prometheus targets
http://<monitoring-ip>:9090/targets
```

### Cannot connect to brokers
```bash
# Verify network connectivity from bastion
nc -zv 10.0.11.x 9092
nc -zv 10.0.11.x 9093
```

## 📚 Documentation

- **GETTING_STARTED.md** - Step-by-step deployment guide
- **Inline comments** - In all Terraform files
- **Apache Kafka Docs** - https://kafka.apache.org/
- **KRaft Mode Guide** - https://kafka.apache.org/documentation/#kraft

## 🆘 Support Resources

- Apache Kafka Documentation: https://kafka.apache.org/documentation/
- AWS EC2: https://docs.aws.amazon.com/ec2/
- Terraform AWS Provider: https://registry.terraform.io/providers/hashicorp/aws/
- Prometheus: https://prometheus.io/docs/
- Grafana: https://grafana.com/docs/

---

**Ready to deploy your Apache Kafka cluster?** 🚀

See GETTING_STARTED.md for detailed instructions.
