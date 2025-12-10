# Get available availability zones in the region
data "huaweicloud_availability_zones" "available" {}

# Create Virtual Private Cloud (VPC)
resource "huaweicloud_vpc" "main" {
  name = var.cluster_name
  cidr = var.vpc_cidr

  tags = var.tags
}

# Create Subnet
resource "huaweicloud_vpc_subnet" "main" {
  name          = "${var.cluster_name}-subnet"
  cidr          = var.subnet_cidr
  gateway_ip    = cidrhost(var.subnet_cidr, 1)

  # DNS is required for CCE node installation
  primary_dns   = "100.125.1.250"
  secondary_dns = "100.125.21.250"
  vpc_id        = huaweicloud_vpc.main.id

  tags = var.tags
}

# Create Elastic IP (optional)
resource "huaweicloud_vpc_eip" "cluster_eip" {
  count = var.create_eip ? 1 : 0

  publicip {
    type = "5_bgp"
  }

  bandwidth {
    name        = "${var.cluster_name}-eip-bandwidth"
    size        = var.eip_bandwidth_size
    share_type  = "PER"
    charge_mode = "traffic"
  }

  tags = var.tags
}

# Create CCE Cluster
resource "huaweicloud_cce_cluster" "main" {
  name                   = var.cluster_name
  flavor_id              = var.cluster_flavor
  vpc_id                 = huaweicloud_vpc.main.id
  subnet_id              = huaweicloud_vpc_subnet.main.id
  container_network_type = var.container_network_type

  # Add EIP if created
  dynamic "eip" {
    for_each = var.create_eip ? [1] : []
    content {
      eip = huaweicloud_vpc_eip.cluster_eip[0].address
    }
  }

  # Cluster description
  description = "CCE cluster ${var.cluster_name} created with Terraform"


  # Tags
  tags = var.tags
}

# Create CCE Nodes (worker nodes)
resource "huaweicloud_cce_node" "workers" {
  count = var.node_count

  cluster_id        = huaweicloud_cce_cluster.main.id
  name              = "${var.cluster_name}-worker-${count.index + 1}"
  flavor_id         = var.node_flavor
  availability_zone = var.availability_zone != "" ? var.availability_zone : data.huaweicloud_availability_zones.available.names[0]

  # Root volume configuration
  root_volume {
    size       = var.node_root_volume_size
    volumetype = "SSD"
  }

  # Data volume configuration
  data_volume {
    size       = var.node_data_volume_size
    volumetype = "SSD"
  }

  # Key pair for SSH access (if provided)
  dynamic "key_pair" {
    for_each = var.key_pair != "" ? [1] : []
    content {
      name = var.key_pair
    }
  }

  # Node pool configuration
  max_pods         = 20
  preinstall       = ""
  postinstall      = ""

  # Tags
  tags = merge(var.tags, {
    Role = "worker"
    Index = count.index + 1
  })
}

# Create node pool for easier management (optional)
resource "huaweicloud_cce_node_pool" "default" {
  cluster_id               = huaweicloud_cce_cluster.main.id
  name                     = "${var.cluster_name}-pool"
  flavor_id                = var.node_flavor
  type                     = "vm"
  availability_zone        = var.availability_zone != "" ? var.availability_zone : data.huaweicloud_availability_zones.available.names[0]
  initial_node_count       = var.node_count
  max_nodes                = var.node_count + 10
  min_nodes                = 0
  scale_down_cooldown_time = 100
  priority                 = 1

  # Root volume
  root_volume {
    size       = var.node_root_volume_size
    volumetype = "SSD"
  }

  # Data volumes
  data_volume {
    size       = var.node_data_volume_size
    volumetype = "SSD"
  }

  # Key pair (if provided)
  dynamic "key_pair" {
    for_each = var.key_pair != "" ? [1] : []
    content {
      name = var.key_pair
    }
  }

  tags = var.tags
}

# Security group rule for Kubernetes API server
resource "huaweicloud_networking_secgroup_rule" "k8s_api" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 443
  port_range_max    = 6443
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = huaweicloud_cce_cluster.main.security_group_id
}

# Security group rule for node port range
resource "huaweicloud_networking_secgroup_rule" "node_port" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 30000
  port_range_max    = 32767
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = huaweicloud_cce_cluster.main.security_group_id
}