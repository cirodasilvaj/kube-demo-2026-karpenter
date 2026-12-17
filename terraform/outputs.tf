output "cluster_name" {
  description = "Target EKS cluster name"
  value       = var.cluster_name
}

output "karpenter_namespace" {
  description = "Kubernetes namespace where Karpenter is installed"
  value       = var.karpenter_namespace
}

output "karpenter_version" {
  description = "Deployed Karpenter Helm chart version"
  value       = var.karpenter_version
}

output "karpenter_controller_role_arn" {
  description = "IRSA IAM role ARN used by the Karpenter controller"
  value       = aws_iam_role.karpenter_controller.arn
}

output "karpenter_node_role_arn" {
  description = "IAM role ARN attached to Karpenter-provisioned EC2 worker nodes"
  value       = aws_iam_role.karpenter_node.arn
}

output "karpenter_interruption_queue_name" {
  description = "SQS queue name for EC2 Spot/Health/Rebalance interruption handling"
  value       = aws_sqs_queue.karpenter_interruption.name
}

output "karpenter_interruption_queue_arn" {
  description = "SQS queue ARN for EC2 interruption handling"
  value       = aws_sqs_queue.karpenter_interruption.arn
}

output "tagged_private_subnet_ids" {
  description = "Existing private subnets tagged with karpenter.sh/discovery"
  value       = local.private_subnet_ids
}

output "tagged_cluster_security_group_id" {
  description = "Existing EKS cluster security group tagged with karpenter.sh/discovery"
  value       = local.cluster_security_group_id
}
