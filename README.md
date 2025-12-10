# Huawei Cloud CCE Terraform Module

This Terraform module creates a complete Cloud Container Engine (CCE) Kubernetes cluster on Huawei Cloud with all necessary networking components.

## Features

- Creates a Virtual Private Cloud (VPC) and subnet
- Deploys a CCE Kubernetes cluster with configurable flavor
- Creates worker nodes with customizable specifications
- Optional elastic IP for external cluster access
- Configures security groups for Kubernetes services
- Creates a node pool for better resource management
- Outputs all necessary information for cluster access

## Prerequisites

1. **Huawei Cloud Account**: You need an active Huawei Cloud account with sufficient permissions
2. **Terraform**: Install Terraform version 1.0 or later
3. **Access Keys**: Generate access key and secret key from Huawei Cloud console
4. **Quotas**: Ensure you have sufficient quotas for:
   - VPC and subnet resources
   - CCE cluster creation
   - Compute resources (ECS instances)
   - Elastic IP (if needed)

## Usage

### 1. Clone or download this repository

```bash
git clone <repository-url>
cd hwc-terraform-cce
```

### 2. Configure your credentials

Create a `terraform.tfvars` file with your credentials:

```hcl
# Required: Your Huawei Cloud credentials
access_key = "your-access-key"
secret_key = "your-secret-key"

# Optional: Customize other parameters
region     = "cn-north-4"
cluster_name = "my-production-cluster"
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the execution plan

```bash
terraform plan
```

### 5. Deploy the infrastructure

```bash
terraform apply
```

Type `yes` when prompted to confirm the deployment.

### 6. Access your cluster

After deployment, Terraform will output the cluster details. You can configure `kubectl` to access your cluster using the provided command.

## Configuration

### Required Variables

| Variable | Description | Type |
|----------|-------------|------|
| `access_key` | Huawei Cloud access key | `string` |
| `secret_key` | Huawei Cloud secret key | `string` |

### Optional Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `region` | Huawei Cloud region | `string` | `"cn-north-4"` |
| `cluster_name` | Name of the CCE cluster | `string` | `"my-cce-cluster"` |
| `cluster_flavor` | Flavor of the CCE cluster | `string` | `"cce.s1.small"` |
| `vpc_cidr` | CIDR block for the VPC | `string` | `"192.168.0.0/16"` |
| `subnet_cidr` | CIDR block for the subnet | `string` | `"192.168.0.0/24"` |
| `container_network_type` | Container network type | `string` | `"overlay_l2"` |
| `create_eip` | Whether to create an EIP for the cluster | `bool` | `true` |
| `eip_bandwidth_size` | Bandwidth size for the EIP in Mbps | `number` | `8` |
| `node_count` | Number of worker nodes to create | `number` | `3` |
| `node_flavor` | Flavor for the worker nodes | `string` | `"s6.large.2"` |
| `node_root_volume_size` | Root volume size for nodes in GB | `number` | `40` |
| `node_data_volume_size` | Data volume size for nodes in GB | `number` | `100` |
| `key_pair` | SSH key pair name for node access | `string` | `""` |
| `availability_zone` | Availability zone for nodes | `string` | `""` |
| `tags` | Tags to apply to all resources | `map(string)` | `{...}` |

### Cluster Flavors

- `cce.s1.small`: Small-scale single control node (max 50 nodes)
- `cce.s1.medium`: Medium-scale single control node (max 200 nodes)
- `ce.s2.small`: Small-scale multi-control node (max 50 nodes)
- `cce.s2.medium`: Medium-scale multi-control node (max 200 nodes)
- `cce.s2.large`: Large-scale multi-control node (max 1000 nodes)
- `cce.s2.xlarge`: Extra-large-scale multi-control node (max 2000 nodes)

### Container Network Types

- `overlay_l2`: Overlay L2 network using OVS (default)
- `underlay_ipvlan`: Underlay L2 network for bare metal servers
- `vpc-router`: Underlay L2 network using ipvlan and custom VPC routing
- `eni`: Yangtse network for CCE Turbo clusters

## Outputs

| Output | Description |
|--------|-------------|
| `cluster_id` | The ID of the CCE cluster |
| `cluster_name` | The name of the CCE cluster |
| `cluster_status` | The status of the CCE cluster |
| `cluster_endpoint` | The API endpoint of the CCE cluster |
| `cluster_version` | The Kubernetes version of the CCE cluster |
| `vpc_id` | The ID of the VPC |
| `subnet_id` | The ID of the subnet |
| `eip_address` | The elastic IP address (if created) |
| `node_ids` | The IDs of the worker nodes |
| `node_names` | The names of the worker nodes |
| `node_count` | The number of worker nodes |
| `configure_kubectl` | Command to configure kubectl access |

## Examples

### Basic deployment

```hcl
module "cce_cluster" {
  source = "./."

  access_key = var.hws_access_key
  secret_key = var.hws_secret_key
  region     = "cn-north-4"

  cluster_name = "my-app-cluster"
  node_count   = 2
}
```

### Production deployment with custom configuration

```hcl
module "cce_cluster" {
  source = "./."

  access_key = var.hws_access_key
  secret_key = var.hws_secret_key
  region     = "cn-east-2"

  cluster_name = "production-cluster"
  cluster_flavor = "cce.s2.medium"

  node_count = 5
  node_flavor = "s6.xlarge.2"
  node_root_volume_size = 50
  node_data_volume_size = 200

  key_pair = "my-ssh-key-pair"
  availability_zone = "cn-east-2a"

  vpc_cidr = "10.0.0.0/16"
  subnet_cidr = "10.0.1.0/24"

  eip_bandwidth_size = 100

  tags = {
    Environment = "production"
    Project = "my-application"
    CostCenter = "engineering"
  }
}
```

## Cleanup

To destroy all created resources:

```bash
terraform destroy
```

Type `yes` when prompted to confirm the deletion.

**Note**: This will permanently delete all resources created by this module, including the CCE cluster and all running workloads.

## Troubleshooting

### Common Issues

1. **Authentication Failures**: Ensure your access key and secret key are correct and have sufficient permissions
2. **Quota Exceeded**: Check your Huawei Cloud quotas for VPC, subnet, CCE, and compute resources
3. **Region Not Available**: Verify that the selected region supports CCE service
4. **Node Creation Failures**: Check if the selected availability zone has enough capacity and supports the chosen node flavor

### Getting Help

- Huawei Cloud Documentation: https://support.huaweicloud.com/
- Terraform Provider Documentation: https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest
- CCE User Guide: https://support.huaweicloud.com/en-us/usermanual-cce/cce_01_0001.html

## Security Considerations

1. **Credentials**: Never commit your access keys to version control. Use environment variables or secure credential storage
2. **Network Access**: The security groups allow access to the Kubernetes API server and node ports. Review and adjust based on your security requirements
3. **SSH Access**: Only configure SSH key pairs if you need direct node access
4. **EIP**: Consider if you really need a public EIP for your use case

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.