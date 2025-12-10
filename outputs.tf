output "cluster_id" {
  description = "The ID of the CCE cluster"
  value       = huaweicloud_cce_cluster.main.id
}

output "cluster_name" {
  description = "The name of the CCE cluster"
  value       = huaweicloud_cce_cluster.main.name
}

output "cluster_status" {
  description = "The status of the CCE cluster"
  value       = huaweicloud_cce_cluster.main.status
}

output "cluster_endpoint" {
  description = "The API endpoint of the CCE cluster"
  value       = huaweicloud_cce_cluster.main.api_server_url
  sensitive   = true
}

output "cluster_version" {
  description = "The Kubernetes version of the CCE cluster"
  value       = huaweicloud_cce_cluster.main.version
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = huaweicloud_vpc.main.id
}

output "subnet_id" {
  description = "The ID of the subnet"
  value       = huaweicloud_vpc_subnet.main.id
}

output "eip_address" {
  description = "The elastic IP address of the cluster (if created)"
  value       = var.create_eip ? huaweicloud_vpc_eip.cluster_eip[0].address : null
}

output "node_ids" {
  description = "The IDs of the worker nodes"
  value       = huaweicloud_cce_node.workers[*].id
}

output "node_names" {
  description = "The names of the worker nodes"
  value       = huaweicloud_cce_node.workers[*].name
}

output "node_count" {
  description = "The number of worker nodes"
  value       = var.node_count
}

output "certificate_cluster" {
  description = "The cluster certificate for kubectl access"
  value       = huaweicloud_cce_cluster.main.certificate_clusters[0]
  sensitive   = true
}

output "security_group_id" {
  description = "The security group ID of the cluster"
  value       = huaweicloud_cce_cluster.main.security_group_id
}

output "node_pool_id" {
  description = "The ID of the node pool"
  value       = huaweicloud_cce_node_pool.default.id
}

# Output for configuring kubectl
output "configure_kubectl" {
  description = "Command to configure kubectl to access the cluster"
  value       = var.create_eip ? (
    "mkdir -p ~/.kube && " +
    "echo '${huaweicloud_cce_cluster.main.certificate_clusters[0].certificate}' > ~/.kube/ca.crt && " +
    "echo '${huaweicloud_cce_cluster.main.certificate_clusters[0].client_certificate}' > ~/.kube/client.crt && " +
    "echo '${huaweicloud_cce_cluster.main.certificate_clusters[0].client_key}' > ~/.kube/client.key && " +
    "kubectl config set-cluster ${var.cluster_name} --server=${huaweicloud_cce_cluster.main.api_server_url} --certificate-authority=~/.kube/ca.crt && " +
    "kubectl config set-credentials ${var.cluster_name}-user --client-certificate=~/.kube/client.crt --client-key=~/.kube/client.key && " +
    "kubectl config set-context ${var.cluster_name}-context --cluster=${var.cluster_name} --user=${var.cluster_name}-user && " +
    "kubectl config use-context ${var.cluster_name}-context"
  ) : "EIP not created. Please create an EIP to access the cluster externally."
  sensitive   = true
}