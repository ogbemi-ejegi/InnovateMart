# InnovateMart - Project Bedrock Deployment

 **Cloud-native retail platform with Infrastructure as Code (IaC) and automated CI/CD pipeline**

[![Deploy Infrastructure](https://github.com/ogbemi-ejegi/InnovateMart/actions/workflows/deploy.yml/badge.svg)](https://github.com/ogbemi-ejegi/InnovateMart/actions/workflows/deploy.yml)

## Live Application

**[View Live Demo →](http://ae8ae940e1eb7408da245e177606d46c-1255465465.eu-west-2.elb.amazonaws.com/)**

*Experience the fully deployed retail store application running on AWS EKS*

## Architecture Overview

InnovateMart is built on AWS using modern cloud-native practices with complete infrastructure automation:

### Infrastructure Components
- **AWS VPC** with public + private subnets (multi-AZ deployment)
- **Amazon EKS Cluster** with managed node groups for container orchestration
- **IAM Roles & Policies** with least-privilege access controls
- **Terraform State Management** via S3 backend with DynamoDB locking
- **GitHub Actions CI/CD** for automated infrastructure deployment

### Security & Access Management
- **Cluster Admin Access**: Full EKS cluster management capabilities
- **Developer Read-Only Access**: `dev-readonly-user` with limited permissions
- **RBAC Integration**: Kubernetes Role-Based Access Control for fine-grained permissions
- **AWS IAM Integration**: Seamless authentication via `aws-auth` ConfigMap

### Application Stack
- **Sample Retail Application**: AWS-provided containerized retail store
- **Load Balancer Integration**: Automatic external access via AWS Load Balancer
- **Microservices Architecture**: Scalable, distributed application components

## Repository Structure

```
InnovateMart/
├── .github/
│   └── workflows/
│       └── deploy.yml          # CI/CD pipeline
├── main.tf                     # Main Terraform configuration
├── vpc.tf                      # VPC and networking resources
├── eks.tf                      # EKS cluster configuration
├── iam.tf                      # IAM roles and policies
├── readonly-role.yaml          # Kubernetes RBAC for read-only access
├── .gitignore                  # Git ignore patterns
├── .terraform.lock.hcl         # Terraform dependency lock
└── README.md                   # This file
```

## Quick Start Guide

### Prerequisites

Before deploying InnovateMart, ensure you have:

- [ ] **AWS CLI** configured with administrator credentials
- [ ] **Terraform** (>= 1.0) installed locally
- [ ] **kubectl** installed for Kubernetes management
- [ ] **Git** for repository management
- [ ] **GitHub account** with repository access

### 1. Repository Setup

Clone the repository and navigate to the project directory:

```bash
git clone https://github.com/ogbemi-ejegi/InnovateMart.git
cd InnovateMart
```

### 2. Infrastructure Deployment

#### Option A: Local Deployment
```bash
# Initialize Terraform
terraform init

# Review deployment plan
terraform plan

# Deploy infrastructure
terraform apply
```

#### Option B: Automated Deployment (Recommended)
Push to `main` branch to trigger automated deployment via GitHub Actions:

```bash
git add .
git commit -m "Deploy InnovateMart infrastructure"
git push origin main
```

### 3. Configure Kubernetes Access

Update your local kubeconfig to access the EKS cluster:

```bash
aws eks update-kubeconfig \
  --region eu-west-2 \
  --name innovatemart-cluster
```

Verify cluster access:
```bash
kubectl get nodes
```

### 4. Application Deployment

Deploy the retail store application:

```bash
kubectl apply -f https://github.com/aws-containers/retail-store-sample-app/releases/latest/download/kubernetes.yaml
```

Monitor deployment progress:
```bash
kubectl get pods -n default
kubectl get svc -n default
```

Access the application using the LoadBalancer external IP:
```bash
kubectl get svc ui -n default
# Use the EXTERNAL-IP in your browser
# Current deployment: http://ae8ae940e1eb7408da245e177606d46c-1255465465.eu-west-2.elb.amazonaws.com/
```

## Developer Access Management

### Read-Only Developer Setup

For team members who need cluster visibility without modification permissions:

#### 1. AWS Credentials Configuration
```bash
aws configure --profile dev-readonly-user
# Enter the provided Access Key ID and Secret Access Key
```

#### 2. EKS Cluster Access
```bash
aws eks update-kubeconfig \
  --region eu-west-2 \
  --name innovatemart-cluster \
  --profile dev-readonly-user
```

#### 3. Verify Read-Only Access
```bash
# These commands will work (read operations)
kubectl get pods -n default
kubectl get services -n default
kubectl describe deployment -n default

# These commands will be forbidden (write operations)
kubectl delete pod <pod-name>  # ❌ Forbidden
kubectl apply -f manifest.yaml # ❌ Forbidden
```

### Access Control Matrix

| Role | Permissions | Use Case |
|------|------------|----------|
| **Cluster Admin** | Full access (create, read, update, delete) | Infrastructure management, troubleshooting |
| **Developer (Read-Only)** | View pods, services, deployments, logs | Debugging, monitoring, development |

## CI/CD Pipeline

### GitHub Actions Workflow

The automated pipeline (`.github/workflows/deploy.yml`) provides:

#### Trigger Conditions
- **Feature Branch Push**: Runs `terraform plan` for validation
- **Main Branch Push**: Executes `terraform apply` for deployment
- **Pull Request**: Validates changes before merge

#### Required GitHub Secrets

Configure these secrets in your repository settings (`Settings → Secrets and variables → Actions`):

| Secret Name | Description | Example |
|-------------|-------------|---------|
| `AWS_ACCESS_KEY_ID` | AWS programmatic access key | `AKIA...` |
| `AWS_SECRET_ACCESS_KEY` | AWS secret access key | `wJalr...` |
| `AWS_REGION` | Target AWS region | `eu-west-2` |

#### Workflow Features
- ✅ **Infrastructure Validation**: Pre-deployment checks
- ✅ **Automated Planning**: Review changes before apply
- ✅ **Safe Deployment**: Production-ready practices
- ✅ **State Management**: Remote state with locking
- ✅ **Error Handling**: Comprehensive error reporting

## Security Considerations

### Infrastructure Security
- **Private Subnets**: Worker nodes isolated from direct internet access
- **Security Groups**: Restricted network access with minimal required ports
- **IAM Policies**: Principle of least privilege for all roles
- **VPC Flow Logs**: Network traffic monitoring (optional)

### Access Security
- **Multi-Factor Authentication**: Recommended for AWS root accounts
- **Access Key Rotation**: Regular credential updates
- **Audit Logging**: CloudTrail integration for compliance
- **Network Encryption**: TLS/SSL for all communications

## Monitoring & Observability

### Built-in Monitoring
- **EKS Control Plane Logs**: Enabled by default
- **CloudWatch Integration**: Automatic metrics collection
- **Kubernetes Dashboard**: Optional web-based UI

### Recommended Additions
- **Prometheus + Grafana**: Advanced metrics and dashboards
- **ELK Stack**: Centralized logging
- **AWS X-Ray**: Distributed tracing

## Troubleshooting

### Common Issues

#### 1. Terraform State Lock
```bash
# If state is locked, check DynamoDB table and release if needed
terraform force-unlock <LOCK_ID>
```

#### 2. kubectl Access Denied
```bash
# Verify AWS credentials and update kubeconfig
aws sts get-caller-identity
aws eks update-kubeconfig --region eu-west-2 --name innovatemart-cluster
```

#### 3. Application Pods Not Starting
```bash
# Check pod status and logs
kubectl get pods -n default
kubectl describe pod <pod-name> -n default
kubectl logs <pod-name> -n default
```

### Support Resources
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For issues and questions:
- **GitHub Issues**: [Create an issue](https://github.com/ogbemi-ejegi/InnovateMart/issues)
- **Documentation**: Check the [Wiki](https://github.com/ogbemi-ejegi/InnovateMart/wiki)
- **AWS Support**: [AWS Documentation](https://docs.aws.amazon.com/)

---
