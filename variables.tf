variable "region" {
  description = "The Huawei Cloud region to deploy resources in"
  type        = string
  default     = "cn-north-4"

  validation {
    condition     = contains(["cn-north-1", "cn-north-4", "cn-east-2", "cn-east-3", "cn-south-1", "cn-southwest-2"], var.region)
    error_message = "The region must be a valid Huawei Cloud region."
  }
}

variable "access_key" {
  description = "Huawei Cloud access key"
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Huawei Cloud secret key"
  type        = string
  sensitive   = true
}

variable "cluster_name" {
  description = "Name of the CCE cluster"
  type        = string
  default     = "my-cce-cluster"
}

variable "cluster_flavor" {
  description = "Flavor of the CCE cluster"
  type        = string
  default     = "cce.s1.small"

  validation {
    condition = contains([
      "cce.s1.small",
      "cce.s1.medium",
      "cce.s2.small",
      "cce.s2.medium",
      "cce.s2.large",
      "cce.s2.xlarge"
    ], var.cluster_flavor)
    error_message = "Cluster flavor must be a valid CCE flavor."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "192.168.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the subnet"
  type        = string
  default     = "192.168.0.0/24"
}

variable "container_network_type" {
  description = "Container network type"
  type        = string
  default     = "overlay_l2"

  validation {
    condition = contains([
      "overlay_l2",
      "underlay_ipvlan",
      "vpc-router",
      "eni"
    ], var.container_network_type)
    error_message = "Container network type must be one of: overlay_l2, underlay_ipvlan, vpc-router, eni"
  }
}

variable "create_eip" {
  description = "Whether to create an elastic IP for the cluster"
  type        = bool
  default     = true
}

variable "eip_bandwidth_size" {
  description = "Bandwidth size for the EIP in Mbps"
  type        = number
  default     = 8

  validation {
    condition     = var.eip_bandwidth_size > 0 && var.eip_bandwidth_size <= 3000
    error_message = "EIP bandwidth size must be between 1 and 3000 Mbps."
  }
}

variable "key_pair" {
  description = "SSH key pair name for node access"
  type        = string
  default     = ""
}

variable "node_count" {
  description = "Number of worker nodes to create"
  type        = number
  default     = 3

  validation {
    condition     = var.node_count >= 0
    error_message = "Node count must be non-negative."
  }
}

variable "node_flavor" {
  description = "Flavor for the worker nodes"
  type        = string
  default     = "s6.large.2"
}

variable "node_root_volume_size" {
  description = "Root volume size for nodes in GB"
  type        = number
  default     = 40

  validation {
    condition     = var.node_root_volume_size >= 40 && var.node_root_volume_size <= 1024
    error_message = "Root volume size must be between 40 and 1024 GB."
  }
}

variable "node_data_volume_size" {
  description = "Data volume size for nodes in GB"
  type        = number
  default     = 100

  validation {
    condition     = var.node_data_volume_size >= 10 && var.node_data_volume_size <= 32768
    error_message = "Data volume size must be between 10 and 32768 GB."
  }
}

variable "availability_zone" {
  description = "Availability zone for nodes"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "development"
    Project     = "terraform-cce"
    ManagedBy   = "terraform"
  }
}