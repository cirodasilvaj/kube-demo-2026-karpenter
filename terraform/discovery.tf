# Non-intrusive discovery tagging on existing kube-demo-2026 subnets and cluster security group.
# Allows Karpenter EC2NodeClass to discover networking without modifying kube-demo-2026.

resource "aws_ec2_tag" "private_subnet_karpenter_discovery" {
  for_each = toset(local.private_subnet_ids)

  resource_id = each.value
  key         = "karpenter.sh/discovery"
  value       = var.cluster_name
}

resource "aws_ec2_tag" "cluster_sg_karpenter_discovery" {
  resource_id = local.cluster_security_group_id
  key         = "karpenter.sh/discovery"
  value       = var.cluster_name
}
