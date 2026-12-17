variable "cluster_name" {
  description = "Existing EKS cluster name provisioned by kube-demo-2026"
  type        = string
  default     = "kube-demo-eks"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "ssm_cluster_info_parameter" {
  description = "SSM Parameter Store path written by kube-demo-2026"
  type        = string
  default     = "/kube-demo-2026/cluster/info"
}

variable "use_ssm_discovery" {
  description = "Read private_subnet_ids and oidc_provider_arn from kube-demo-2026 SSM parameter"
  type        = bool
  default     = true
}

variable "karpenter_version" {
  description = "Karpenter Helm chart version (compatible with EKS 1.30-1.36)"
  type        = string
  default     = "1.15.5"
}

variable "karpenter_namespace" {
  description = "Kubernetes namespace for Karpenter controller"
  type        = string
  default     = "karpenter"
}

variable "karpenter_replicas" {
  description = "Number of Karpenter controller replicas"
  type        = number
  default     = 2
}

variable "node_volume_size_gb" {
  description = "Root EBS volume size (GiB) for Karpenter-provisioned nodes"
  type        = number
  default     = 30
}

variable "nodepool_cpu_limit" {
  description = "Maximum total CPU cores Karpenter can provision across the default NodePool"
  type        = string
  default     = "32"
}

variable "nodepool_memory_limit" {
  description = "Maximum total memory Karpenter can provision across the default NodePool"
  type        = string
  default     = "64Gi"
}

variable "capacity_types" {
  description = "EC2 capacity types allowed for the default NodePool"
  type        = list(string)
  default     = ["spot", "on-demand"]
}

variable "instance_categories" {
  description = "EC2 instance categories allowed for the default NodePool"
  type        = list(string)
  default     = ["c", "m", "r", "t"]
}

variable "consolidate_after" {
  description = "Duration Karpenter waits before consolidating empty or underutilized nodes"
  type        = string
  default     = "30s"
}

variable "create_spot_service_linked_role" {
  description = "Create AWSServiceRoleForEC2Spot (disable if already exists in the AWS account)"
  type        = bool
  default     = false
}

# Enterprise Tagging & Governance Standards (matching kube-demo-2026)
variable "environment" {
  type    = string
  default = "sandbox"
}

variable "project_name" {
  type    = string
  default = "kube-demo-2026"
}

variable "cost_center" {
  type    = string
  default = "devops-platform-cloud"
}

variable "owner" {
  type    = string
  default = "platform-team"
}

variable "repository" {
  type    = string
  default = "https://github.com/cirodasilvaj/kube-demo-2026-karpenter"
}
